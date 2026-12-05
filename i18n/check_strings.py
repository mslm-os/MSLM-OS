#!/usr/bin/env python3
"""Check the Arabic string files: valid JSON, unique ids, no empty Arabic, placeholders like {name} identical in en and ar.
Usage: python3 check_strings.py strings/*.ar.json   (exit 1 on any problem)"""
import json, re, sys
ph = re.compile(r'\{[A-Za-z_]+\}'); ids = {}; bad = 0
for f in sys.argv[1:]:
    for i, v in json.load(open(f, encoding='utf8')).items():
        if i in ids: print('duplicate id', i, f); bad = 1
        ids[i] = f
        if not v['ar'].strip(): print('empty ar', i, f); bad = 1
        if sorted(ph.findall(v['en'])) != sorted(ph.findall(v['ar'])): print('placeholder mismatch', i, f, v['en'], '|', v['ar']); bad = 1
print(len(ids), 'strings checked,', 'PROBLEMS' if bad else 'ok'); sys.exit(bad)
