from pathlib import Path
import re
root = Path('lib')
package = 'my_app'
# Build map basename -> list of paths under lib/src
src_files = list((root/'src').rglob('*.dart'))
map_name = {}
for p in src_files:
    map_name.setdefault(p.name, []).append(p)

print('Found', len(src_files), 'src dart files')

changed = 0
for path in sorted(root.rglob('*.dart')):
    text = path.read_text(encoding='utf-8')
    lines = text.splitlines()
    new_lines = []
    modified = False
    for line in lines:
        m = re.match(r"(\s*import\s+)(['\"])([^'\"]+)(['\"];)", line)
        if m:
            imp = m.group(3)
            if imp.startswith('package:') or imp.startswith('dart:'):
                new_lines.append(line)
                continue
            # skip already path-like imports
            if '/' in imp or imp.startswith('..') or imp.startswith('.'): 
                new_lines.append(line)
                continue
            # bare filename
            name = imp
            if name in map_name:
                candidates = map_name[name]
                if len(candidates) == 1:
                    target = candidates[0]
                    rel = target.relative_to(root).as_posix()
                    new_import = f"package:{package}/{rel}"
                    new_line = f"{m.group(1)}{m.group(2)}{new_import}{m.group(4)}"
                    if new_line != line:
                        new_lines.append(new_line)
                        modified = True
                        changed += 1
                        continue
                else:
                    # multiple candidates: prefer one under same feature folder if possible
                    chosen = None
                    for c in candidates:
                        if c.parent == path.parent:
                            chosen = c
                            break
                    if not chosen:
                        chosen = candidates[0]
                    target = chosen
                    rel = target.relative_to(root).as_posix()
                    new_import = f"package:{package}/{rel}"
                    new_line = f"{m.group(1)}{m.group(2)}{new_import}{m.group(4)}"
                    new_lines.append(new_line)
                    modified = True
                    changed += 1
                    continue
        new_lines.append(line)
    if modified:
        path.write_text('\n'.join(new_lines) + '\n', encoding='utf-8')
        print('Updated', path)

print('Done. Changed', changed, 'imports.')
