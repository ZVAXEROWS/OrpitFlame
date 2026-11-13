"""Verify downloaded SAME bytes and expose a local file catalog."""
import csv
import hashlib
import json
from pathlib import Path
import zipfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'sources' / 'same'
OUT = ROOT / 'datasets'


def main():
    records = json.loads((SOURCE / 'download_manifest.json').read_text(encoding='utf-8'))
    catalog = []
    for r in records:
        item = {k: r.get(k, '') for k in ('accession', 'doi', 'category', 'file_name', 'version', 'expected_bytes', 'status', 'local_file', 'sha256', 'resolver')}
        if r['status'] == 'downloaded':
            path = ROOT / r['local_file']
            data = path.read_bytes()
            assert len(data) == r['expected_bytes']
            assert hashlib.sha256(data).hexdigest() == r['sha256']
            suffix = path.suffix.lower()
            if suffix == '.pdf':
                assert data.startswith(b'%PDF-'), path.name
            elif suffix == '.xls':
                assert data.startswith(bytes.fromhex('D0CF11E0A1B11AE1')), path.name
            elif suffix == '.xlsx':
                with zipfile.ZipFile(path) as z:
                    assert z.testzip() is None
                    wb = ET.fromstring(z.read('xl/workbook.xml'))
                    item['sheets'] = '|'.join(n.attrib['name'] for n in wb.findall('.//{http://schemas.openxmlformats.org/spreadsheetml/2006/main}sheet'))
        catalog.append(item)
    fields = list(catalog[0]) + ['sheets']
    with (OUT / 'same_file_catalog.csv').open('w', encoding='utf-8', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(catalog)
    summary = {'studies': {}, 'checks': ['download sizes match inventory', 'SHA-256 recomputed', 'PDF/XLS signatures', 'XLSX archive integrity and sheet names'],
               'scope': 'File integrity only. Measurement values and scientific calibration have not been reviewed.'}
    for accession in ('PSI-102', 'PSI-101'):
        rows = [r for r in records if r['accession'] == accession]
        summary['studies'][accession] = {
            'downloaded_files': sum(r['status'] == 'downloaded' for r in rows),
            'downloaded_bytes': sum(r.get('bytes', 0) for r in rows if r['status'] == 'downloaded'),
            'errors': [r['file_name'] for r in rows if r['status'] == 'error'],
            'not_selected': sum(r['status'] == 'not_selected' for r in rows)}
    (OUT / 'same_download_verification.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print(json.dumps(summary, indent=2))


if __name__ == '__main__':
    main()
