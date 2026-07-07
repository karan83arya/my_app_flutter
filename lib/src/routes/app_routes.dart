class AppRoutes {
  // Auth Routes
  static const String login = '/login';
  static const String loginForgetPassword = '/login/forget-password';

  // Dashboard Routes
  static const String dashboard = '/dashboard';
  static const String dashboardDefault = '/dashboard/default';
  static const String dashboardStudent = '/dashboard/student';
  static const String dashboardTeacher = '/dashboard/teacher';
  static const String dashboardSupadmin = '/dashboard/supadmin';

  // Admission Routes
  static const String admissionDashboard = '/admission/dashboard';
  static const String admissionEnquiries = '/admission/enquiries';
  static const String admissionRaiseEnquiry = '/admission/raise-enquiry';
  static const String admissionConversionReport = '/admission/conversion-report';
  static const String admissionEnqDetail = '/admission/enq-detail';

  // Library Routes
  static const String libraryAdminDashboard = '/library/admin-dashboard';
  static const String libraryBookManagement = '/library/book-management';
  static const String libraryBookRequest = '/library/book-request';
  static const String libraryManageBookRequest = '/library/manage-book-request';
  static const String libraryBookPenalty = '/library/book-penalty';
  static const String libraryReturnBook = '/library/return-book';
  static const String libraryAddBook = '/library/add-book';
  static const String libraryBookDetails = '/library/book-details';
  static const String libraryStudentDashboard = '/library/student-dashboard';

  // Fees Routes
  static const String feeAssignment = '/fees/assignment';
  static const String feeCollect = '/fees/collect';
  static const String feeDiscount = '/fees/discount';
  static const String feeHistoryPage = '/fees/history';
  static const String feeManagementPage = '/fees/management';
  static const String feeStructure = '/fees/structure';
  static const String feeStructureForm = '/fees/structure-form';

  // Students Routes
  static const String studentList = '/students/list';
  static const String studentBirthday = '/students/birthday';
  static const String studentAdmitCard = '/students/admit-card';

  // Classes Routes
  static const String classList = '/classes/list';
  static const String classTeachers = '/classes/teachers';
  static const String classTeacherAdd = '/classes/teacher-add';
  static const String classTimetable = '/classes/timetable';

  // Teachers Routes
  static const String teachersList = '/teachers/list';

  // Tickets Routes
  static const String tickets = '/tickets';
  static const String ticketForm = '/tickets/form';
  static const String userTickets = '/tickets/user-tickets';

  // Users Routes
  static const String userManagement = '/users/management';
  static const String addUser = '/users/add';
  static const String editUser = '/users/edit';

  // School Routes
  static const String schoolList = '/school/list';

  // Profile Routes
  static const String profilePage = '/profile';

  // Web Routes (if applicable)
  static const String webHome = '/web/home';
}
