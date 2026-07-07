from pathlib import Path
root = Path('lib')
removed = 0
files_changed = 0
for path in sorted(root.rglob('*.dart')):
    text = path.read_text(encoding='utf-8')
    if 'if (!mounted) return;' in text:
        # if file contains a State subclass
        if 'extends State' in text or 'extends State<' in text:
            # keep as is
            continue
        # remove all occurrences
        new_text = text.replace('\nif (!mounted) return;','')
        new_text = new_text.replace('\nif (!mounted) return;\n','\n')
        new_text = new_text.replace('if (!mounted) return;\n','')
        if new_text != text:
            path.write_text(new_text, encoding='utf-8')
            files_changed += 1
            removed += text.count('if (!mounted) return;')
            print('Cleaned', path)
print(f'Done. Files cleaned: {files_changed}, removed checks: {removed}')
