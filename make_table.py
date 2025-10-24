from docx import Document
from docx.shared import Inches
import os

# --- Input files ---
order_file = "order.txt"
output_docx = "orbitals_summary.docx"

# --- Create Word document ---
doc = Document()
doc.add_heading("Orbital Images Summary", level=1)

# --- Read order list ---
with open(order_file, "r") as f:
    names = [line.strip() for line in f if line.strip()]

# --- Create table ---
table = doc.add_table(rows=1, cols=3)
hdr_cells = table.rows[0].cells
hdr_cells[0].text = "Name"
hdr_cells[1].text = "Top View"
hdr_cells[2].text = "Side View"

# --- Add each entry ---
for name in names:
    row_cells = table.add_row().cells
    row_cells[0].text = name

    top_file = f"{name}_top.png"
    side_file = f"{name}_side.png"

    if os.path.exists(top_file):
        paragraph = row_cells[1].paragraphs[0]
        run = paragraph.add_run()
        run.add_picture(top_file, width=Inches(1.5))

    if os.path.exists(side_file):
        paragraph = row_cells[2].paragraphs[0]
        run = paragraph.add_run()
        run.add_picture(side_file, width=Inches(1.5))

# --- Save the document ---
doc.save(output_docx)
print(f"✅ Saved Word file: {output_docx}")
