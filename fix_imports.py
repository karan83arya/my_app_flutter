from pathlib import Path
import re
package = 'my_app'
root = Path('lib')
old_to_new = {
    'api_service.dart': f'package:{package}/src/core/api/api_service.dart',
    'secure_storage.dart': f'package:{package}/src/core/storage/secure_storage.dart',
    'login_screen.dart': f'package:{package}/src/features/auth/login_screen.dart',
    'login_forget_password.dart': f'package:{package}/src/features/auth/login_forget_password.dart',
    'dashboard_page.dart': f'package:{package}/src/features/dashboard/dashboard_page.dart',
    'profile_page.dart': f'package:{package}/src/features/profile/profile_page.dart',
    'user_management.dart': f'package:{package}/src/features/users/user_management.dart',
    'lib_return_book.dart': f'package:{package}/src/features/library/lib_return_book.dart',
    'lib_add_book.dart': f'package:{package}/src/features/library/lib_add_book.dart',
}
changed = []
for path in sorted(root.glob('**/*.dart')):
    lines = path.read_text(encoding='utf-8').splitlines()
    new_lines = []
    modified = False
    for line in lines:
        stripped = line.strip()
        m = re.match(r'^(import\s+)(["\'])(.+)(["\'];)$', stripped)
        if m:
            imp = m.group(3)
            new_import = None
            if imp.startswith('package:'):
                new_lines.append(line)
                continue
            if imp.endswith('.dart'):
                filename = Path(imp).name
                if filename in old_to_new:
                    new_import = old_to_new[filename]
                elif '/widgets/' in imp or imp.startswith('widgets/'):
                    new_import = f'package:{package}/src/widgets/{Path(imp).name}'
                elif imp in ('../dashboard_page.dart','./dashboard_page.dart','../profile_page.dart','./profile_page.dart'):
                    new_import = old_to_new[Path(imp).name]
            if new_import:
                prefix = line[:line.index('import')]
                quote = m.group(2)
                new_line = f"{prefix}import {quote}{new_import}{quote};"
                if new_line != line:
                    modified = True
                    changed.append((path, line, new_line))
                    new_lines.append(new_line)
                    continue
        new_lines.append(line)
    if modified:
        path.write_text('\n'.join(new_lines) + '\n', encoding='utf-8')
        print(f'Updated {path}')

print('Done. Updated', len(changed), 'import(s).')
