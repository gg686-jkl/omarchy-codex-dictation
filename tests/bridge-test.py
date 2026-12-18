#!/usr/bin/env -S python3 -I -B
"""Offline tests for justsay-codex-bridge (no network, no auth)."""
import http.server
import importlib.machinery
import importlib.util
import io
import json
import threading
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
loader = importlib.machinery.SourceFileLoader('bridge', str(ROOT / 'bin' / 'justsay-codex-bridge'))
spec = importlib.util.spec_from_loader('bridge', loader)
bridge = importlib.util.module_from_spec(spec)
loader.exec_module(bridge)


def test_wav_info():
    buf = io.BytesIO()
    with wave.open(buf, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(16000)
        w.writeframes(b'\x01\x00' * 8000)
    info = bridge.describe_wav(buf.getvalue())
    assert info is not None
    rate, channels, seconds = info
    assert (rate, channels) == (16000, 1) and abs(seconds - 0.5) < 1e-6


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    connections = 0
    requests = 0

    def setup(self):
        Handler.connections += 1
        super().setup()

    def log_message(self, *args):
        pass

    def do_POST(self):
        Handler.requests += 1
        length = int(self.headers.get('Content-Length') or 0)
        body = self.rfile.read(length)
        assert b'name="file"' in body and b'audio/wav' in body
        assert self.headers.get('Authorization') == 'Bearer test-token'
        raw = json.dumps({'text': 'hello'}).encode()
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)


def test_keepalive():
    server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        bridge.ENDPOINT = f'http://127.0.0.1:{server.server_address[1]}/backend-api/transcribe'
        bridge.UPSTREAM = bridge.UpstreamClient()
        bridge.load_auth = lambda: ('test-token', 'test-account')
        bridge.UPSTREAM.warm()
        assert bridge.transcribe_audio(b'abc') == 'hello'
        assert bridge.transcribe_audio(b'def') == 'hello'
        assert Handler.requests == 2
        assert Handler.connections == 1, f'expected one reused connection, got {Handler.connections}'
    finally:
        server.shutdown()
        server.server_close()
        thread.join()


test_wav_info()
test_keepalive()
print('bridge tests passed')
