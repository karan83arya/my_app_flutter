from pathlib import Path
import re
root = Path('lib')
changed_files=0
moved=0
for path in sorted(root.rglob('*.dart')):
    lines = path.read_text(encoding='utf-8').splitlines()
    modified=False
    i=0
    while i < len(lines):
        if 'if (!mounted) return;' in lines[i]:
            # look back up to 10 lines for an 'await' that starts a call without ending semicolon
            start=None
            for j in range(max(0,i-10), i)[::-1]:
                if 'await ' in lines[j]:
                    start=j
                    break
            if start is None:
                i+=1
                continue
            # find end of statement from start forward
            end=None
            for k in range(start, min(len(lines), start+200)):
                if ';' in lines[k]:
                    # ensure it's the end of the awaited call (contains ')' before ';' or line endswith ';')
                    end=k
                    break
            if end is not None and start < i <= end:
                # remove the mounted line and insert after end
                mounted_line = lines.pop(i)
                lines.insert(end, mounted_line)
                modified=True
                moved+=1
                # continue from next position after end+1 to avoid loops
                i = end+1
                continue
        i+=1
    if modified:
        path.write_text('\n'.join(lines)+'\n', encoding='utf-8')
        changed_files+=1
        print('Relocated in', path)
print('Done. Files changed:', changed_files, 'moved:', moved)
