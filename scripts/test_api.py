"""Integration tests against the real .NET app, including a local model fixture.

No paid service, private key, or external model is used. The fixture verifies the
RAG request/response contract; it is not a benchmark of a live model's quality.
"""
import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import subprocess
import threading
import time
import urllib.request
import urllib.error
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = Path(__file__).resolve().parents[1]


def request(base, path, payload=None, headers=None):
    req = urllib.request.Request(base + path, data=json.dumps(payload).encode() if payload is not None else None,
                                 headers={'Content-Type': 'application/json', **(headers or {})})
    try:
        with urllib.request.urlopen(req, timeout=35) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw[:1] in [b'{', b'['] else raw, dict(response.headers)
    except urllib.error.HTTPError as error:
        return error.code, error.read(), dict(error.headers)


class ModelFixture(BaseHTTPRequestHandler):
    variant = 'valid'
    calls = []

    def log_message(self, *args):
        pass

    def do_POST(self):
        if self.headers.get('Transfer-Encoding', '').lower() == 'chunked':
            chunks = []
            while True:
                length = int(self.rfile.readline().strip().split(b';')[0], 16)
                if not length:
                    self.rfile.readline()
                    break
                chunks.append(self.rfile.read(length))
                self.rfile.read(2)
            raw = b''.join(chunks)
        else:
            raw = self.rfile.read(int(self.headers['Content-Length']))
        incoming = json.loads(raw)
        context = json.loads(incoming['messages'][1]['content'])
        ModelFixture.calls.append(context)
        evidence = context['retrievedPassages'][0]
        if self.variant == 'invalid_citation':
            result = {'sections': [{'heading': 'Fixture', 'text': 'Invalid citation fixture.', 'evidenceIds': ['made-up-source']}]}
        elif self.variant == 'null_section':
            result = {'sections': [None]}
        else:
            result = {'sections': [{'heading': 'Retrieved evidence', 'text': evidence['text'], 'evidenceIds': [evidence['id']]}]}
        body = json.dumps({'choices': [{'message': {'content': json.dumps(result)}}]}).encode()
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)


