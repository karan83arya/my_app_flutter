from pathlib import Path
import re
root = Path('lib')
keywords = ['Navigator.of(context', 'ScaffoldMessenger.of(context', 'showSnackBar', 'context.', 'setState(', 'mounted)','Navigator.push','Navigator.pop','Navigator.pushReplacement']
count_files = 0
count_inserts = 0
for path in sorted(root.rglob('*.dart')):
    text = path.read_text(encoding='utf-8')
    lines = text.splitlines()
    new_lines = []
    i = 0
    modified = False
    while i < len(lines):
        line = lines[i]
        new_lines.append(line)
        # find await occurrences
        if 'await ' in line:
            # look ahead up to 6 lines for context usage
            look_end = min(len(lines), i+7)
            found = False
            for j in range(i+1, look_end):
                l = lines[j]
                if any(k in l for k in keywords):
                    found = True
                    break
            # also check current line tail for chained calls (await Navigator...)
            if any(k in line for k in keywords):
                found = True
            if found:
                # ensure we are inside a State class by heuristic: file contains 'class ' and 'extends State' earlier
                file_header = text[:min(len(text), 2000)]
                inside_state = 'extends State' in text or 'extends State<' in text
                # check next non-empty line isn't already if (!mounted) return;
                already = False
                # find next non-blank, non-comment line index
                k = i+1
                while k < len(lines) and lines[k].strip()=='' :
                    k+=1
                if k < len(lines):
                    if 'if (!mounted) return' in lines[k] or 'if (!mounted) return;' in lines[k]:
                        already = True
                if not already and inside_state:
                    # insert after current line with same indentation
                    indent = re.match(r"^(\s*)", line).group(1)
                    insert_line = indent + 'if (!mounted) return;'
                    new_lines.append(insert_line)
                    count_inserts += 1
                    modified = True
        i += 1
    if modified:
        path.write_text('\n'.join(new_lines) + '\n', encoding='utf-8')
        count_files += 1
        print('Patched', path)
print(f'Done. Files changed: {count_files}, inserts: {count_inserts}')
