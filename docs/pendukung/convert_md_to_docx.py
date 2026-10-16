"""
GlukoLens - Konverter Markdown ke DOCX (v2)
Menggunakan python-docx dengan pendekatan hex string untuk warna.
"""

import sys, io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8', errors='replace')

import os
import re
from pathlib import Path
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_ALIGN_VERTICAL
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

# ─── Warna sebagai hex string ─────────────────────────────────────────────────
HEX_PRIMARY   = "2B6CB0"   # Biru tua (heading 1)
HEX_ACCENT    = "1A5676"   # Biru-hijau (heading 2)
HEX_GREEN     = "276F49"   # Hijau (heading 3)
HEX_TABLE_HDR = "1E406E"   # Biru gelap (header tabel)
HEX_TABLE_ALT = "EBF4FF"   # Biru sangat muda (baris genap)
HEX_WHITE     = "FFFFFF"
HEX_TEXT      = "1A202C"   # Teks utama
HEX_CODE_FG   = "C7254E"   # Merah kode inline
HEX_CODE_BG   = "F1F5F9"   # Latar blok kode
HEX_BORDER    = "2B6CB0"   # Warna garis

FONT_BODY = "Calibri"
FONT_CODE = "Courier New"


def rgb_from_hex(hex_str: str) -> RGBColor:
    """Membuat RGBColor dari hex string 6 digit."""
    r = int(hex_str[0:2], 16)
    g = int(hex_str[2:4], 16)
    b = int(hex_str[4:6], 16)
    return RGBColor(r, g, b)


def set_cell_bg(cell, hex_color: str):
    """Mewarnai latar sel tabel."""
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    # Hapus shd lama jika ada
    for old in tcPr.findall(qn('w:shd')):
        tcPr.remove(old)
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hex_color)
    tcPr.append(shd)


def add_bottom_border(para, hex_color: str, sz: str = "6"):
    """Menambahkan garis bawah pada paragraf."""
    pPr = para._p.get_or_add_pPr()
    # Hapus pBdr lama
    for old in pPr.findall(qn('w:pBdr')):
        pPr.remove(old)
    pBdr = OxmlElement('w:pBdr')
    bottom = OxmlElement('w:bottom')
    bottom.set(qn('w:val'), 'single')
    bottom.set(qn('w:sz'), sz)
    bottom.set(qn('w:space'), '4')
    bottom.set(qn('w:color'), hex_color)
    pBdr.append(bottom)
    pPr.append(pBdr)


def add_left_border(para, hex_color: str, sz: str = "12"):
    """Menambahkan garis kiri (blockquote style)."""
    pPr = para._p.get_or_add_pPr()
    for old in pPr.findall(qn('w:pBdr')):
        pPr.remove(old)
    pBdr = OxmlElement('w:pBdr')
    left = OxmlElement('w:left')
    left.set(qn('w:val'), 'single')
    left.set(qn('w:sz'), sz)
    left.set(qn('w:space'), '4')
    left.set(qn('w:color'), hex_color)
    pBdr.append(left)
    pPr.append(pBdr)


def add_shading(para, hex_color: str):
    """Menambahkan latar warna pada paragraf."""
    pPr = para._p.get_or_add_pPr()
    for old in pPr.findall(qn('w:shd')):
        pPr.remove(old)
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hex_color)
    pPr.append(shd)


def setup_document(doc: Document):
    """Mengatur margin dan style dasar dokumen."""
    for section in doc.sections:
        section.top_margin    = Cm(2.5)
        section.bottom_margin = Cm(2.5)
        section.left_margin   = Cm(2.8)
        section.right_margin  = Cm(2.5)

    style = doc.styles['Normal']
    font  = style.font
    font.name = FONT_BODY
    font.size = Pt(11)
    font.color.rgb = rgb_from_hex(HEX_TEXT)
    style.paragraph_format.space_after  = Pt(6)
    style.paragraph_format.line_spacing = Pt(16)


