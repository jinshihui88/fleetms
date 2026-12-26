# -*- coding: utf-8 -*-
"""把 docs/manual-cn/manual.html 转成可高保真转 DOCX 的 HTML（manual-word.html）。"""
import re, os

ROOT = 'D:/project/fleetms'
SRC = f'{ROOT}/docs/manual-cn/manual.html'
OUT = f'{ROOT}/docs/manual-cn/manual-word.html'
SHOTS = f'{ROOT}/docs/manual-cn/shots'

html = open(SRC, encoding='utf-8').read()

# 取正文（从第一章标题到 </body>）
start = html.index('<h2 class="chapter">1、引言</h2>')
body = html[start:html.index('</body>')].strip()

# ---- 1. 并排双图 -> 两列表格 ----
def fig_to_blocks(m):
    img, cap = m.group(1), m.group(2)
    return img, cap

def figure_to_paras(fig_html, img_width=600, cap_size='10.5pt'):
    m = re.search(r'<img src="shots/([^"]+)" alt="([^"]*)" />\s*<figcaption>(.*?)</figcaption>', fig_html, re.S)
    src, alt, cap = m.group(1), m.group(2), m.group(3).strip()
    img_p = (f'<p style="text-align:center;text-indent:0;margin-top:10px;margin-bottom:4px;">'
             f'<img src="{SHOTS}/{src}" alt="{alt}" width="{img_width}" /></p>')
    cap_p = (f'<p style="text-align:center;text-indent:0;font-family:\'Microsoft YaHei\';'
             f'font-size:{cap_size};color:#4b5873;margin-bottom:12px;">{cap}</p>')
    return img_p + '\n' + cap_p

def row_to_table(m):
    inner = m.group(1)
    figs = re.findall(r'<figure>.*?</figure>', inner, re.S)
    cells = []
    for f in figs:
        cells.append('<td style="width:50%;vertical-align:top;border:none;padding:4px;">'
                     + figure_to_paras(f, img_width=272, cap_size='9.5pt') + '</td>')
    return ('<table style="width:100%;border:none;margin-left:auto;margin-right:auto;">'
            '<tbody><tr>' + ''.join(cells) + '</tr></tbody></table>')

body = re.sub(r'<div class="fig-row">(.*?)</div>', row_to_table, body, flags=re.S)
body = re.sub(r'<figure>.*?</figure>', lambda m: figure_to_paras(m.group(0)), body, flags=re.S)

# ---- 2. 标题层级：章 h1，节 h2 ----
body = re.sub(r'<h2 class="chapter">(\d+)、(.*?)</h2>', r'<h1 id="ch-\1">\1、\2</h1>', body)
body = re.sub(r'<h3>(\d+\.\d+) (.*?)</h3>', r'<h2 id="sec-\1">\1 \2</h2>', body)

# ---- 3. 表格补 thead / tbody ----
def fix_table(m):
    attrs, head, rest = m.group(1), m.group(2), m.group(3)
    attrs = attrs.replace(' class="keep"', '')
    return f'<table{attrs}><thead><tr>{head}</tr></thead><tbody>{rest}</tbody></table>'
body = re.sub(r'<table([^>]*)>\s*<tr>(.*?)</tr>(.*?)</table>', fix_table, body, flags=re.S)

# ---- 4. 目录条目（章 + 节）----
toc_items = []
for m in re.finditer(r'<h([12]) id="([^"]+)">(.*?)</h\1>', body):
    lvl, hid, text = m.group(1), m.group(2), m.group(3)
    toc_items.append((lvl, hid, text))

toc_lines = []
i = 0
while i < len(toc_items):
    lvl, hid, text = toc_items[i]
    if lvl == '1':
        subs = []
        j = i + 1
        while j < len(toc_items) and toc_items[j][0] == '2':
            subs.append(toc_items[j]); j += 1
        li = f'    <li><a href="#{hid}">{text}</a>'
        if subs:
            li += '\n      <ol>\n' + '\n'.join(
                f'        <li><a href="#{s[1]}">{s[2]}</a></li>' for s in subs) + '\n      </ol>\n    '
        li += '</li>'
        toc_lines.append(li)
        i = j
    else:
        i += 1
toc_html = '\n'.join(toc_lines)

# ---- 5. 封面 ----
cover = '''<section role="cover">
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:12pt;letter-spacing:5px;color:#4a5878;margin-top:3.0cm;">车 辆 档 案 与 资 质 管 理 系 统</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:30pt;font-weight:700;color:#0f2a6b;margin-top:1.6cm;line-height:1.35;">车辆档案与资质管理系统 V1.0</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:22pt;font-weight:600;color:#2f55b0;letter-spacing:10px;margin-top:0.6cm;">用户操作手册</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:11pt;color:#5a6785;margin-top:3.0cm;">文档版本：V1.0　　　编制日期：2026 年 12 月</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:11pt;color:#5a6785;margin-top:10px;">软件名称：车辆档案与资质管理系统　　　软件版本：V1.0</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:11pt;color:#5a6785;margin-top:10px;">文档类别：文档鉴别材料（软件用户操作手册）</p>
  <p style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:11pt;color:#5a6785;margin-top:10px;">适用对象：系统管理员、车队管理员、调度人员、维修人员及普通用户</p>
  <p style="text-indent:0;border-left:3px solid #2f55b0;background-color:#f3f6ff;padding:10px 12px;font-size:11pt;line-height:1.75;margin-top:2.2cm;color:#333333;">&nbsp;&nbsp;<strong>文档说明：</strong>本手册依据车辆档案与资质管理系统的实际页面与功能编写，介绍系统运行环境、访问方式、通用操作规则以及各业务模块的具体使用步骤。手册中涉及的菜单名称、按钮名称、字段名称均与系统界面保持一致，并配有各功能页面的实际运行截图，用户可按章节顺序阅读，也可依据目录直接查阅所需功能。</p>
</section>'''

