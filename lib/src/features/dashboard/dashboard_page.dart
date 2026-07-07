import 'package:flutter/material.dart';
import 'package:my_app/src/features/users/user_management.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/tickets/tickets.dart';
import 'package:my_app/src/features/tickets/user_tickets.dart';
import 'package:my_app/src/features/admission/admission_enquiries.dart';
import 'package:my_app/src/features/dashboard/dashboard_student.dart';
import 'package:my_app/src/features/dashboard/dashboard_default.dart';
import 'package:my_app/src/features/dashboard/dashboard_supadmin.dart';
import 'package:my_app/src/features/dashboard/dashboard_teacher.dart';
import 'package:my_app/src/features/students/student_list.dart';
import 'package:my_app/src/features/classes/class_list.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/features/school/school_list.dart';
import 'package:my_app/src/features/teachers/teachers_list.dart';
import 'package:my_app/src/features/library/lib_bookmanagement.dart';
import 'package:my_app/src/features/library/lib_book_request.dart';
import 'package:my_app/src/features/library/lib_manage_book_request.dart';
import 'package:my_app/src/features/library/lib_book_penalty.dart';
import 'package:my_app/src/features/classes/class_teachers.dart';
import 'package:my_app/src/features/classes/class_timetable.dart';
import 'package:my_app/src/features/students/student_birthday.dart';
import 'package:my_app/src/features/fees/fee_collect.dart';
import 'package:my_app/src/features/fees/fee_structure.dart';
import 'package:my_app/src/features/fees/fee_management_page.dart';
import 'package:my_app/src/features/fees/fee_assignment.dart';
import 'package:my_app/src/features/students/student_admitcard.dart';
import 'package:my_app/src/features/library/lib_admin_dashboard.dart';
import 'package:my_app/src/features/library/lib_student_dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/src/features/admission/adm_dashboard.dart';
import 'package:my_app/src/features/admission/admission_conversionreport.dart';

String? fullName;

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? photoUrl;
  int? userId;
  int? userType;
  int? schoolId;
  bool imageLoaded = false;

  List menus = [];
  bool isLoadingMenus = true;

  @override
  void initState() {
    super.initState();
    // Reset imageLoaded for fresh data fetch
    imageLoaded = false;
    loadUser();
  }

void loadUser() async {

  WidgetsBinding.instance
      .addPostFrameCallback((_) async {

    final rawArgs =
        ModalRoute.of(context)
            ?.settings
            .arguments;

    Map<String, dynamic>? args;

    if (rawArgs is Map<String, dynamic>) {
      args = rawArgs;
    } else if (rawArgs is int) {
      args = {'userId': rawArgs};
    }

    // GET FROM ROUTE
if (args != null) {

  userId =
      args['userId'] is String
          ? int.tryParse(
              args['userId'],
            )
          : args['userId'];

  userType =
      args['userType'] is String
          ? int.tryParse(
              args['userType'],
            )
          : args['userType'];
}

    // FALLBACK TO STORAGE
    if (userId == null) {
      SharedPreferences prefs =
          await SharedPreferences
              .getInstance();

      userId = prefs.getInt('userId');
    }

    // FETCH USER
    if (userId != null &&
        !imageLoaded) {

      imageLoaded = true;

      fetchUser();

    } else {

      print("User ID is NULL");
    }
  });
}

void fetchUser() async {
  try {
    print("🔄 Fetching user with ID: $userId");
    
    // Set a 10-second timeout for the API call
    final user = await ApiService.getUserById(userId!).timeout(
      Duration(seconds: 10),
      onTimeout: () {
        throw Exception("API request timed out - backend may be unreachable");
      },
    );
    print("✅ User data received: $user");
    
    if (user == null) {
      throw Exception("User data is null from API");
    }
    
print(user['userType']);
print(user['userType'].runtimeType);

print(user['schoolId']);
print(user['schoolId'].runtimeType);

setState(() {

  photoUrl = user['profileImage'];

  schoolId =
      user['schoolId'] is String
          ? int.tryParse(
              user['schoolId'],
            )
          : user['schoolId'];

  fullName =
      "${user['firstName'] ?? ''} "
      "${user['lastName'] ?? ''}";

  userType =
      user['userType'] is String
          ? int.tryParse(
              user['userType'],
            )
          : user['userType'];

  userType ??= 1;
});

final groupId =
    int.tryParse(
      userType.toString(),
    ) ?? 1;

    print("🔄 Fetching menus for group: $groupId");
    final menuData =
    await ApiService.getMenus(groupId);
    print("✅ MENUS DATA: $menuData");

    setState(() {
      menus = menuData ?? [];
      isLoadingMenus = false;
      print("✅ Menus loaded. isLoadingMenus: false");
    });

  } catch (e) {
    print("❌ ERROR in fetchUser: $e");
    print("❌ Stack trace: $e");
    
    // Set default values to stop loading and show something
    setState(() {
      isLoadingMenus = false;
      userType = userType ?? 1; // Use existing userType or default to super admin
      menus = [];
      print("⚠️ Defaulting to userType: $userType");
      print("⚠️ Backend connection failed - using fallback");
    });
  }
}

  // Always bust the cache with a new timestamp
