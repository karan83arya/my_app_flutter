from pathlib import Path
import re
root = Path('lib')
removed_total=0
files_changed=0
for path in sorted(root.rglob('*.dart')):
    lines = path.read_text(encoding='utf-8').splitlines()
    indices = [i for i,l in enumerate(lines) if 'if (!mounted) return;' in l]
    if not indices:
        continue
    to_remove=set()
    for i in indices:
        # look backward up to 300 lines for a class declaration
        found_class=False
        for j in range(max(0,i-300), i+1)[::-1]:
            line=lines[j].strip()
            if line.startswith('class '):
                # check if extends State in same line
                if 'extends State' in line or 'extends State<' in line:
                    found_class=True
                break
        if not found_class:
            to_remove.add(i)
    if to_remove:
        new_lines=[ln for idx,ln in enumerate(lines) if idx not in to_remove]
        path.write_text('\n'.join(new_lines)+"\n", encoding='utf-8')
        files_changed+=1
        removed_total+=len(to_remove)
        print('Cleaned', path, 'removed', len(to_remove))
print('Done. Files changed:', files_changed, 'total removed:', removed_total)
