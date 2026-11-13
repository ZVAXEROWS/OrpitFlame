"""Download bounded public SAME assets through PSI stable resolvers using curl TLS."""
import concurrent.futures
import hashlib
import json
from pathlib import Path
import subprocess
import urllib.parse
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'sources' / 'same'


def inventory():
    records = []
    for n in (102, 101):
        m = json.loads((ROOT / 'sources' / f'psi_{n}.json').read_text(encoding='utf-8'))
        seen = set()
        for e in m['experimentalTable'] + m['added']:
            key = (e['file_name'], e['version'])
            if key in seen:
                continue
            seen.add(key)
            category = e['remote_path'].split('/')[-2]
            selected = category in ('Experimental table', 'Analyzed Data', 'Reports', 'Science Documents', 'Reference Data')
            records.append({'accession': f'PSI-{n}', 'doi': m.get('doi'), 'file_name': e['file_name'],
                            'version': e['version'], 'category': category, 'expected_bytes': int(e['file_size']),
                            'selected': selected and not e.get('restricted', False),
                            'inventory_origin': 'experimentalTable' if e in m['experimentalTable'] else 'metadata.added'})
    return records


def fetch(record):
    r = dict(record)
    if not r['selected']:
        r['status'] = 'not_selected'
        return r
    folder = OUT / r['accession']
    folder.mkdir(parents=True, exist_ok=True)
    target = folder / r['file_name']
    r['local_file'] = str(target.relative_to(ROOT))
    endpoint = f"https://psi.nasa.gov/geode-py/ws/studies/{r['accession']}/download?" + urllib.parse.urlencode(
        {'file': r['file_name'], 'version': r['version']})
    r['resolver'] = endpoint
    partial = target.with_suffix(target.suffix + '.part')
    try:
        if not target.exists():
            if '--offline' in sys.argv:
                raise FileNotFoundError('No local asset; inventory reports ' + str(r['expected_bytes']) + ' bytes')
            subprocess.run(['curl.exe', '--fail', '--silent', '--location', '--max-time', '240', '--max-filesize', '40000000', endpoint, '--output', str(partial)], capture_output=True, check=True)
            if partial.stat().st_size != r['expected_bytes']:
                raise ValueError(f'Byte count mismatch: {partial.stat().st_size} vs {r["expected_bytes"]}')
            partial.replace(target)
        data = target.read_bytes()
        if len(data) != r['expected_bytes']:
            raise ValueError('Existing local asset byte count does not match inventory')
        r.update(status='downloaded', bytes=len(data), sha256=hashlib.sha256(data).hexdigest())
        print(f"OK {r['accession']} {r['category']} {len(data)} B", flush=True)
    except Exception as error:
        partial.unlink(missing_ok=True)
        # Never log subprocess args: they can contain signed URLs.
        r.update(status='error', error=type(error).__name__ + (': ' + str(error) if not isinstance(error, subprocess.CalledProcessError) else f' (curl exit {error.returncode})'))
        print(f"FAILED {r['accession']} {r['file_name']}: {r['error']}", flush=True)
    return r


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    records = inventory()
    (OUT / 'asset_inventory.json').write_text(json.dumps(records, indent=2), encoding='utf-8')
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        for r in pool.map(fetch, records):
            results.append(r)
    pending = OUT / 'download_manifest.pending'
    pending.write_text(json.dumps(results, indent=2), encoding='utf-8')
    pending.replace(OUT / 'download_manifest.json')
    print('DOWNLOADED', sum(r['status'] == 'downloaded' for r in results), 'ERRORS', sum(r['status'] == 'error' for r in results), flush=True)
