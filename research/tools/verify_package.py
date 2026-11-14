"""Check delivered research artifacts, not the unimplemented OrbitFlame product."""
from pathlib import Path
from decimal import Decimal
import hashlib
import json
import re
import sqlite3

ROOT = Path(__file__).resolve().parents[1]


def main():
    checks = []
    sample = json.loads((ROOT / 'data/flex_verified_sample.json').read_text())
    assert len(sample) == 12
    assert len({r['record_id'] for r in sample}) == 12
    checks.append('12 unique source-qualified sample records')

    # Independently transcribed from rendered Table IX, printed p20 / PDF p26.
    expected = [
        ('20CAL08', 757.7, 1.69, .89, .52, 4.3, 'Disruption'),
        ('20CAL10', 762., 1.86, .94, .60, 5., 'Extinction'),
        ('20CAL12', 764.2, 1.61, .92, .58, 3.2, 'Extinction'),
        ('30CAL02', 760., 2.06, None, .60, 7.64, 'Extinction'),
        ('30CAL03', 760., 1.92, .81, .48, 6.34, 'Extinction'),
        ('40CAL01', 760., 2.54, 1.53, .51, 9.6, 'Extinction'),
        ('20CAL13', 761.3, 1.87, None, .67, 5.3, 'Disruption'),
        ('30CAL06', 762.4, 2.95, None, .79, 14.8, 'Disruption'),
        ('30CAL07', 760., None, None, None, None, 'Disruption'),
        ('256F002', 2319.7, 3.86, None, .37, 13.6, 'Extinction'),
        ('256R001', 2318.8, 3.03, None, .40, 16.5, 'Extinction'),
        ('264F003', 2319.9, 2.74, None, None, None, 'Disruption'),
    ]
    fields = ['cir_identifier', 'pressure_mmhg', 'initial_diameter_mm',
              'visible_extinction_diameter_mm', 'burning_rate_constant_mm2_s',
              'burn_time_s', 'test_end_raw']
    for index, (row, gold) in enumerate(zip(sample, expected), 1):
        assert tuple(row[f] for f in fields) == gold, index
        assert row['pdf_page'] == 26 and row['printed_page'] == 20
        assert row['support_fiber'] is None and row['drift_velocity_mm_s'] is None
        assert row['comparison_readiness'].startswith('descriptive_only')
        mix = [row[f'initial_nominal_mole_fraction_{s}'] for s in ['o2', 'n2', 'co2', 'he']]
        assert abs(sum(mix) - 1) < 1e-12
    checks.append('independent Table IX sample values, nulls, mixtures and source locations')

    audit = json.loads((ROOT / 'evidence/source_audit.json').read_text())['datasets']
    assert {k:audit[k]['data_rows'] for k in ['69','26','25','107']} == {'69':274,'26':122,'25':129,'107':469}
    assert audit['107']['exact_distinct_rows'] == 435
    assert audit['107']['exact_duplicate_excess'] == 34
    assert audit['flex_report']['table_ix_rows_detected'] == 276
    assert audit['flex_report']['unique_payload_matches'] == 274
    assert not audit['flex_report']['unmatched_payloads']
    assert len(audit['flex_report']['renumbered_payloads']) == 119
    checks.append('file counts, duplicate counts and FLEX full-payload linkage')

    hashes = json.loads((ROOT / 'evidence/source_checksums.json').read_text())
    for relative_path, expected_hash in hashes.items():
        assert hashlib.sha256((ROOT / relative_path).read_bytes()).hexdigest() == expected_hash
    checks.append(f'{len(hashes)} source/extract checksum matches')

    con = sqlite3.connect(':memory:')
    con.executescript((ROOT / 'schema.sql').read_text())
    assert len(con.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()) == 14
    assert not con.execute('PRAGMA foreign_key_check').fetchall()
    assert con.execute("SELECT multiplier_to_si FROM unit WHERE code='mm2/s'").fetchone()[0] == 1e-6
    # Invalid relationships and unit definitions must be rejected by the proposed DDL.
    try:
        con.execute("INSERT INTO unit VALUES ('bad','L','m',-1,0)")
    except sqlite3.IntegrityError:
        pass
    else:
        raise AssertionError('Negative conversion multiplier was accepted')
    try:
        con.execute("INSERT INTO experiment_relationship VALUES ('missing-a','missing-b','repeat','test',NULL)")
    except sqlite3.IntegrityError:
        pass
    else:
        raise AssertionError('Unknown experiment relationship was accepted')
    checks.append('14-table SQLite DDL, unit factor and representative integrity constraints')

    cases = json.loads((ROOT / 'evaluation_cases.json').read_text())['cases']
    assert len(cases) == 20 and len({c['id'] for c in cases}) == 20
    assert all(c['implementation_test_status'] == 'not_run' for c in cases)
    assert Decimal(str(sample[1]['burning_rate_constant_mm2_s'])) - Decimal(str(sample[2]['burning_rate_constant_mm2_s'])) == Decimal('.02')
    checks.append('20 distinctly labeled evaluation specifications and reference subtraction')

    # Preserve verification of the historical research without treating it as the active plan.
    report = (ROOT / 'ORBITFLAME_RESEARCH_2026-11-07.md').read_text()
    section_numbers = [int(m.group(1)) for m in re.finditer(r'^## (\d+)\.', report, re.M)]
    assert section_numbers == list(range(1, 19))
    catalog = json.loads((ROOT.parent / 'data/investigations.json').read_text())
    studies = catalog['investigations']
    baseline_ids = {'PSI-69', 'PSI-26', 'PSI-25', 'PSI-107'}
    assert baseline_ids <= {s['id'] for s in studies}
    for study in studies:
        if study['id'] not in baseline_ids: continue
        accession = study['id'].split('-')[1]
        assert study['csvRowCount'] == audit[accession]['data_rows']
        assert study['localCsvSha256'] == audit[accession]['sha256']
        assert (ROOT.parent / study['localCsv']).exists()
        assert (ROOT.parent / study['localMetadata']).exists()
        evidence_ids = {e['id'] for e in study['evidence']}
        for reason in study['relevanceReasons'].values():
            assert set(reason['evidenceIds']) <= evidence_ids
    checks.append('four curated investigation records, evidence IDs and audited source linkage')

    for path in [ROOT.parent / 'README.md', ROOT.parent / 'PLAN.md', ROOT / 'DATA_AUDIT.md',
                 ROOT / 'ORBITFLAME_RESEARCH_AND_PLAN.md', ROOT / 'ORBITFLAME_RESEARCH_2026-11-07.md',
                 ROOT / 'CHALLENGE_REVIEW_2026-11-11.md']:
        content = path.read_text()
        assert content.count('```') % 2 == 0
        for target in re.findall(r'\]\(([^)]+)\)', content):
            if target.startswith(('https://', 'http://', '#')):
                continue
            assert (path.parent / target.split('#')[0]).exists(), (path, target)
    checks.append('historical 18-section report, active plan links and closed code fences')

    result = {'scope':'research_package_only', 'product_benchmarks':'not_run',
              'date':'2026-11-11', 'status':'passed', 'checks':checks}
    (ROOT / 'evidence/package_verification.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))


if __name__ == '__main__':
    main()
