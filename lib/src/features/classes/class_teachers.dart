import 'package:flutter/material.dart';
import 'package:my_app/src/features/classes/class_teacher_add.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';

class ClassTeachersPage extends StatefulWidget {

  final int schoolId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const ClassTeachersPage({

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
  State<ClassTeachersPage> createState() =>
      _ClassTeachersPageState();
}

class _ClassTeachersPageState
    extends State<ClassTeachersPage> {

  bool isLoading = true;

  List<dynamic> teachers = [];

  @override
  void initState() {

    super.initState();

    loadTeachers();
  }

  Future<void> loadTeachers() async {

    try {

      final data =
          await ApiService.getClassTeachers(
        widget.schoolId,
      );

      setState(() {

        teachers = data;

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
      floatingActionButton: CustomFloatingButton(
        label: "Class Teacher",
onPressed: () async {

  final result = await Navigator.push(

    context,

    MaterialPageRoute(

builder: (_) => AddClassTeacherPage(
  schoolId: widget.schoolId,

  menus: widget.menus,
  isLoadingMenus: widget.isLoadingMenus,

  photoUrl: widget.photoUrl,
  userId: widget.userId,

  navigateToPage: widget.navigateToPage,
  refreshPhoto: widget.refreshPhoto,
),
    ),
  );

  if (result == true) {

    loadTeachers();
  }
},
      ),
      child: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                SupportHeader(
                  topLabel: "Academics",
                  title: "Class Teachers",
                  subtitle: "Manage class teacher assignments easily.",
                  imagePath: "assets/images/class.png",
                  gradientColors: const [
                    Color(0xFF7F5CFF),
                    Color(0xFFB084FF),
                  ],
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: teachers.length,
                    itemBuilder: (context, index) {
                      final teacher = teachers[index];
                      final fullName = "${teacher['firstName'] ?? ''} ${teacher['lastName'] ?? ''}";
                      return Container(
                        margin: const EdgeInsets.only(
                          bottom: 14,
                        ),
                        padding:  const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset:
                                  const Offset(0,4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AvatarUtils.getAvatarColor(fullName),
                              backgroundImage: teacher['profileImage'] != null
                                      ? NetworkImage(
                                          teacher['profileImage'],
                                        )
                                      : null,
                              child: teacher['profileImage'] == null
                                      ? Text(
                                          fullName.substring(0,1,),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        )
                                      : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child:Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(fullName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${teacher['className']} - Section ${teacher['sectionName']}",
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ],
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
