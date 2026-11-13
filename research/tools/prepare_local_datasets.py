"""Lossless, offline preparation of the downloaded PSI experimental tables."""
import csv
import hashlib
import io
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'datasets'
STUDIES = {69: 'flex', 26: 'bass', 25: 'bass_ii', 107: 'spice', 102: 'same', 101: 'same_r'}


def build():
    OUT.mkdir(exist_ok=True)
    manifest = []
    for accession, name in STUDIES.items():
        source = ROOT / 'sources' / f'psi_{accession}_table.csv'
        if accession in (102, 101):
            metadata = json.loads((ROOT / 'sources' / f'psi_{accession}.json').read_text(encoding='utf-8'))
            source = ROOT / 'sources' / 'same' / f'PSI-{accession}' / metadata['experimentalTable'][0]['file_name']
        raw = source.read_bytes()
        encoding = 'cp1252' if accession == 69 else 'utf-8-sig'
        table = list(csv.reader(io.StringIO(raw.decode(encoding))))
        headers, rows = table[0], [row for row in table[1:] if row]
        assert all(len(row) == len(headers) for row in rows)
        columns = [re.sub(r'[^a-z0-9]+', '_', h.strip().lower()).strip('_') for h in headers]
        assert len(columns) == len(set(columns))
        counts = Counter(tuple(row) for row in rows)
        first = {}
        records = []
        for number, row in enumerate(rows, 2):
            key = tuple(row)
            first.setdefault(key, number)
            # Preserve every source value, including whitespace, censoring and approximations.
            records.append({'record_id': f'PSI-{accession}:csv:{number}',
                            'source_row': number, 'duplicate_of_source_row': first[key] if first[key] != number else '',
                            **dict(zip(columns, row))})
        with (OUT / f'{name}.csv').open('w', encoding='utf-8', newline='') as stream:
            writer = csv.DictWriter(stream, fieldnames=list(records[0]))
            writer.writeheader()
            writer.writerows(records)
        (OUT / f'{name}.json').write_text(json.dumps(records, ensure_ascii=False, indent=2), encoding='utf-8')
        metadata = json.loads((ROOT / 'sources' / f'psi_{accession}.json').read_text(encoding='utf-8'))
        manifest.append({'study': name, 'accession': f'PSI-{accession}', 'doi': metadata.get('doi'),
                         'source_url': f'https://psi.nasa.gov/physci/repo/data/investigations/PSI-{accession}',
                         'source_file': str(source.relative_to(ROOT)), 'source_bytes': len(raw),
                         'source_sha256': hashlib.sha256(raw).hexdigest(), 'source_encoding': encoding,
                         'rows': len(rows), 'duplicate_excess_rows': sum(n-1 for n in counts.values()),
                         'blank_cells': {c: sum(not row[i].strip() for row in rows) for i, c in enumerate(columns)},
                         'column_mapping': dict(zip(columns, headers)),
                         'local_csv': f'{name}.csv', 'local_json': f'{name}.json'})
        # Verify exported values against the original, independently of encoding.
        with (OUT / f'{name}.csv').open(encoding='utf-8', newline='') as stream:
            exported = list(csv.DictReader(stream))
        assert [[r[c] for c in columns] for r in exported] == rows
    (OUT / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps([{'study': m['study'], 'rows': m['rows'], 'bytes': m['source_bytes'],
                       'duplicates': m['duplicate_excess_rows']} for m in manifest], indent=2))


if __name__ == '__main__':
    build()
