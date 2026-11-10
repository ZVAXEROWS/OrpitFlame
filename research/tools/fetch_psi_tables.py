"""Fetch public PSI tables through the same endpoint used by the PSI frontend."""
import concurrent.futures
import hashlib
import json
from pathlib import Path
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parents[1]

def fetch(accession):
    metadata = json.loads((ROOT / 'sources' / f'psi_{accession}.json').read_text())
    entry = metadata['experimentalTable'][0]
    query = urllib.parse.urlencode({'file': entry['file_name'], 'version': entry['version'], 'redirect': 'false'})
    endpoint = f'https://psi.nasa.gov/geode-py/ws/studies/PSI-{accession}/download?{query}'
    record = {'accession': f'PSI-{accession}', 'endpoint': endpoint, 'metadata_file_name': entry['file_name']}
    try:
        with urllib.request.urlopen(endpoint, timeout=35) as response:
            result = response.read().decode()
        # Signed links expire; preserve the stable request URL rather than credentials.
        try:
            parsed = json.loads(result)
            result = parsed if isinstance(parsed, str) else parsed.get('url', '')
        except json.JSONDecodeError:
            pass
        if not result.startswith('https://'):
            raise ValueError('Download endpoint did not return an HTTPS file URL: ' + result[:100])
        with urllib.request.urlopen(result, timeout=35) as response:
            data = response.read()
            record.update(status=response.status, content_type=response.headers.get('content-type'))
        destination = ROOT / 'sources' / f'psi_{accession}_table.csv'
        destination.write_bytes(data)
        record.update(bytes=len(data), sha256=hashlib.sha256(data).hexdigest(), local_file=str(destination.relative_to(ROOT)))
    except Exception as error:
        record['error'] = str(error)
    print(json.dumps(record), flush=True)
    return record

if __name__ == '__main__':
    records = list(concurrent.futures.ThreadPoolExecutor(4).map(fetch, [69, 26, 25, 107]))
    (ROOT / 'evidence' / 'psi_table_downloads.json').write_text(json.dumps(records, indent=2))