def style_heading(para, level: int):
    """Menerapkan styling heading berdasarkan level."""
    sizes  = {1: 20, 2: 16, 3: 13, 4: 12, 5: 11}
    colors = {1: HEX_PRIMARY, 2: HEX_ACCENT, 3: HEX_GREEN,
              4: HEX_TEXT, 5: HEX_TEXT}
    spaces = {1: (18, 8), 2: (14, 6), 3: (10, 4), 4: (8, 4), 5: (6, 2)}
    bolds  = {1: True, 2: True, 3: True, 4: True, 5: False}

    sb, sa = spaces.get(level, (8, 4))
    para.paragraph_format.space_before = Pt(sb)
    para.paragraph_format.space_after  = Pt(sa)

    for run in para.runs:
        run.font.name      = FONT_BODY
        run.font.size      = Pt(sizes.get(level, 11))
        run.font.bold      = bolds.get(level, False)
        run.font.color.rgb = rgb_from_hex(colors.get(level, HEX_TEXT))

    if level <= 2:
        sz = "8" if level == 1 else "4"
        add_bottom_border(para, HEX_BORDER, sz)


def strip_md(text: str) -> str:
    """Menghapus markup markdown dari teks."""
    text = re.sub(r'\*\*\*(.+?)\*\*\*', r'\1', text)
    text = re.sub(r'\*\*(.+?)\*\*', r'\1', text)
    text = re.sub(r'\*(.+?)\*', r'\1', text)
    text = re.sub(r'`(.+?)`', r'\1', text)
    text = re.sub(r'__(.+?)__', r'\1', text)
    text = re.sub(r'_(.+?)_', r'\1', text)
    return text


def add_inline_text(para, text: str, size=Pt(11), color_hex=HEX_TEXT):
    """Menambahkan teks dengan formatting inline (bold, italic, code)."""
    pattern = re.compile(
        r'(\*\*\*(.+?)\*\*\*'
        r'|\*\*(.+?)\*\*'
        r'|\*(.+?)\*'
        r'|`(.+?)`'
        r'|~~(.+?)~~'
        r'|__(.+?)__'
        r'|_(.+?)_)',
        re.DOTALL
    )
    pos = 0
    for m in pattern.finditer(text):
        # Teks biasa sebelum match
        if m.start() > pos:
            seg = text[pos:m.start()]
            if seg:
                run = para.add_run(seg)
                run.font.name      = FONT_BODY
                run.font.size      = size
                run.font.color.rgb = rgb_from_hex(color_hex)

        run = para.add_run()
        if m.group(2):    # bold+italic
            run.text = m.group(2)
            run.bold = True; run.italic = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        elif m.group(3):  # bold **
            run.text = m.group(3)
            run.bold = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        elif m.group(4):  # italic *
            run.text = m.group(4)
            run.italic = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        elif m.group(5):  # code `
            run.text = m.group(5)
            run.font.name      = FONT_CODE
            run.font.size      = Pt(10)
            run.font.color.rgb = rgb_from_hex(HEX_CODE_FG)
        elif m.group(6):  # strikethrough ~~
            run.text = m.group(6)
            run.font.strike = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        elif m.group(7):  # bold __
            run.text = m.group(7)
            run.bold = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        elif m.group(8):  # italic _
            run.text = m.group(8)
            run.italic = True
            run.font.name = FONT_BODY; run.font.size = size
            run.font.color.rgb = rgb_from_hex(color_hex)
        pos = m.end()

    # Sisa teks
    if pos < len(text):
        seg = text[pos:]
        if seg:
            run = para.add_run(seg)
            run.font.name      = FONT_BODY
            run.font.size      = size
            run.font.color.rgb = rgb_from_hex(color_hex)


