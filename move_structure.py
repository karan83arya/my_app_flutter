from pathlib import Path
import shutil
root = Path('lib')
new_root = root / 'src'
# ensure directories exist
folders = [
    'core/api','core/storage','core/models','core/utils',
    'features/auth','features/dashboard','features/users','features/admission','features/library','features/fees','features/students','features/classes','features/teachers','features/tickets','features/school','features/profile','features/web',
    'widgets','routes','theme'
]
for folder in folders:
    (new_root / folder).mkdir(parents=True, exist_ok=True)

moves = {
    'api_service.dart':'src/core/api/api_service.dart',
    'secure_storage.dart':'src/core/storage/secure_storage.dart',
    'login_screen.dart':'src/features/auth/login_screen.dart',
    'login_forget_password.dart':'src/features/auth/login_forget_password.dart',
    'dashboard_page.dart':'src/features/dashboard/dashboard_page.dart',
    'dashboard_default.dart':'src/features/dashboard/dashboard_default.dart',
    'dashboard_student.dart':'src/features/dashboard/dashboard_student.dart',
    'dashboard_teacher.dart':'src/features/dashboard/dashboard_teacher.dart',
    'dashboard_supadmin.dart':'src/features/dashboard/dashboard_supadmin.dart',
    'add_user.dart':'src/features/users/add_user.dart',
    'edit_user.dart':'src/features/users/edit_user.dart',
    'user_management.dart':'src/features/users/user_management.dart',
    'admission_enquiries.dart':'src/features/admission/admission_enquiries.dart',
    'admission_raise_enquiry.dart':'src/features/admission/admission_raise_enquiry.dart',
    'admission_conversionreport.dart':'src/features/admission/admission_conversionreport.dart',
    'adm_dashboard.dart':'src/features/admission/adm_dashboard.dart',
    'adm_enq_detail.dart':'src/features/admission/adm_enq_detail.dart',
    'adm_convert.dart':'src/features/admission/adm_convert.dart',
    'lib_admin_dashboard.dart':'src/features/library/lib_admin_dashboard.dart',
    'lib_bookmanagement.dart':'src/features/library/lib_bookmanagement.dart',
    'lib_book_request.dart':'src/features/library/lib_book_request.dart',
    'lib_manage_book_request.dart':'src/features/library/lib_manage_book_request.dart',
    'lib_book_penalty.dart':'src/features/library/lib_book_penalty.dart',
    'lib_return_book.dart':'src/features/library/lib_return_book.dart',
    'lib_add_book.dart':'src/features/library/lib_add_book.dart',
    'lib_book_details.dart':'src/features/library/lib_book_details.dart',
    'lib_request_newbook.dart':'src/features/library/lib_request_newbook.dart',
    'lib_student_dashboard.dart':'src/features/library/lib_student_dashboard.dart',
    'fee_assignment.dart':'src/features/fees/fee_assignment.dart',
    'fee_collect.dart':'src/features/fees/fee_collect.dart',
    'fee_discount.dart':'src/features/fees/fee_discount.dart',
    'fee_history_page.dart':'src/features/fees/fee_history_page.dart',
    'fee_management_page.dart':'src/features/fees/fee_management_page.dart',
    'fee_structure.dart':'src/features/fees/fee_structure.dart',
    'fee_structure_form.dart':'src/features/fees/fee_structure_form.dart',
    'student_list.dart':'src/features/students/student_list.dart',
    'student_birthday.dart':'src/features/students/student_birthday.dart',
    'student_admitcard.dart':'src/features/students/student_admitcard.dart',
    'class_list.dart':'src/features/classes/class_list.dart',
    'class_teachers.dart':'src/features/classes/class_teachers.dart',
    'class_teacher_add.dart':'src/features/classes/class_teacher_add.dart',
    'class_timetable.dart':'src/features/classes/class_timetable.dart',
    'teachers_list.dart':'src/features/teachers/teachers_list.dart',
    'tickets.dart':'src/features/tickets/tickets.dart',
    'ticket_form.dart':'src/features/tickets/ticket_form.dart',
    'user_tickets.dart':'src/features/tickets/user_tickets.dart',
    'school_list.dart':'src/features/school/school_list.dart',
    'profile_page.dart':'src/features/profile/profile_page.dart',
    'web_admitcard.dart':'src/features/web/web_admitcard.dart',
    'web_receipt_page.dart':'src/features/web/web_receipt_page.dart',
}

for src_name, dst_rel in moves.items():
    src_path = root / src_name
    dst_path = root / dst_rel
    if not src_path.exists():
        print('MISSING', src_path)
        continue
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(src_path), str(dst_path))
    print('MOVED', src_name, '->', dst_rel)

widget_root = root / 'widgets'
if widget_root.exists():
    for f in widget_root.glob('*.dart'):
        dst = new_root / 'widgets' / f.name
        shutil.move(str(f), str(dst))
        print('MOVED_WIDGET', f.name)

print('DONE')
