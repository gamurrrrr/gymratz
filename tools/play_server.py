#!/usr/bin/env python3
"""Lets you play the browser build, and saves feedback you send from the game.

It serves the files in build/web, and when the in-game bug button sends a report
it writes two files into feedback/inbox: a note (.md) and the screenshot (.png).
Only uses what comes with Python, so there is nothing extra to install.
"""
import argparse
import base64
import binascii
import json
import re
from datetime import datetime, timezone
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_BYTES = 20 * 1024 * 1024
PNG_START = b"\x89PNG\r\n\x1a\n"


def save_report(inbox: Path, report: dict) -> str:
    """Writes one report to the inbox and returns its name."""
    title = str(report["title"]).strip()
    markdown = str(report["markdown"])
    picture = base64.b64decode(report["screenshot"], validate=True)
    if not picture.startswith(PNG_START):
        raise ValueError("screenshot is not a PNG picture")

    # The file name only keeps plain letters and numbers from the title.
    slug = re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")[:40] or "note"
    name = f"{datetime.now(timezone.utc):%Y-%m-%d_%H%M%S-%f}_{slug}"
    inbox.mkdir(parents=True, exist_ok=True)
    (inbox / f"{name}.png").write_bytes(picture)
    (inbox / f"{name}.md").write_text(f"# {title}\n\n{markdown}\n\n![Screenshot]({name}.png)\n", encoding="utf-8")
    return name


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, inbox: Path, **kwargs):
        self.inbox = inbox
        super().__init__(*args, **kwargs)

    def do_GET(self):
        if self.path == "/api/feedback":  # the game asks "is the helper here?"
            self.answer(200, {"ok": True})
        else:
            super().do_GET()

    def do_POST(self):
        if self.path != "/api/feedback":
            return self.answer(404, {"ok": False})
        # Requiring JSON stops other websites from quietly posting here.
        if self.headers.get_content_type() != "application/json":
            return self.answer(415, {"ok": False})
        length = int(self.headers.get("Content-Length") or 0)
        if not 0 < length <= MAX_BYTES:
            return self.answer(413, {"ok": False})
        try:
            name = save_report(self.inbox, json.loads(self.rfile.read(length)))
        except (ValueError, KeyError, TypeError, binascii.Error) as problem:
            return self.answer(400, {"ok": False, "problem": str(problem)})
        print(f"Feedback saved: feedback/inbox/{name}.md", flush=True)
        self.answer(200, {"ok": True})

    def answer(self, status: int, data: dict):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")  # always load the newest build
        super().end_headers()

    def log_message(self, *args):
        pass  # keep the terminal quiet


def make_server(port: int, site: Path, inbox: Path) -> ThreadingHTTPServer:
    return ThreadingHTTPServer(("127.0.0.1", port), partial(Handler, directory=str(site), inbox=inbox))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8000)
    options = parser.parse_args()
    server = make_server(options.port, ROOT / "build" / "web", ROOT / "feedback" / "inbox")
    print(f"GYM RATS is ready to play on port {options.port}. Press Ctrl+C to stop.", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