def render_table(doc: Document, table_lines: list):
    """Membuat tabel dari baris-baris markdown tabel."""
    rows = []
    for line in table_lines:
        line = line.strip()
        if re.match(r'^\|[-:\s|]+\|$', line):
            continue  # skip separator
        cells = [c.strip() for c in line.strip('|').split('|')]
        rows.append(cells)

    if not rows:
        return

    max_cols = max(len(r) for r in rows)
    rows = [r + [''] * (max_cols - len(r)) for r in rows]

    tbl = doc.add_table(rows=len(rows), cols=max_cols)
    tbl.style = 'Table Grid'

    for r_idx, row_data in enumerate(rows):
        is_header = (r_idx == 0)
        row = tbl.rows[r_idx]
        row.height = Pt(18)

        for c_idx, cell_text in enumerate(row_data):
            cell = row.cells[c_idx]
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER

            if is_header:
                set_cell_bg(cell, HEX_TABLE_HDR)
            elif r_idx % 2 == 1:
                set_cell_bg(cell, HEX_TABLE_ALT)
            else:
                set_cell_bg(cell, HEX_WHITE)

            # Set padding sel
            tc = cell._tc
            tcPr = tc.get_or_add_tcPr()
            for old in tcPr.findall(qn('w:tcMar')):
                tcPr.remove(old)
            tcMar = OxmlElement('w:tcMar')
            for side in ['top', 'left', 'bottom', 'right']:
                m_el = OxmlElement(f'w:{side}')
                m_el.set(qn('w:w'), '80')
                m_el.set(qn('w:type'), 'dxa')
                tcMar.append(m_el)
            tcPr.append(tcMar)

            para = cell.paragraphs[0]
            para.clear()
            txt_color = HEX_WHITE if is_header else HEX_TEXT
            add_inline_text(para, cell_text, Pt(10), txt_color)
            for run in para.runs:
                if is_header:
                    run.bold = True
                if not run.font.name == FONT_CODE:
                    run.font.size = Pt(10)

    doc.add_paragraph()