@contextmanager
def app(dotnet, port, model_endpoint=None):
    env = os.environ.copy()
    # Test configuration must never inherit a real model credential.
    env.update(ASPNETCORE_URLS=f'http://127.0.0.1:{port}', DOTNET_CLI_TELEMETRY_OPTOUT='1',
               Ai__ApiKey='fixture-only' if model_endpoint else '', Ai__Endpoint=model_endpoint or '',
               Ai__Model='test-fixture' if model_endpoint else '')
    dll = ROOT / 'backend/OrbitFlame.Api/bin/Debug/net10.0/OrbitFlame.Api.dll'
    process = subprocess.Popen([dotnet, str(dll)], cwd=ROOT / 'backend/OrbitFlame.Api', env=env,
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    base = f'http://127.0.0.1:{port}'
    try:
        for _ in range(100):
            if process.poll() is not None:
                raise RuntimeError('The test API exited before startup.')
            try:
                if request(base, '/api/health')[0] == 200:
                    break
            except OSError:
                pass
            time.sleep(.1)
        else:
            raise TimeoutError('Test API did not start.')
        yield base
    finally:
        process.terminate()
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--dotnet', default='dotnet')
    args = parser.parse_args()
    checked = []
    with app(args.dotnet, 5071) as base:
        status, rows, _ = request(base, '/api/investigations?topic=material_flammability')
        assert status == 200 and rows['total'] == 4
        assert [r['study']['shortName'] for r in rows['investigations'][:2]] == ['BASS', 'BASS-II']
        assert all(r['topicMatch'] for r in rows['investigations'][:2])
        checked.append('Real catalog and topic relevance ordering')

        assert request(base, '/api/investigations?fuelFamily=droplet')[1]['total'] == 1
        assert request(base, '/api/investigations?material=PMMA')[1]['total'] == 2
        assert request(base, '/api/investigations?topic=detection')[1]['total'] == 0
        assert request(base, '/api/investigations?topic=unknown')[0] == 400
        assert request(base, '/api/investigations?fuelFamily=unknown')[0] == 400
        assert request(base, '/api/investigations/missing')[0] == 404
        assert request(base, '/api/missing')[0] == 404
        checked.append('Filtering, explicit coverage gap, invalid filters, and missing routes')

        for selection in [[], ['PSI-69'], ['PSI-69', 'PSI-69'], ['PSI-69', 'missing'], ['PSI-69', 'PSI-25', 'PSI-26', 'PSI-107']]:
            assert request(base, '/api/compare', {'investigationIds': selection})[0] == 400
        status, comparison, _ = request(base, '/api/compare', {'investigationIds': ['PSI-25', 'PSI-69']})
        assert status == 200 and comparison['investigations'][0]['id'] == 'PSI-25'
        assert any(r['label'] == 'Fields in the downloaded CSV' for r in comparison['rows'])
        checked.append('Two/three-study selection validation and comparison provenance fields')

        status, answer, _ = request(base, '/api/ask', {'question': 'What caused fuel needle contamination in FLEX?', 'investigationIds': ['PSI-69']})
        assert status == 200 and answer['mode'] == 'retrieved'
        assert answer['sources'][0]['documentId'] == 'flex'
        assert any(s['pdfPage'] in [22, 23] for s in answer['sources'])
        assert all(s['documentId'] == 'flex' for s in answer['sources'])
        status, answer, _ = request(base, '/api/ask', {'question': 'xylophonexxyyzz quasarxxxyy', 'investigationIds': []})
        assert status == 200 and answer['mode'] == 'insufficient_evidence' and not answer['sources']
        assert request(base, '/api/ask', {'question': 'short'})[0] == 400
        checked.append('Actual PDF-page retrieval, study scope, no-hit abstention, and input limits')

        sample = request(base, '/api/experiments/flex')[1]['records']
        assert len(sample) == 12 and sample[1]['burning_rate_constant_mm2_s'] == .6
        assert sample[8]['burning_rate_constant_mm2_s'] is None
        assert request(base, '/api/documents/flex/file')[1][:4] == b'%PDF'
        assert request(base, '/api/documents/not-a-document/file')[0] == 404
        checked.append('Original PDF serving and real FLEX values/nulls')

        headers = request(base, '/api/meta', headers={'Origin': 'http://localhost:8080'})[2]
        assert headers.get('Access-Control-Allow-Origin') == 'http://localhost:8080'
        headers = request(base, '/api/meta', headers={'Origin': 'https://untrusted.example'})[2]
        assert 'Access-Control-Allow-Origin' not in headers
        checked.append('Allowed development origin and denied unrelated origin')

    fixture = ThreadingHTTPServer(('127.0.0.1', 5073), ModelFixture)
    thread = threading.Thread(target=fixture.serve_forever, daemon=True)
    thread.start()
    try:
        with app(args.dotnet, 5072, 'http://127.0.0.1:5073/chat/completions') as base:
            payload = {'question': 'What caused fuel needle contamination in FLEX?', 'investigationIds': ['PSI-69']}
            status, answer, _ = request(base, '/api/ask', payload)
            assert status == 200 and answer['mode'] == 'ai_rag'
            assert ModelFixture.calls[-1]['retrievedPassages']
            assert set(answer['sections'][0]['evidenceIds']) <= {s['id'] for s in answer['sources']}
            for variant in ['invalid_citation', 'null_section']:
                ModelFixture.variant = variant
                status, answer, _ = request(base, '/api/ask', payload)
                assert status == 200 and answer['mode'] == 'retrieved'
            checked.append('Model request includes retrieved passages; unknown citations/null output trigger fallback (local fixture)')
    finally:
        fixture.shutdown()
        fixture.server_close()
    print(json.dumps({'status': 'passed', 'checks': checked, 'live_model_tested': False}, indent=2))


if __name__ == '__main__':
    main()
