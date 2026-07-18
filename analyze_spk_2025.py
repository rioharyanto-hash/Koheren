"""
Script to analyze the SPK template and a filled sample from the SPK 2025 folder.
"""
from docx import Document
import os

folder = r"f:\Dokumenku\Lusi\KOHEREN PC\SPK 2025"
template_path = os.path.join(folder, "template SPK.docx")
sample_path = os.path.join(folder, "SPK - 026 IBU RUTH.docx")

def analyze_file(path, label):
    if not os.path.exists(path):
        return f"{label} not found at {path}"
    
    doc = Document(path)
    lines = [f"=== {label} ANALYSIS ===", f"Path: {path}", ""]
    
    lines.append("PARAGRAPHS:")
    for i, p in enumerate(doc.paragraphs):
        text = p.text.strip()
        if text:
            lines.append(f"[{i}] {text}")
            
    lines.append("\nTABLES:")
    for t_idx, table in enumerate(doc.tables):
        lines.append(f"Table {t_idx}:")
        for r_idx, row in enumerate(table.rows):
            cells = [cell.text.strip() for cell in row.cells]
            if any(cells):
                lines.append(f"  Row {r_idx}: {cells}")
    
    return "\n".join(lines)

analysis = analyze_file(template_path, "TEMPLATE")
analysis += "\n\n" + "="*60 + "\n\n"
analysis += analyze_file(sample_path, "SAMPLE (IBU RUTH)")

with open('spk_2025_analysis.txt', 'w', encoding='utf-8') as f:
    f.write(analysis)

print("Analysis saved to spk_2025_analysis.txt")
