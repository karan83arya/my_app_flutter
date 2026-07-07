import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';

class AddClassTeacherPage extends StatefulWidget {
  final int schoolId;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const AddClassTeacherPage({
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
  State<AddClassTeacherPage> createState() =>
      _AddClassTeacherPageState();
}

class _AddClassTeacherPageState extends State<AddClassTeacherPage> {
  bool isLoading = true;
  List sessions = [];
  List classes = [];
  List sections = [];
  List teachers = [];
  int? selectedSession;
  int? selectedClass;
  int? selectedSection;
  int? selectedTeacher;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final fy = await ApiService.getFinancialYears();
      final cls = await ApiService.getClasses();
      final sec = await ApiService.getSections();
      final tch = await ApiService.getAvailableClassTeachers(widget.schoolId,);
      setState(() {
        sessions = fy;
        classes = cls;
        sections = sec;
        teachers = tch;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> saveTeacher() async {
    if (
      selectedSession == null ||
      selectedClass == null ||
      selectedSection == null ||
      selectedTeacher == null
    ) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please fill all fields",
          ),
        ),
      );
      return;
    }
    try {
      await ApiService.addClassTeacher(
        financialYearId: selectedSession!,
        classId: selectedClass!,
        sectionId: selectedSection!,
        teacherId: selectedTeacher!,
        schoolId: widget.schoolId,
      );
      Navigator.pop(context, true);
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final textScale = media.textScaleFactor.clamp(1.0, 1.2);

    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,

      child: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: width * 0.06,
              ),
              child: Column(
                children: [
                  SupportHeader(
                    topLabel: "Academics",
                    title: "Class Teacher",
                    subtitle: "Assign a teacher to a specific class and section.",
                    imagePath: "assets/images/class.png",
                    gradientColors: const [
                      Color(0xFF7F5CFF),
                      Color(0xFFB084FF),
                    ],
                  ),

                  Padding(
                    padding: EdgeInsets.all(width * 0.035),
                    child: Container(
                      padding: EdgeInsets.all(width * 0.045),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(
                              0,
                              4,
                            ),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1EBFF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.person_add_alt_1,
                                  color: Color(0xFF7F5CFF),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Assign Class Teacher",
                                      style: TextStyle(
                                        fontSize: textScale > 1.1
                                                ? 18
                                                : 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      "Select session, class, section and teacher to assign.",
                                      style: TextStyle(
                                        fontSize: textScale > 1.1
                                                ? 12
                                                : 13,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: width * 0.045),

                          Divider(
                            color: Colors.grey.shade200,
                          ),

                          SizedBox(height: width * 0.04),

                          buildModernDropdown(
                            context: context,
                            label: "Session",
                            icon: Icons.calendar_month,
                            value: selectedSession,
                            items: sessions,
                            itemLabel: "name",
                            onChanged: (v) {
                              setState(() {
                                selectedSession = v;
                              });
                            },
                          ),
                          SizedBox(height: width * 0.04),

                          buildModernDropdown(
                            context: context,
                            label: "Class",
                            icon: Icons.menu_book_rounded,
                            value: selectedClass,
                            items: classes,
                            itemLabel: "name",
                            onChanged: (v) {
                              setState(() {
                                selectedClass = v;
                              });
                            },
                          ),

                          SizedBox(height: width * 0.04),

                          buildModernDropdown(
                            context: context,
                            label: "Section",
                            icon: Icons.eco_outlined,
                            value: selectedSection,
                            items: sections,
                            itemLabel: "name",
                            onChanged: (v) {
                              setState(() {
                                selectedSection = v;
                              });
                            },
                          ),

                          SizedBox(height: width * 0.04),

                          buildModernDropdown(
                            context: context,
                            label: "Teacher",
                            icon: Icons.school_outlined,
                            value: selectedTeacher,
                            items: teachers,
                            itemLabel: "fullName",
                            onChanged: (v) {
                              setState(() {
                                selectedTeacher = v;
                              });
                            },
                          ),

                          SizedBox( height: width * 0.06),

                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 52,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xFF7F5CFF),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedSession = null;
                                        selectedClass = null;
                                        selectedSection = null;
                                        selectedTeacher = null;
                                      });
                                    },

                                    child: FittedBox(
                                      fit:BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          Icon(
                                            Icons.close,
                                            color: Color(0xFF7F5CFF),
                                            size: 18,
                                          ),

                                          SizedBox(width: 4),

                                          Text(
                                            "Reset",
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Color(0xFF7F5CFF),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(width: width * 0.03),

                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: const Color(0xFF7F5CFF),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: saveTeacher,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          Icon(
                                            Icons.person_add_alt,
                                            color: Colors.white,
                                            size: 18,
                                          ),

                                          SizedBox(width: 6),

                                          Text(
                                            "Assign Teacher",
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildModernDropdown({
    required BuildContext context,
    required String label,
    required IconData icon,
    required dynamic value,
    required List items,
    required String itemLabel,
    required Function(dynamic)
        onChanged,
  }) {
    final width = MediaQuery.of(context)
            .size
            .width;
    final textScale = MediaQuery.of(context)
            .textScaleFactor
            .clamp(1.0, 1.2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 10,
            bottom: 6,
          ),

          child: Text(
            label,
            style: TextStyle(
              fontSize: textScale > 1.1
                      ? 12
                      : 13,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.035,
          ),

          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.shade300,
            ),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),

          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
              ),

              hint: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: const Color(0xFF7F5CFF),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      "Select $label",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: textScale > 1.1
                                ? 13
                                : 14,
                      ),
                    ),
                  ),
                ],
              ),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item['id'],
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: const Color(0xFF7F5CFF),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          item[itemLabel],
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
