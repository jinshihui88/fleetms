# -*- coding: utf-8 -*-
"""生成软著程序鉴别材料：前 30 页 + 后 30 页，共 60 页（版式沿用 2026-12-26 版）。"""
import os
import re

from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas

ROOT = 'D:/project/fleetms'
OUT = f'{ROOT}/.workbuddy/tmp/source_material_new.pdf'

W_PAGE, H_PAGE = A4  # 595.2756 x 841.8898
LEFT, RIGHT = 40.0, 555.2756
W_CODE = RIGHT - LEFT
SPACE_RESERVE = 4.25
LINES_PER_PAGE = 52
OUTPUT_PAGES = 60

pdfmetrics.registerFont(TTFont('SimSun', 'C:/Windows/Fonts/simsun.ttc', subfontIndex=0))
pdfmetrics.registerFont(TTFont('NSimSun', 'C:/Windows/Fonts/simsun.ttc', subfontIndex=1))


def width(text):
    return pdfmetrics.stringWidth(text, 'NSimSun', 8.5)


def wrap_line(line):
    if width(line) <= W_CODE:
        return [line]
    indent = line[:len(line) - len(line.lstrip())]
    rest = line.strip()
    pieces = re.findall(r'[^ ,;]+[ ,;]*| +', rest)
    out, cur = [], indent
    for pc in pieces:
        cand = cur + pc
        if cand.strip() and width(cand.rstrip()) <= W_CODE - SPACE_RESERVE:
            cur = cand
        else:
            if cur.strip():
                out.append(cur.rstrip())
            cur = '' if pc.isspace() else pc.lstrip()
            while width(cur.rstrip()) > W_CODE - SPACE_RESERVE:
                lo, hi = 1, len(cur)
                while lo < hi:
                    mid = (lo + hi + 1) // 2
                    if width(cur[:mid]) <= W_CODE - SPACE_RESERVE:
                        lo = mid
                    else:
                        hi = mid - 1
                k = lo
                p = max(cur.rfind(',', 0, k), cur.rfind(';', 0, k))
                if p > k * 0.5:
                    k = p + 1
                out.append(cur[:k].rstrip())
                cur = cur[k:].lstrip()
    if cur.strip():
        out.append(cur.rstrip())
    return out


def collect_files():
    def sorted_walk(base, exts):
        found = []
        for dp, _, fns in os.walk(base):
            for fn in fns:
                if fn.endswith(exts):
                    full = os.path.join(dp, fn).replace('\\', '/')
                    found.append((full[len(ROOT) + 1:], full))
        found.sort(key=lambda x: x[0].lower())
        return [f for _, f in found]

    java = sorted_walk(f'{ROOT}/backend/src/main/java', ('.java',))
    xml = sorted_walk(f'{ROOT}/backend/src/main/resources/mapper', ('.xml',))
    yml = [f'{ROOT}/backend/src/main/resources/application.yml']
    fe = sorted_walk(f'{ROOT}/frontend/src', ('.vue', '.ts', '.css'))
    return java + xml + yml + fe


def main():
    files = collect_files()
    stream, owners = [], []
    for path in files:
        rel = os.path.relpath(path, ROOT)
        text = open(path, encoding='utf-8').read().replace('\t', '    ')
        for line in text.splitlines():
            line = line.rstrip()
            if not line.strip():
                continue
            wrapped = wrap_line(line)
            stream.extend(wrapped)
            owners.extend([rel] * len(wrapped))

    total = len(stream)
    per_side = OUTPUT_PAGES // 2 * LINES_PER_PAGE  # 1560
    assert total >= per_side * 2, f'源码不足 60 页：{total} 行'
    head = stream[:per_side]
    tail = stream[-per_side:]
    head_own = owners[:per_side]
    tail_own = owners[-per_side:]

    c = canvas.Canvas(OUT, pagesize=A4)
    c.setTitle('车辆档案与资质管理系统 V1.0 程序鉴别材料')
    c.setAuthor('车辆档案与资质管理系统')
    c.setSubject('软件著作权程序鉴别材料（前30页+后30页）')
    c.setCreator('anonymous')
    pages = [head[i:i + LINES_PER_PAGE] for i in range(0, per_side, LINES_PER_PAGE)] + \
            [tail[i:i + LINES_PER_PAGE] for i in range(0, per_side, LINES_PER_PAGE)]
    for idx, lines in enumerate(pages, 1):
        c.setFont('SimSun', 9)
        c.drawString(LEFT, H_PAGE - 34, '车辆档案与资质管理系统 V1.0')
        c.drawRightString(RIGHT, H_PAGE - 34, f'第 {idx} 页  共 {OUTPUT_PAGES} 页')
        c.setLineWidth(0.5)
        c.line(LEFT, H_PAGE - 42, RIGHT, H_PAGE - 42)
        c.setFont('NSimSun', 8.5)
        for j, line in enumerate(lines):
            c.drawString(LEFT, H_PAGE - 62 - j * 13.2, line)
        c.showPage()
    c.save()

    print('files:', len(files), '| wrapped lines:', total, '| full pages:', -(-total // LINES_PER_PAGE))
    print('head files:', ', '.join(dict.fromkeys(o.split('/')[-1] for o in head_own)))
    print('tail files:', ', '.join(dict.fromkeys(o.split('/')[-1] for o in tail_own)))
    print('saved', OUT)


if __name__ == '__main__':
    main()
