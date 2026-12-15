"""Junta main.lua (loader) + src/*.lua num arquivo unico: dist/fusion.lua
Util para ofuscar e publicar sem expor os modulos em varios arquivos.
Uso: python3 tools/bundle.py"""
import os, re
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
order = re.search(r'local ORDER = \{([^}]*)\}', open(os.path.join(root, 'main.lua'), encoding='utf-8').read()).group(1)
order = re.findall(r'"(\w+)"', order)
out = ['-- Fusion Hub (bundle)', 'local F = {}', 'local M = {}']
for n in order:
    src = open(os.path.join(root, 'src', n + '.lua'), encoding='utf-8').read()
    out.append(f'M["{n}"] = (function()\n{src}\nend)()')
out.append('for _, n in ipairs({' + ', '.join(f'"{n}"' for n in order) + '}) do M[n](F) end')
os.makedirs(os.path.join(root, 'dist'), exist_ok=True)
open(os.path.join(root, 'dist', 'fusion.lua'), 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('dist/fusion.lua', sum(len(l) for l in out), 'bytes aprox')
