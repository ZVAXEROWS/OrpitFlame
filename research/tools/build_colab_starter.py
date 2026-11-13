"""Generate a self-contained notebook without requiring a Google account locally."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
cells = []


def cell(kind, source):
    entry = {'cell_type': kind, 'metadata': {}, 'source': source.splitlines(True)}
    if kind == 'code':
        entry.update(execution_count=None, outputs=[])
    cells.append(entry)


cell('markdown', '''# NASA PSI starter (Colab or local Jupyter)
Run the first two code cells to fetch six small original experimental tables (about 83 KB total), including SAME and SAME-R.
No credentials are required for these known public files. Source measurements remain strings.
This notebook has been syntax-checked locally; network execution in Colab has not been performed.
Full FLEX-2 is listed as 1.11 TB: select individual assets instead of downloading the archive.
''')
cell('code', '''import csv, hashlib, io, json
from pathlib import Path
from urllib.parse import urlencode, urlparse
from urllib.request import urlopen

OUT = Path('psi_data')
OUT.mkdir(exist_ok=True)

def download_psi(accession, filename, version, max_bytes=100 * 1024**2):
    # Follow PSI's normal download redirect; redirect=false returned empty responses in the live audit.
    endpoint = f'https://psi.nasa.gov/geode-py/ws/studies/{accession}/download?' + urlencode(
        {'file': filename, 'version': version})
    destination = OUT / Path(filename).name
    partial = destination.with_suffix(destination.suffix + '.part')
    size = 0
    digest = hashlib.sha256()
    try:
        with urlopen(endpoint, timeout=120) as response:
            if urlparse(response.url).scheme != 'https':
                raise ValueError('Expected HTTPS download')
            if int(response.headers.get('Content-Length', 0)) > max_bytes:
                raise ValueError('Asset exceeds configured download limit')
            with partial.open('wb') as stream:
                while chunk := response.read(1024 * 1024):
                    size += len(chunk)
                    if size > max_bytes:
                        raise ValueError('Asset exceeds configured download limit')
                    digest.update(chunk)
                    stream.write(chunk)
        partial.replace(destination)
    except Exception:
        partial.unlink(missing_ok=True)
        raise
    return {'accession': accession, 'file': filename, 'version': version,
            'bytes': size, 'sha256': digest.hexdigest(), 'resolver': endpoint,
            'local_file': str(destination)}
''')
entries = []
for accession in [69, 26, 25, 107, 102, 101]:
    metadata = json.loads((ROOT / 'sources' / f'psi_{accession}.json').read_text(encoding='utf-8'))
    entry = metadata['experimentalTable'][0]
    entries.append((f'PSI-{accession}', entry['file_name'], entry['version']))
cell('code', 'TABLES = ' + repr(entries) + '''
downloads = [download_psi(*entry) for entry in TABLES]
(OUT / 'downloads.json').write_text(json.dumps(downloads, indent=2))
for item in downloads:
    encoding = 'cp1252' if item['accession'] == 'PSI-69' else 'utf-8-sig'
    rows = list(csv.reader(io.StringIO(Path(item['local_file']).read_bytes().decode(encoding))))
    print(item['accession'], len([r for r in rows[1:] if r]), 'rows;', item['bytes'], 'bytes')
''')
cell('markdown', '''## Select larger assets explicitly
Open the investigation's **Data files and documents** section in PSI. Copy the exact file name and version into SELECTED below. The example cell does nothing until you add files. Total download budget is 1 GB, with a 256 MB per-file cap. Increase deliberately only after checking available disk space. Files are downloaded, not extracted or executed.

For persistent storage, mount your own Drive in Colab and change OUT to a folder you choose. This notebook does not create a Google account, mount Drive or upload this repository.

Read the repository's research/DATA_AUDIT.md before numerical analysis. FLEX burning-rate unit is mm²/s despite the CSV header. BASS is a test index. Preserve missing, approximate and censored values. Repeated SPICE rows do not establish repeated independent experiments.
''')
cell('code', '''SELECTED = []  # tuples: ('PSI-68', 'exact_filename_from_PSI', file_version)
TOTAL_BUDGET = 1024**3
PER_FILE_LIMIT = 256 * 1024**2
used = 0
selected_manifest = []
for accession, filename, version in SELECTED:
    remaining = TOTAL_BUDGET - used
    if remaining <= 0:
        raise ValueError('Total download budget exhausted')
    record = download_psi(accession, filename, version, min(PER_FILE_LIMIT, remaining))
    used += record['bytes']
    selected_manifest.append(record)
    (OUT / 'selected_downloads.json').write_text(json.dumps(selected_manifest, indent=2))
print('Selected downloads:', len(selected_manifest), 'Total bytes:', used)
''')
notebook = {'cells': cells, 'metadata': {'kernelspec': {'display_name': 'Python 3', 'language': 'python', 'name': 'python3'},
            'colab': {'name': 'psi_starter_colab.ipynb'}}, 'nbformat': 4, 'nbformat_minor': 5}
for item in cells:
    if item['cell_type'] == 'code':
        compile(''.join(item['source']), '<notebook>', 'exec')
path = ROOT / 'datasets' / 'psi_starter_colab.ipynb'
path.write_text(json.dumps(notebook, indent=2), encoding='utf-8')
print(path)
