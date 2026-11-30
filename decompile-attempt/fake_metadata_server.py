"""Fake AWS metadata endpoints (EC2 IMDSv2 on 169.254.169.254, ECS on 169.254.170.2).

Runs inside a container whose loopback has those IPs added. Logs one line per
request to stderr so `docker logs` shows what the quest binaries asked for.
"""
import http.server
import sys
import threading

RESPONSES = {
    "/latest/api/token": b"AQAEAFakeTokenValue==",
    "/latest/meta-data/": (
        b"ami-id\nami-launch-index\nhostname\ninstance-id\ninstance-type\n"
        b"local-ipv4\nmac\nplacement/\nsecurity-groups"
    ),
    "/latest/meta-data/security-groups/": b"quest-sg",
    "/latest/meta-data/security-groups": b"quest-sg",
    "/latest/meta-data/instance-id": b"i-0123456789abcdef0",
    "/latest/meta-data/instance-type": b"t3.micro",
    "/latest/meta-data/ami-id": b"ami-0123456789abcdef0",
    "/latest/meta-data/hostname": b"ip-10-0-1-23.ec2.internal",
    "/latest/meta-data/local-ipv4": b"10.0.1.23",
    "/latest/meta-data/placement/availability-zone": b"us-east-1a",
    "/latest/meta-data/placement/region": b"us-east-1",
}
DEFAULT = b"i-0123456789abcdef0"


class Handler(http.server.BaseHTTPRequestHandler):
    def _handle(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n:
            self.rfile.read(n)
        out = RESPONSES.get(self.path, DEFAULT)
        sys.stderr.write(f"{self.server.server_address[0]} {self.command} {self.path}\n")
        sys.stderr.flush()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    do_GET = do_PUT = do_POST = _handle

    def log_message(self, *args):
        pass


for ip in ("169.254.169.254", "169.254.170.2"):
    srv = http.server.ThreadingHTTPServer((ip, 80), Handler)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
sys.stderr.write("fake metadata server ready\n")
sys.stderr.flush()
threading.Event().wait()
