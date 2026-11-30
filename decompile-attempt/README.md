# decompile-attempt

Tools for running the Rearc quest binaries (`../app/bin/001`–`006`) on a laptop
while making them believe they're running on AWS behind a load balancer with TLS.

## Running it locally

Requirements: Docker (Docker Desktop on Apple Silicon works; the amd64 binaries
run under emulation). The script pulls `alpine:3.20` and `python:3.13-alpine`
the first time it runs.

```sh
cd decompile-attempt
./run_fake_aws.sh              # all six binaries
./run_fake_aws.sh -v           # also show the metadata requests each one made
./run_fake_aws.sh 001 006      # just some of them
SECRET_WORD=FOO ./run_fake_aws.sh 006
```

Expected output:

```
===== bin/001  (route /) =====
The secret word is DURING

===== bin/002  (route /aws) =====
Congratulations! You are running in AWS, Detected: Docker,EC2,ECS,AWS

===== bin/003  (route /docker) =====
Congratulations! You are running in a Docker container

===== bin/004  (route /loadbalanced) =====
Congratulations! Looks like you successfully configured an AWS loadbalancer

===== bin/005  (route /tls) =====
Congratulations! Looks like you successfully configured TLS (https)

===== bin/006  (route /secret_word) =====
Congratulations. Secret word is: DURING
```

How it works:

- A sidecar container with **no outbound network** adds `169.254.169.254` (EC2
  instance metadata service, IMDS) and `169.254.170.2` (ECS task metadata) to
  its loopback interface and serves fake responses from
  `fake_metadata_server.py`.
- Each binary runs in a `linux/amd64` container that shares the sidecar's
  network namespace, so its metadata calls reach the fake server and nothing
  leaves the machine.
- `004`–`006` get request headers as `key:value` arguments, the same way
  `../app/src/000.js` passes them. The script sends headers like an AWS ALB
  forwarding an HTTPS request (`x-forwarded-proto: https`,
  `x-forwarded-for`, `x-amzn-trace-id`, and so on).
- `006` needs `SECRET_WORD` in its environment. The script takes it from
  `001`'s output unless you set `SECRET_WORD` yourself.
- The sidecar is removed when the script exits.

Files:

| File | Purpose |
|---|---|
| `run_fake_aws.sh` | Runs the binaries against the fake AWS environment |
| `fake_metadata_server.py` | Fake EC2 IMDSv2 / ECS metadata HTTP server |
| `pclntab_dump.go` | Lists Go functions in the binary after restoring the obfuscated function-table header |
| `PROMPTS.md` | The prompts used in the Claude Code session that produced this |

## What was done and why

The goal was to find the "secret word" that `bin/001` prints
(`The secret word is <word>`) without deploying to AWS.

### 1. Identify the binary

`file 001` showed a statically linked, stripped x86-64 Linux ELF. Strings
showed Go runtime and `net/http` code, and `go1.26`. `../app/src/000.js` runs
`bin/001` with no arguments for the `/` route.

### 2. Look for the string directly (failed)

`strings`/`grep` found no "secret word", "The secret", `SECRET_WORD`,
`169.254`, `AWS_` or any other cloud marker. Function names such as
`main.decFunc` and `main.gcqTttILh7` pointed to
[garble](https://github.com/burrowers/garble), a Go obfuscator that encrypts
string literals and decrypts them only at runtime. So the word can't be read
from the file.

### 3. Run it as-is

Running it in an offline Alpine container printed
`You don't seem to be running in AWS or GCP or Azure`. So the word is gated
behind an environment check, and the job became working out what that check is.

### 4. Static analysis (partial)

- `go tool objdump` failed (`no symbol section`): the ELF symbol table is
  stripped.
- Go keeps its own function table in `.gopclntab`. `debug/gosym` parsed zero
  functions from it because garble replaced the header magic (`0x6a35cb5b`
  instead of Go's `0xfffffff1`) to break tools. `pclntab_dump.go` patches the
  magic in memory, and then the table parses (6,810 functions).
- Garble had also blanked almost every function name in the program's own
  package, so finding the check and the decryption routine in the disassembly
  would have been slow. Dynamic analysis was quicker.

### 5. Dynamic analysis: find what the check looks at

- **strace (failed):** Docker on Apple Silicon runs amd64 code through Rosetta,
  and `strace` output there was garbage (constant x32/64-bit mode flips,
  `syscall_0xffff…`).
- **HTTP proxy (no result):** running with `HTTP_PROXY` pointed at a local
  listener captured nothing. The binary builds its own HTTP transport and
  ignores proxy settings.
- **Packet capture (worked):** a native `tcpdump` sidecar shared the binary's
  network namespace. This run had normal outbound network access. It showed
  three checks:
  - TCP to `169.254.169.254:80` (AWS EC2 IMDS; Azure uses the same address)
  - TCP to `169.254.170.2:80` (AWS ECS task metadata)
  - DNS lookups for `metadata.google.internal` (GCP)

### 6. Fake the metadata service

A Python HTTP server was bound to those link-local IPs on the loopback of an
offline container, and the binary ran in that container's network namespace.
The request log showed the AWS check:

1. `PUT /latest/api/token` with `X-Aws-Ec2-Metadata-Token-Ttl-Seconds` (IMDSv2)
2. `GET /latest/meta-data/` with `X-Aws-Ec2-Metadata-Token`
3. `GET /latest/meta-data/security-groups/`
4. `GET /v2/metadata` on `169.254.170.2` (ECS)

followed by the Azure check (`/metadata/versions`,
`/metadata/instance?api-version=2021-05-01` with `Metadata: True`).

Returning the same placeholder string for every path wasn't enough. Once the
server returned a realistic IMDS listing for `/latest/meta-data/` and a
security group name, `001` printed **`The secret word is DURING`**.

### 7. Check that the word is hard-coded

The security group name, instance ID and token were all changed and `001` was
run again. It still printed `DURING`, so the word is built into the binary,
not taken from the fake data. `006` also accepts `SECRET_WORD=DURING` and
rejects other values ("WRONG is not the secret word (any more?) - get another
one"). Not checked on a real EC2/ECS host.

### 8. Generalise to all six binaries

`run_fake_aws.sh` turns the above into a repeatable script and runs every
route in `000.js`. Notes on the other binaries:

- `002` (`/aws`) uses the same metadata checks as `001` and reports
  `Docker,EC2,ECS,AWS`.
- `003` (`/docker`) makes no metadata calls; running in any container passes.
- `004` (`/loadbalanced`) passes on ALB-style headers. It also queries Azure's
  `/metadata/loadbalancer` endpoint.
- `005` (`/tls`) checks only the `x-forwarded-proto: https` header; no real TLS
  is needed.
- `006` (`/secret_word`) needs `SECRET_WORD` set in its environment.

### Safety notes

- The binaries were never run on the host, only in throwaway containers with
  the binary mounted read-only.
- Every run except the one `tcpdump` capture used containers without outbound
  network access.