def convert_md_to_docx(md_path: Path, docx_path: Path):
    """Fungsi utama konversi satu file MD ke DOCX."""
    print(f"  -> Mengkonversi: {md_path.name} ...")
    doc = Document()
    setup_document(doc)

    text  = md_path.read_text(encoding='utf-8')
    lines = text.split('\n')

    i = 0
    while i < len(lines):
        line    = lines[i]
        stripped = line.rstrip()

        # ── Heading ──────────────────────────────────────────────────────────
        heading_match = re.match(r'^(#{1,6})\s+(.*)', stripped)
        if heading_match:
            level = min(len(heading_match.group(1)), 5)
            heading_text = strip_md(heading_match.group(2).strip())
            para = doc.add_heading(heading_text, level=level)
            style_heading(para, level)
            i += 1
            continue

        # ── Garis Horizontal ─────────────────────────────────────────────────
        if re.match(r'^(-{3,}|\*{3,}|_{3,})$', stripped):
            para = doc.add_paragraph()
            para.paragraph_format.space_before = Pt(8)
            para.paragraph_format.space_after  = Pt(8)
            add_bottom_border(para, HEX_BORDER, "6")
            i += 1
            continue

        # ── Blok Kode ─────────────────────────────────────────────────────────
        if stripped.startswith('```'):
            code_lines = []
            i += 1
            while i < len(lines) and not lines[i].rstrip().startswith('```'):
                code_lines.append(lines[i])
                i += 1
            i += 1  # skip closing ```

            if code_lines:
                para = doc.add_paragraph()
                para.paragraph_format.space_before = Pt(4)
                para.paragraph_format.space_after  = Pt(4)
                para.paragraph_format.left_indent  = Cm(0.5)
                add_shading(para, HEX_CODE_BG)
                run = para.add_run('\n'.join(code_lines))
                run.font.name      = FONT_CODE
                run.font.size      = Pt(9)
                run.font.color.rgb = rgb_from_hex("1E406E")
            continue

        # ── Tabel Markdown ────────────────────────────────────────────────────
        if stripped.startswith('|') and '|' in stripped[1:]:
            table_lines = []
            while i < len(lines) and lines[i].strip().startswith('|'):
                table_lines.append(lines[i])
                i += 1
            render_table(doc, table_lines)
            continue

        # ── Blockquote / Alert ────────────────────────────────────────────────
        if stripped.startswith('> ') or stripped == '>':
            bq_text = stripped.lstrip('> ').strip()
            alert_match = re.match(r'\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]', bq_text)
            if alert_match:
                label = alert_match.group(1)
                alert_colors = {
                    'NOTE': "176CBF", 'TIP': "18815E",
                    'IMPORTANT': "6E40C9", 'WARNING': "B45A09", 'CAUTION': "B91C1C",
                }
                i += 1
                alert_content = []
                while i < len(lines) and (lines[i].strip().startswith('>') or
                                           (i < len(lines) and lines[i].strip() == '')):
                    inner = lines[i].strip().lstrip('> ').strip()
                    if inner:
                        alert_content.append(inner)
                    elif alert_content:  # baris kosong setelah konten
                        break
                    i += 1
                full = ' '.join(alert_content)
                para = doc.add_paragraph()
                para.paragraph_format.left_indent  = Cm(0.8)
                para.paragraph_format.space_before = Pt(4)
                para.paragraph_format.space_after  = Pt(4)
                clr = alert_colors.get(label, HEX_TEXT)
                label_run = para.add_run(f"[{label}] ")
                label_run.bold = True
                label_run.font.name  = FONT_BODY
                label_run.font.size  = Pt(11)
                label_run.font.color.rgb = rgb_from_hex(clr)
                if full:
                    add_inline_text(para, full)
                continue
            else:
                para = doc.add_paragraph()
                para.paragraph_format.left_indent = Cm(0.8)
                add_left_border(para, HEX_BORDER)
                add_inline_text(para, bq_text)
                i += 1
                continue

        # ── List Bullet ───────────────────────────────────────────────────────
        list_match = re.match(r'^(\s*)[-*+]\s+(.*)', line)
        if list_match:
            indent_chars = len(re.match(r'^(\s*)', line).group(1))
            indent_level = indent_chars // 2
            item_text = list_match.group(2).strip()
            para = doc.add_paragraph(style='List Bullet')
            para.paragraph_format.left_indent  = Cm(0.5 + indent_level * 0.5)
            para.paragraph_format.space_before = Pt(2)
            para.paragraph_format.space_after  = Pt(2)
            para.clear()
            add_inline_text(para, item_text)
            i += 1
            continue

        # ── Numbered List ─────────────────────────────────────────────────────
        num_match = re.match(r'^(\s*)\d+\.\s+(.*)', stripped)
        if num_match:
            item_text = num_match.group(2).strip()
            para = doc.add_paragraph(style='List Number')
            para.paragraph_format.space_before = Pt(2)
            para.paragraph_format.space_after  = Pt(2)
            para.clear()
            add_inline_text(para, item_text)
            i += 1
            continue

        # ── Baris Kosong ──────────────────────────────────────────────────────
        if not stripped:
            i += 1
            continue

        # ── Paragraf Biasa ────────────────────────────────────────────────────
        para = doc.add_paragraph()
        para.paragraph_format.space_before = Pt(3)
        para.paragraph_format.space_after  = Pt(6)
        add_inline_text(para, stripped)
        i += 1

    doc.save(str(docx_path))
    print(f"     [OK] Tersimpan: {docx_path.name}")


def main():
    folder   = Path(__file__).parent
    md_files = sorted(f for f in folder.glob("*.md"))

    if not md_files:
        print("Tidak ada file .md ditemukan.")
        return

    print(f"\nGlukoLens MD -> DOCX Converter")
    print(f"{'-' * 50}")
    print(f"Folder  : {folder}")
    print(f"File MD : {len(md_files)} file\n")

    errors = []
    for md_file in md_files:
        docx_file = folder / (md_file.stem + ".docx")
        try:
            convert_md_to_docx(md_file, docx_file)
        except Exception as e:
            print(f"     [ERROR] {md_file.name}: {e}")
            errors.append((md_file.name, str(e)))

    print(f"\n{'-' * 50}")
    succeeded = len(md_files) - len(errors)
    print(f"[DONE] {succeeded}/{len(md_files)} file DOCX berhasil dibuat.")
    if errors:
        print("Gagal:")
        for name, err in errors:
            print(f"  - {name}: {err}")
    print(f"Lokasi: {folder}\n")


if __name__ == "__main__":
    main()
