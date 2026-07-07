import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/features/students/student_list.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';
import 'package:my_app/src/widgets/class_icon_utils.dart';

class ClassListPage extends StatefulWidget {

  final int schoolId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const ClassListPage({

    super.key,

    required this.schoolId,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<ClassListPage> createState() =>
      _ClassListPageState();
}

class _ClassListPageState
    extends State<ClassListPage> {

  bool isLoading = true;

  List<dynamic> classes = [];

  @override
  void initState() {
    super.initState();

    loadClasses();
  }

  Future<void> loadClasses() async {

    try {

      final data =
          await ApiService.getSchoolClasses(
        widget.schoolId,
      );

      setState(() {

        classes = data;

        isLoading = false;
      });

    } catch (e) {

      print(e);

      setState(() {
        isLoading = false;
      });
    }
  }

@override
Widget build(BuildContext context) {

  return AppLayout(

    menus: widget.menus,

    isLoadingMenus: widget.isLoadingMenus,

    photoUrl: widget.photoUrl,

    userId: widget.userId,

    navigateToPage: widget.navigateToPage,

    refreshPhoto: widget.refreshPhoto,

    child: isLoading

        ? const Center(
            child:
                CircularProgressIndicator(),
          )

: Column(

    children: [

      SupportHeader(

        topLabel: "Academics",

        title: "Class Directory",

        subtitle:
            "Manage classes, sections and students with ease.",

        imagePath:
            "assets/images/class.png",

        gradientColors: const [

          Color(0xFF7F5CFF),
          Color(0xFFB084FF),
        ],
      ),

Expanded(

  child: ListView.builder(

    padding:
        const EdgeInsets.all(14),

    itemCount: classes.length,

    itemBuilder:
        (context, index) {

              final cls =
                  classes[index];

              final sections =
                  cls['sections'] ?? [];

              return Card(

                margin:
                    const EdgeInsets.only(
                  bottom: 14,
                ),

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),

                child: ExpansionTile(
                  shape: RoundedRectangleBorder(
  borderRadius:
      BorderRadius.circular(24),
),

collapsedShape:
    RoundedRectangleBorder(
  borderRadius:
      BorderRadius.circular(24),
),

                  tilePadding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),

leading: Container(

  width: 52,
  height: 52,

  decoration: BoxDecoration(

    color:
        AvatarUtils.getAvatarColor(
      cls['className'],
    ),

    borderRadius:
        BorderRadius.circular(18),
  ),

  child: Icon(

    ClassIconUtils.getClassIcon(
      cls['className'],
    ),

    color:
        AvatarUtils.getTextColor(
      cls['className'],
    ),

    size: 26,
  ),
),

                  title: Text(

                    cls['className'],

style: const TextStyle(

  fontWeight:
      FontWeight.bold,

  fontSize: 18,
),
                  ),

                  subtitle: Text(
                    cls['totalStudents'] == 0

? "No students assigned"

: "${cls['totalStudents']} Students"
                  ),

                  children:
                      sections.map<Widget>((sec) {

return Container(

  margin:
      const EdgeInsets.only(
    left: 16,
    right: 16,
    bottom: 12,
  ),

  decoration: BoxDecoration(

    color:
        const Color(0xFFF8F5FF),

    borderRadius:
        BorderRadius.circular(20),
  ),

  child: ListTile(

leading: Container(

  padding:
      const EdgeInsets.all(10),

  decoration: BoxDecoration(

    color:
        Colors.deepPurple
            .withOpacity(0.08),

    shape: BoxShape.circle,
  ),

  child: const Icon(
    Icons.groups_2_outlined,
    color: Colors.deepPurple,
    size: 20,
  ),
),

                      title: Text(
                        "Section ${sec['sectionName']}",
                      ),

                      trailing: Container(

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),

                        decoration:
                            BoxDecoration(

color:
    Colors.deepPurple
        .withOpacity(0.08),

                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),

child: InkWell(

  borderRadius:
      BorderRadius.circular(20),

  onTap: () {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) => StudentListPage(

          schoolId: widget.schoolId,
          classId: cls['classId'],
          sectionId: sec['sectionId'],

          menus: widget.menus,
          isLoadingMenus:
              widget.isLoadingMenus,

          photoUrl: widget.photoUrl,
          userId: widget.userId,

          navigateToPage:
              widget.navigateToPage,

          refreshPhoto:
              widget.refreshPhoto,
        ),
      ),
    );
  },

  child: Text(

    "${sec['totalStudents']} Students",

    style: const TextStyle(

      fontWeight:
          FontWeight.w600,

      color: Colors.deepPurple,

      fontSize: 12,
    ),
  ),
),
                      ),
              ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
}
