"""Reproduce file-level audits and export a visually checked FLEX sample.

This is a data-readiness audit, not a scientific validation of all NASA records.
Run from any working directory with Python 3 (standard library only).
"""
from pathlib import Path
from collections import Counter, defaultdict
from decimal import Decimal, InvalidOperation
from datetime import datetime
import csv
import hashlib
import io
import json
import re

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ROOT / 'sources'
EVIDENCE = ROOT / 'evidence'
DATA = ROOT / 'data'
AUDIT_DATE = '2026-11-07'


def load_csv(path):
    raw = path.read_bytes()
    try:
        content, encoding = raw.decode('utf-8-sig'), 'utf-8-sig'
    except UnicodeDecodeError:
        content, encoding = raw.decode('cp1252'), 'cp1252-compatible'
    reader = csv.DictReader(io.StringIO(content, newline=''))
    rows = list(reader)
    if any(None in row for row in rows):
        raise ValueError(f'Unexpected row width in {path.name}')
    return reader.fieldnames, rows, encoding


def decimal_or_none(value):
    try:
        return Decimal(value.strip()) if value.strip() else None
    except InvalidOperation:
        return None


def report_rows():
    pages = (SOURCES / 'flex_report_layout.txt').read_text().split('\f')
    rows = []
    # Table IX occupies printed pages 20-28 (PDF pages 26-34).
    for pdf_page, page in enumerate(pages[25:34], start=26):
        for line in page.splitlines():
            if re.match(r'^FLEX[–−-]\d{3}\s', line):
                tokens = line.split()
                if len(tokens) != 15:
                    raise ValueError(f'Unexpected Table IX row: {line}')
                rows.append({'tokens': tokens, 'pdf_page': pdf_page,
                             'printed_page': pdf_page - 6, 'raw_line': line})
    return rows


def canonical_token(value):
    value = value.strip()
    if value in ['', '–', '−', '-']:
        return None
    # Approximation markers are retained in raw data but ignored only for linkage.
    try:
        return str(Decimal(value.lstrip('~')).normalize())
    except InvalidOperation:
        return value


def normalized_date(value):
    for pattern in ['%m/%d/%Y', '%m/%d/%y']:
        try:
            return datetime.strptime(value, pattern).date().isoformat()
        except ValueError:
            pass
    raise ValueError(f'Unrecognized date: {value}')


