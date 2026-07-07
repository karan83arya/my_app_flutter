from pathlib import Path
root = Path('lib')
removed=0
files_changed=0
for path in sorted(root.rglob('*.dart')):
    text = path.read_text(encoding='utf-8')
    if 'if (!mounted) return;' in text:
        new_text = '\n'.join([ln for ln in text.splitlines() if 'if (!mounted) return;' not in ln]) + '\n'
        path.write_text(new_text, encoding='utf-8')
        files_changed+=1
        removed += text.count('if (!mounted) return;')
        print('Removed from', path)
print('Done. Files changed:', files_changed, 'removed:', removed)