void _refreshPhoto() async {
  try {
    final user = await ApiService.getUserById(userId!);
    setState(() {
      photoUrl = user['profileImage'];  // ✅ full URL already
    });
  } catch (e) {
    print("Error: $e");
  }
}

void navigateToPage(String? route) {
  if (route == null || route.isEmpty) return;

  switch (route) {
    case "admission_enquiries":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdmissionEnquiries(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            schoolId: schoolId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "user_management":   // 👈 ADD THIS
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserManagementPage(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "tickets":   // 👈 ADD THIS
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketsPage(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "user_tickets":   // 👈 THIS IS YOUR NEW ONE
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserTicketsPage(
            userId: userId ?? 0,
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userIdValue: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;
  
    case "student_list":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StudentListPage(
            schoolId: schoolId ?? 0,
            menus: menus,
            isLoadingMenus:isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage:navigateToPage,
            refreshPhoto:_refreshPhoto,
          ),
        ),
      );
      break;

    case "class_list":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClassListPage(
            schoolId: schoolId ?? 0,
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "school_list":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SchoolListPage(
            menus: menus,
            isLoadingMenus:isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage:navigateToPage,
            refreshPhoto:_refreshPhoto,
          ),
        ),
      );
      break;

    case "teacher_list":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TeacherListPage(
            schoolId: schoolId ?? 0,
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "book_management":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookManagementPage(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            schoolId: schoolId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

    case "book_issue_list":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RequestBookPage(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            schoolId: schoolId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );
      break;

case "manage_book_requests":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ManageBookRequestsPage(
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        schoolId: schoolId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );
  break;

    case "book_penalty":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookPenaltyPage(
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            schoolId: schoolId,
            navigateToPage: navigateToPage,
            refreshPhoto:  _refreshPhoto,
          ),
        ),
      );
      break;

    case "class_teachers":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClassTeachersPage(
            schoolId: schoolId ?? 0,
            menus: menus,
            isLoadingMenus: isLoadingMenus,
            photoUrl: photoUrl,
            userId: userId,
            navigateToPage: navigateToPage,
            refreshPhoto: _refreshPhoto,
          ),
        ),
      );

      break;

case "class_timetable":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ClassSchedulesPage(
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

case "student_birthdays":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TodaysBirthdaysPage(
        schoolId: schoolId ?? 0,
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

case "collect_fee":

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => CollectFeePage(
        schoolId: schoolId ?? 0,
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

case "fee_structure":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FeeStructurePage(
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
        schoolId: schoolId ?? 0,
      ),
    ),
  );
  break;

case "fee_management":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FeeManagementPage(
        schoolId: schoolId ?? 0,
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );
  break;

case "assign_fee":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AssignFeePage(
        schoolId: schoolId ?? 0,
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

case "generate_admit_card":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => GenerateAdmitCardPage(
        schoolId: schoolId ?? 0,
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
    ),
  ),
  );
  break;

case "library_dashboard":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => LibraryDashboardPage(
  menus: menus,
  isLoadingMenus: isLoadingMenus,
  photoUrl: photoUrl,
  userId: userId,
  schoolId: schoolId,
  navigateToPage: navigateToPage,
  refreshPhoto: _refreshPhoto,
),
    ),
  );

  break;

case "student_library_dashboard":
  Navigator.push(
    context,
    MaterialPageRoute(
builder: (_) => StudentLibraryDashboardPage(
  menus: menus,
  isLoadingMenus: isLoadingMenus,
  photoUrl: photoUrl,
  userId: userId,
  schoolId: schoolId,
  navigateToPage: navigateToPage,
  refreshPhoto: _refreshPhoto,
),
    ),
  );

  break;

case "admission_dashboard":
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AdmissionDashboardPage(
        menus: menus,
        isLoadingMenus: isLoadingMenus,
        photoUrl: photoUrl,
        userId: userId,
        schoolId: schoolId,
        navigateToPage: navigateToPage,
        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

case "conversion_report":

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => ConversionReportPage(

        menus: menus,

        isLoadingMenus: isLoadingMenus,

        photoUrl: photoUrl,

        userId: userId,
        schoolId: schoolId,

        navigateToPage: navigateToPage,

        refreshPhoto: _refreshPhoto,
      ),
    ),
  );

  break;

    default:
      print("No page mapped for $route");
  }
}


Widget _buildDashboardBody() {
  if (isLoadingMenus) {
  return const Center(
    child: CircularProgressIndicator(),
  );
}

  switch (userType) {
    case 1: // 👑 SUPER ADMIN
      return SuperAdminDashboardContent(
          menus: menus,
          isLoadingMenus: isLoadingMenus,
          photoUrl: photoUrl,
          userId: userId,
          navigateToPage: navigateToPage,
          refreshPhoto: _refreshPhoto,
      );

    case 4:
      return const StudentDashboardContent();

    case 13:
      return const TeacherDashboardContent();

    default:
      return const DefaultDashboardContent();
  }
}

@override
Widget build(BuildContext context) {

  return AppLayout(
    menus: menus,
    isLoadingMenus: isLoadingMenus,
    photoUrl: photoUrl,
    userId: userId,
    navigateToPage: navigateToPage,
    refreshPhoto: _refreshPhoto,
    child: _buildDashboardBody(),
  );
}

}
