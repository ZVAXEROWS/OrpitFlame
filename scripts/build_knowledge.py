"""Build page-aware retrieval passages from the NASA text extracts already audited.

No new measurements are extracted. Printed page numbering is recorded only where
the report's PDF-to-printed-page offset has been checked.
"""
from pathlib import Path
import hashlib
import json
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SPECS = [
    ('flex', 'NASA/TP-2015-216046 — FLEX', ['PSI-69'],
     'flex_report_layout.txt', 'flex_report.pdf',
     'https://ntrs.nasa.gov/citations/20150023456',
     [7, 8, 9, 10, 11, 13, 14, 15, 22, 23, 25], 6),
    ('bass-ii', 'Combustion of Solids in Microgravity — BASS-II', ['PSI-25'],
     'bass_ii_report.txt', 'bass_ii_report.pdf',
     'https://ntrs.nasa.gov/citations/20160000593', None, None),
    ('spice', 'SPICE 30-day postflight report and attached research paper', ['PSI-107'],
     'spice_postflight.txt', 'spice_postflight.pdf',
     'https://psi.nasa.gov/physci/repo/data/investigations/PSI-107', None, None),
]


def main():
    passages, documents = [], []
    for doc_id, title, investigations, text_file, pdf_file, url, selected, offset in SPECS:
        pdf = ROOT / 'research/sources' / pdf_file
        # Poppler reading-order extraction avoids interleaving the two PDF columns.
        # The archived layout extract remains the reference for the separate table audit.
        extraction = subprocess.run(['pdftotext', str(pdf), '-'], capture_output=True, text=True, check=True)
        pages = extraction.stdout.split('\f')
        documents.append({'id': doc_id, 'title': title, 'investigationIds': investigations,
                          'sourceUrl': url, 'fileName': pdf_file,
                          'sha256': hashlib.sha256(pdf.read_bytes()).hexdigest()})
        for page_number, page in enumerate(pages, 1):
            if selected is not None and page_number not in selected:
                continue
            # Original PDF remains authoritative for equations, tables, and diagnostic definitions.
            page = re.sub(r'(\w)-\n(\w)', r'\1\2', page)
            lines = [re.sub(r'\s+', ' ', line).strip() for line in page.splitlines()]
            text = ' '.join(line for line in lines if line and not line.isdigit()
                            and not re.fullmatch(r'NASA/TP[—–-]2015-216046', line))
            words = text.split()
            if len(words) < 25:
                continue
            for start in range(0, len(words), 200):
                chunk = ' '.join(words[start:start+250])
                if len(chunk.split()) < 25:
                    continue
                passages.append({'id': f'{doc_id}:p{page_number}:c{start//200+1}',
                                 'documentId': doc_id, 'title': title,
                                 'investigationIds': investigations,
                                 'pdfPage': page_number,
                                 'printedPage': str(page_number-offset) if offset else None,
                                 'url': url, 'text': chunk,
                                 'extractionStatus': 'page_aware_text; inspect_original_for_layout_and_scope'})
    output = {'version': 1, 'method': 'Page-aware text chunks; lexical BM25 retrieval at runtime',
              'documents': documents, 'passages': passages}
    (ROOT / 'data/knowledge.json').write_text(json.dumps(output, indent=2)+'\n')
    print(f'Built {len(passages)} passages from {len(documents)} original NASA PDFs.')


if __name__ == '__main__':
    main()
