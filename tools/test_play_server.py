"""Checks the feedback helper. Run:  python3 -m unittest discover tools"""
import base64
import json
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

from play_server import PNG_START, make_server


class FeedbackTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.inbox = Path(folder.name) / "inbox"
        self.server = make_server(0, Path(folder.name), self.inbox)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)

    def post(self, data: bytes, content_type="application/json") -> int:
        url = f"http://127.0.0.1:{self.server.server_port}/api/feedback"
        request = urllib.request.Request(url, data, {"Content-Type": content_type})
        try:
            with urllib.request.urlopen(request) as response:
                return response.status
        except urllib.error.HTTPError as error:
            error.close()
            return error.code

    def report(self, title="Bug: bench", picture=PNG_START) -> bytes:
        return json.dumps({"title": title, "markdown": "Too fast!", "screenshot": base64.b64encode(picture).decode()}).encode()

    def test_saves_note_and_picture(self):
        self.assertEqual(self.post(self.report()), 200)
        note = next(self.inbox.glob("*.md"))
        self.assertIn("Too fast!", note.read_text())
        self.assertEqual(note.with_suffix(".png").read_bytes(), PNG_START)

    def test_strange_titles_stay_inside_the_inbox(self):
        self.assertEqual(self.post(self.report(title="../../evil/../x")), 200)
        self.assertEqual(len(list(self.inbox.glob("*_evil-x.md"))), 1)

    def test_bad_reports_are_refused(self):
        self.assertEqual(self.post(b"not json"), 400)
        self.assertEqual(self.post(b"[]"), 400)
        self.assertEqual(self.post(self.report(picture=b"not a picture")), 400)
        self.assertEqual(self.post(self.report(), content_type="text/plain"), 415)
        self.assertFalse(self.inbox.exists())


if __name__ == "__main__":
    unittest.main()