def main():
    EVIDENCE.mkdir(exist_ok=True)
    DATA.mkdir(exist_ok=True)
    audits = {}
    datasets = {}
    for accession in [69, 26, 25, 107]:
        path = SOURCES / f'psi_{accession}_table.csv'
        headers, rows, encoding = load_csv(path)
        datasets[accession] = rows
        signatures = Counter(tuple(row[h] for h in headers) for row in rows)
        audits[str(accession)] = {
            'source_url': f'https://psi.nasa.gov/physci/repo/data/investigations/PSI-{accession}',
            'file': str(path.relative_to(ROOT)), 'encoding': encoding,
            'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
            'data_rows': len(rows), 'columns': headers,
            'exact_distinct_rows': len(signatures),
            'exact_duplicate_excess': sum(n - 1 for n in signatures.values()),
            'blank_counts': {h: sum(not row[h].strip() for row in rows) for h in headers},
            'nonnumeric_nonblank_tokens': {
                h: sorted({row[h] for row in rows if row[h].strip() and decimal_or_none(row[h]) is None})
                for h in headers if any(term in h.lower() for term in ['diameter', 'rate', 'pressure', 'composition', 'o2', 'ppm'])
            },
            'verification': 'verified_file_contents; scientific_mapping_requires_review'
        }
    flex = datasets[69]
    report = report_rows()
    # Link by CIR ID and the full scientific row payload, never CIR ID alone.
    headers = list(flex[0])
    lookup = defaultdict(list)
    for row in report:
        key = tuple(canonical_token(t) for t in row['tokens'][1:])
        # Report date uses a two-digit year, PSI uses four digits.
        date_key = normalized_date(row['tokens'][2])
        key = (key[0], date_key) + key[2:]
        lookup[key].append(row)
    links = []
    for record_index, row in enumerate(flex, start=1):
        key = tuple(canonical_token(row[h]) for h in headers[1:])
        key = (key[0], normalized_date(row['Test Date'])) + key[2:]
        candidates = lookup.get(key, [])
        links.append({'csv_record_index': record_index, 'psi_test_number': row[headers[0]],
                      'cir_identifier': row[headers[1]],
                      'report_tests': [r['tokens'][0].replace('–', '-') for r in candidates]})
    numbers = {int(r['tokens'][0][-3:]) for r in report}
    by_id = defaultdict(list)
    for r in report:
        by_id[r['tokens'][1]].append(r['tokens'][0].replace('–', '-'))
    audits['flex_report'] = {
        'table_ix_rows_detected': len(report), 'largest_table_test_number': max(numbers),
        'absent_ids_within_1_to_280': sorted(set(range(1, 281)) - numbers),
        'abstract_test_count': 284, 'duplicate_cir_identifiers': {k:v for k,v in by_id.items() if len(v)>1},
        'psi_identifiers_missing_from_report': sorted({r['FLEX Identifier'] for r in flex} - set(by_id)),
        'report_identifiers_absent_from_psi': sorted(set(by_id) - {r['FLEX Identifier'] for r in flex}),
        'unique_payload_matches': sum(len(x['report_tests']) == 1 for x in links),
        'unmatched_payloads': [x for x in links if not x['report_tests']],
        'renumbered_payloads': [x for x in links if len(x['report_tests']) == 1 and int(x['report_tests'][0][-3:]) != int(x['psi_test_number'])],
        'note': 'Table IX uses initial nominal mixture fractions; do not substitute for detailed atmosphere histories.'
    }
    sample = []
    for index in range(12):
        raw = flex[index]
        match = report[index]
        assert len(links[index]['report_tests']) == 1
        assert links[index]['report_tests'][0] == match['tokens'][0].replace('–', '-')
        number = int(raw['FLEX Test #'])
        sample.append({
            'record_id': f'nasa-tp-2015-216046:table-ix:FLEX-{number:03}',
            'report_test_id': f'FLEX-{number:03}',
            'psi_test_number_raw': raw['FLEX Test #'],
            'cir_identifier': raw['FLEX Identifier'],
            'test_date': datetime.strptime(raw['Test Date'], '%m/%d/%Y').date().isoformat(),
            'test_time_gmt': raw['Test GMT'] or None,
            'fuel': raw['Fuel'],
            'pressure_mmhg': float(raw['Ambient pressure; mmHg']),
            'initial_nominal_mole_fraction_o2': float(raw[headers[6]]),
            'initial_nominal_mole_fraction_n2': float(raw[headers[7]]),
            'initial_nominal_mole_fraction_co2': float(raw[headers[8]]),
            'initial_nominal_mole_fraction_he': float(raw[headers[9]]),
            'initial_diameter_mm': float(raw[headers[10]]) if raw[headers[10]] else None,
            'visible_extinction_diameter_mm': float(raw[headers[11]]) if raw[headers[11]] else None,
            'burning_rate_constant_mm2_s': float(raw[headers[12]]) if raw[headers[12]] else None,
            'burn_time_s': float(raw[headers[13]]) if raw[headers[13]] else None,
            'test_end_raw': raw['Test end'],
            'support_fiber': None, 'drift_velocity_mm_s': None, 'ambient_temperature_k': None,
            'verification_status': 'verified_transcription_pdf_visual_and_psi_csv',
            'comparison_readiness': 'descriptive_only_until_critical_conditions_reviewed',
            'quality_flags': ['early_campaign_igniter_imaging_issue' if number <= 9 else 'campaign_contamination_caveat',
                              'unknown_contaminant_amount', 'missing_support_and_drift_metadata'],
            'missing_numeric_reason': 'not_listed_in_table; no_zero_imputation',
            'source_report_url': 'https://ntrs.nasa.gov/citations/20150023456',
            'source_psi_url': 'https://psi.nasa.gov/physci/repo/data/investigations/PSI-69',
            'pdf_page': match['pdf_page'], 'printed_page': match['printed_page'],
            'table': 'IX', 'csv_record_index': index + 1, 'csv_physical_line': index + 2,
            'burning_rate_unit_correction_basis': 'Table IX header: mm2/s; PSI header incorrectly abbreviated to mm',
            'source_csv_sha256': audits['69']['sha256'],
            'raw_psi_record': raw
        })
    (DATA / 'flex_verified_sample.json').write_text(json.dumps(sample, indent=2) + '\n')
    # CSV is a machine-readable ETL intermediate; the full records/provenance are JSON.
    simple = [{k:v for k,v in r.items() if k not in ['raw_psi_record','quality_flags']} for r in sample]
    with (DATA / 'flex_verified_sample.csv').open('w', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=list(simple[0]))
        writer.writeheader()
        writer.writerows(simple)
    (EVIDENCE / 'source_audit.json').write_text(json.dumps({'audit_date': AUDIT_DATE, 'datasets': audits}, indent=2)+'\n')
    (EVIDENCE / 'flex_report_psi_crosswalk.json').write_text(json.dumps(links, indent=2)+'\n')
    hashes = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
              for p in sorted(SOURCES.iterdir()) if p.is_file() and p.suffix != '.js'}
    (EVIDENCE / 'source_checksums.json').write_text(json.dumps(hashes, indent=2)+'\n')
    print(json.dumps({'rows': {k:v['data_rows'] for k,v in audits.items() if 'data_rows' in v},
                      'report_rows':len(report), 'sample_rows':len(sample),
                      'unique_payload_matches':audits['flex_report']['unique_payload_matches'],
                      'unmatched_payloads':len(audits['flex_report']['unmatched_payloads']),
                      'renumbered_payloads':len(audits['flex_report']['renumbered_payloads'])},indent=2))

if __name__ == '__main__':
    main()
