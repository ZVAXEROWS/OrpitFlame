"""Render one original PDF page. Used by the local API, with validated paths supplied by the server."""
import sys
from pathlib import Path
import fitz
pdf_path,page_number,output=sys.argv[1:]
with fitz.open(pdf_path) as pdf:
    page=pdf[int(page_number)-1]
    target=Path(output);target.parent.mkdir(parents=True,exist_ok=True)
    temporary=target.with_suffix('.tmp.png')
    page.get_pixmap(matrix=fitz.Matrix(1.5,1.5),alpha=False).save(temporary)
    temporary.replace(target)
