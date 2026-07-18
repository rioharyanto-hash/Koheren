"""
Script to analyze the Penawaran (Quotation) document template and extract all content and placeholders.
"""
from docx import Document
import re

template_path = r"f:\Dokumenku\Lusi\KOHEREN PC\PENAWARAN\TEMPLATE PENAWARAN RAYAP.docx"
doc = Document(template_path)

output = []
output.append("=" * 60)
output.append("PENAWARAN DOCUMENT TEMPLATE ANALYSIS")
output.append("=" * 60)
output.append("")

# Extract all paragraphs
output.append("PARAGRAPHS:")
output.append("-" * 40)
for i, para in enumerate(doc.paragraphs):
    text = para.text.strip()
    if text:
        output.append(f"[{i}] {text}")

output.append("")
output.append("TABLES:")
output.append("-" * 40)

# Extract all tables
for t_idx, table in enumerate(doc.tables):
    output.append(f"\nTable {t_idx}:")
    for r_idx, row in enumerate(table.rows):
        cells_text = []
        for cell in row.cells:
            cells_text.append(cell.text.strip())
        output.append(f"  Row {r_idx}: {cells_text}")

output.append("")
output.append("=" * 60)
output.append("IDENTIFIED DYNAMIC FIELDS/PLACEHOLDERS:")
output.append("=" * 60)

# Collect all text for analysis
all_text = "\n".join([p.text for p in doc.paragraphs] + [cell.text for t in doc.tables for r in t.rows for cell in r.cells])

# Pattern 1: FIELD : value format
pattern1 = re.findall(r'([A-Z][A-Z\s]+)\s*:\s*([^\n]+)', all_text)
for match in pattern1:
    field = match[0].strip()
    value = match[1].strip()
    output.append(f"  - {field}: '{value}'")

# Look for specific keywords likely to be placeholders
output.append("\nPotential Dynamic Values (Manual Check):")
keywords = ["Nomor", "Lampiran", "Perihal", "Kepada Yth", "Bpk", "Ibu", "Rp", "Jakarta"]
for kw in keywords:
    matches = re.findall(rf'{kw}[^\n]+', all_text)
    for m in matches:
        output.append(f"  - {m.strip()}")

# Write output to file
with open('penawaran_analysis.txt', 'w', encoding='utf-8') as f:
    f.write('\n'.join(output))

print("Analysis saved to penawaran_analysis.txt")
