#!/usr/bin/env bash
# Run the Rearc quest binaries (app/bin/001-006) locally while making them
# believe they are on AWS, and print what each one outputs.
#
# How it works:
#   1. A sidecar container (no outbound network) adds the AWS metadata IPs
#      169.254.169.254 (EC2 IMDS) and 169.254.170.2 (ECS) to its loopback and
#      serves fake responses from fake_metadata_server.py.
#   2. Each binary runs in a linux/amd64 container that shares the sidecar's
#      network namespace, so its metadata calls hit the fake server.
#   3. 004-006 get "key:value" header args like app/src/000.js passes them,
#      shaped like a request that came through an AWS ALB over HTTPS.
#
# Usage: ./run_fake_aws.sh [-v] [001 002 ...]
#   -v   also print the metadata requests each binary made
#   SECRET_WORD=...  env var passed to 006 (default: the word 001 prints)
# Requires Docker. Nothing leaves the machine while the binaries run.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${BIN_DIR:-$SCRIPT_DIR/../app/bin}"
SIDECAR="quest-fake-aws-$$"
RUN_IMAGE="alpine:3.20"
SERVER_IMAGE="python:3.13-alpine"

VERBOSE=0
FOUND_WORD=""
if [[ "${1:-}" == "-v" ]]; then VERBOSE=1; shift; fi
BINARIES=("$@")
[[ ${#BINARIES[@]} -eq 0 ]] && BINARIES=(001 002 003 004 005 006)

# Headers as an ALB would forward them (node lowercases header names).
HEADERS=(
  "host:quest-alb-123456789.us-east-1.elb.amazonaws.com"
  "x-forwarded-for:203.0.113.10"
  "x-forwarded-proto:https"
  "x-forwarded-port:443"
  "x-amzn-trace-id:Root=1-67891233-abcdef012345678912345678"
  "user-agent:curl/8.7.1"
  "accept:*/*"
)

cleanup() { docker rm -f "$SIDECAR" >/dev/null 2>&1 || true; }
trap cleanup EXIT

command -v docker >/dev/null || { echo "docker not found" >&2; exit 1; }
[[ -d "$BIN_DIR" ]] || { echo "binary dir not found: $BIN_DIR" >&2; exit 1; }

echo "Starting fake AWS metadata sidecar..." >&2
docker run -d --name "$SIDECAR" --network none --cap-add NET_ADMIN \
  -v "$SCRIPT_DIR/fake_metadata_server.py:/srv.py:ro" \
  "$SERVER_IMAGE" sh -c '
    ip addr add 169.254.169.254/32 dev lo &&
    ip addr add 169.254.170.2/32 dev lo &&
    exec python -u /srv.py' >/dev/null

for _ in $(seq 1 30); do
  docker logs "$SIDECAR" 2>&1 | grep -q "fake metadata server ready" && break
  sleep 0.5
done
docker logs "$SIDECAR" 2>&1 | grep -q "fake metadata server ready" || {
  echo "fake metadata server failed to start:" >&2; docker logs "$SIDECAR" >&2; exit 1; }

route_for() {
  case "$1" in
    001) echo "/" ;; 002) echo "/aws" ;; 003) echo "/docker" ;;
    004) echo "/loadbalanced" ;; 005) echo "/tls" ;; 006) echo "/secret_word" ;;
    *) echo "?" ;;
  esac
}

for b in "${BINARIES[@]}"; do
  bin="$BIN_DIR/$b"
  [[ -f "$bin" ]] || { echo "skipping $b: not found" >&2; continue; }

  args=()
  case "$b" in 004|005|006) args=("${HEADERS[@]}") ;; esac

  # 006 wants SECRET_WORD in its environment: use $SECRET_WORD if set,
  # otherwise whatever 001 reported earlier in this run.
  envs=()
  if [[ "$b" == 006 && -n "${SECRET_WORD:-$FOUND_WORD}" ]]; then
    envs=(-e "SECRET_WORD=${SECRET_WORD:-$FOUND_WORD}")
  fi

  before=$(docker logs "$SIDECAR" 2>&1 | wc -l)
  echo "===== bin/$b  (route $(route_for "$b")) ====="
  out=$(docker run --rm --platform linux/amd64 --network "container:$SIDECAR" \
    ${envs[@]+"${envs[@]}"} -v "$bin:/app/bin/$b:ro" -w /app "$RUN_IMAGE" \
    timeout 60 "/app/bin/$b" ${args[@]+"${args[@]}"} 2>&1 | grep -v 'requested image.s platform') \
    || true
  echo "$out"
  echo
  if [[ "$b" == 001 && "$out" =~ The\ secret\ word\ is\ ([^[:space:]]+) ]]; then
    FOUND_WORD="${BASH_REMATCH[1]}"
  fi
  if [[ $VERBOSE -eq 1 ]]; then
    echo "--- metadata requests made by $b:"
    docker logs "$SIDECAR" 2>&1 | tail -n +"$((before + 1))" | sed 's/^/    /'
    echo
  fi
done
