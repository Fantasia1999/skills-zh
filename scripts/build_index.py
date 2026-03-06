#!/usr/bin/env python3
import os
import glob
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
base = os.path.join(ROOT, 'translations')
out = os.path.join(ROOT, 'INDEX_ZH.md')

rows = []
for md in sorted(glob.glob(os.path.join(base, '*/SKILL.md'))):
    skill = os.path.basename(os.path.dirname(md))
    txt = open(md, 'r', encoding='utf-8', errors='ignore').read()

    body = txt
    if body.startswith('---'):
        parts = body.split('---', 2)
        if len(parts) >= 3:
            body = parts[2]

    summary = ''
    for line in body.splitlines():
        s = line.strip()
        if not s:
            continue
        if s.startswith('#') or s.startswith('```'):
            continue
        if s.startswith('- '):
            s = s[2:].strip()
        summary = re.sub(r'\s+', ' ', s)
        break

    if len(summary) > 72:
        summary = summary[:69] + '...'

    rows.append((skill, summary, md))

with open(out, 'w', encoding='utf-8') as f:
    f.write('# Anthropic Skills 中文索引\n\n')
    f.write('> 自动生成：每个技能的中文入口与一句话摘要。\n\n')
    for skill, summary, md in rows:
        rel = os.path.relpath(md, ROOT)
        f.write(f'- [`{skill}`]({rel})：{summary}\n')

print(out)
print('count', len(rows))