toc_section = f'''<section role="cover">
<nav class="doc-toc" aria-label="文档目录">
  <p class="toc-title" style="text-align:center;text-indent:0;font-family:'Microsoft YaHei';font-size:20pt;font-weight:700;color:#0f2a6b;letter-spacing:8px;margin-bottom:18px;">目　录</p>
  <ol class="toc-list">
{toc_html}
  </ol>
</nav>
</section>'''

style = '''<style>
:root {
  --ff-body: "SimSun", "宋体", serif;
  --ff-heading: "Microsoft YaHei", "微软雅黑", sans-serif;
  --fs-body: 12pt;
  --fs-h1: 18pt;
  --fs-h2: 14pt;
  --fs-table: 10.5pt;
  --fs-cap: 10.5pt;
  --lh-body: 1.7;
  --color-primary: #0f2a6b;
  --color-accent: #2f55b0;
  --color-text: #1a1a1a;
  --color-muted: #4b5873;
  --color-border: #9aa5b8;
  --color-th-bg: #e9eefb;
  --page-content-width: 16.2cm;
  --margin-page-top: 2.4cm;
  --margin-page-side: 2.0cm;
  --margin-page-bottom: 2.0cm;
}

@page {
  margin: 2.4cm 2.0cm 2.0cm 2.0cm;
  @top-left { content: "车辆档案与资质管理系统 V1.0 用户操作手册"; font-family: "Microsoft YaHei"; font-size: 9pt; color: #5a6785; }
  @top-right { content: "第 " counter(page) " 页"; font-family: "Microsoft YaHei"; font-size: 9pt; color: #5a6785; }
  @bottom-center { content: "— " counter(page) " —"; font-family: "Microsoft YaHei"; font-size: 9pt; color: #7a869e; }
}
@page cover {
  margin: 2.4cm 2.0cm 2.0cm 2.0cm;
  @top-left { content: none; }
  @top-right { content: none; }
  @bottom-center { content: none; }
}
section[role="cover"] { page: cover; }

body {
  font-family: var(--ff-body);
  font-size: var(--fs-body);
  color: var(--color-text);
  line-height: var(--lh-body);
  max-width: var(--page-content-width);
  margin-left: auto;
  margin-right: auto;
}
p { font-family: var(--ff-body); font-size: var(--fs-body); line-height: var(--lh-body); text-align: justify; text-indent: 2em; margin-top: 0; margin-bottom: 6pt; }
h1 { font-family: var(--ff-heading); font-size: var(--fs-h1); font-weight: 700; color: var(--color-primary); text-align: left; text-indent: 0; margin-top: 0; margin-bottom: 12pt; page-break-before: always; }
h2 { font-family: var(--ff-heading); font-size: var(--fs-h2); font-weight: 700; color: #14295e; text-align: left; text-indent: 0; margin-top: 14pt; margin-bottom: 6pt; page-break-after: avoid; }
strong { font-family: var(--ff-heading); font-weight: 700; }
ol, ul { margin-top: 0; margin-bottom: 8pt; }
li { font-family: var(--ff-body); font-size: var(--fs-body); line-height: var(--lh-body); text-align: justify; }
table { width: 100%; border-collapse: collapse; margin-top: 6pt; margin-bottom: 10pt; }
th, td { border: 1px solid var(--color-border); padding: 4pt 6pt; font-family: var(--ff-body); font-size: var(--fs-table); text-align: left; vertical-align: top; }
th { background-color: var(--color-th-bg); font-family: var(--ff-heading); font-weight: 700; color: #14295e; }
.toc-list, .toc-list ol, .toc-list ul { list-style: none; }
.toc-list li { font-family: var(--ff-heading); font-size: 11pt; line-height: 1.9; text-align: left; }
.toc-list > li { font-weight: 700; margin-top: 4pt; }
.toc-list ol li { font-weight: 400; font-size: 10.5pt; line-height: 1.75; padding-left: 1.2em; }
.toc-list a { color: var(--color-text); text-decoration: none; }
</style>'''

out = f'''<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8" />
<meta name="docx-page-size" content="A4" />
<title>车辆档案与资质管理系统 V1.0 用户操作手册</title>
{style}
</head>
<body>
{cover}
{toc_section}
<section role="body" data-page-restart="1">
{body}
</section>
</body>
</html>
'''
open(OUT, 'w', encoding='utf-8').write(out)
print('written', OUT, len(out), 'toc entries', len(toc_items))
