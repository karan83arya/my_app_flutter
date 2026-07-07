import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/common_details_popup.dart';
import 'package:my_app/src/widgets/text_utils.dart';

class StudentListPage extends StatefulWidget {
  final int schoolId;

  final int? classId;
  final int? sectionId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const StudentListPage({
    super.key,
    required this.schoolId,
    this.classId,
    this.sectionId,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  List<dynamic> students = [];
  List<dynamic> filteredStudents = [];

  List<dynamic> classes = [];
  List<dynamic> sections = [];

  int? selectedClassId;
  int? selectedSectionId;

  bool isLoading = false;

  final TextEditingController searchController =
      TextEditingController();

  String selectedGender = "All";

  @override
  void initState() {
    super.initState();

    selectedClassId = widget.classId;
    selectedSectionId = widget.sectionId;

    loadClasses();
    loadSections();

    if (widget.classId != null ||
        widget.sectionId != null) {
      loadStudents();
    }
  }

  // =========================================================
  // LOAD DATA
  // =========================================================

  Future<void> loadClasses() async {
    try {
      final data = await ApiService.getClasses();

      setState(() {
        classes = data;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> loadSections() async {
    try {
      final data = await ApiService.getSections();

      setState(() {
        sections = data;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> loadStudents() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data =
          await ApiService.getStudentsBySchool(
        schoolId: widget.schoolId,
        classId: selectedClassId == -1
            ? null
            : selectedClassId,
        sectionId: selectedSectionId == -1
            ? null
            : selectedSectionId,
      );

      setState(() {
        students = data;
        filteredStudents = data;
      });
    } catch (e) {
      print(e);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Failed to load students",
          ),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  // =========================================================
  // FILTER
  // =========================================================

  void filterStudents() {
    final query =
        searchController.text.toLowerCase();

    final temp = students.where((student) {
      final fullName =
          TextUtils.capitalizeWords(
            "${student['firstName'] ?? ''} ${student['lastName'] ?? ''}",
          ).toLowerCase();

      final admission =
          (student['admissionNo'] ?? '')
              .toString()
              .toLowerCase();

      final roll =
          (student['rollNo'] ?? '')
              .toString()
              .toLowerCase();

      final gender =
          (student['gender'] ?? '')
              .toString()
              .toLowerCase();

      final matchesSearch =
          fullName.contains(query) ||
              admission.contains(query) ||
              roll.contains(query);

      final matchesGender =
          selectedGender == "All" ||
              gender ==
                  selectedGender.toLowerCase();

      return matchesSearch &&
          matchesGender;
    }).toList();

    setState(() {
      filteredStudents = temp;
    });
  }


  //=========================================================
  void showStudentPopup(dynamic student) {

  showDialog(
    context: context,

    builder: (_) {

      return CommonDetailsPopup(

        title:
            TextUtils.capitalizeWords(
              "${student['firstName'] ?? ''} ${student['lastName'] ?? ''}",
            ),

        subtitle:
            student['className'] ?? "Student",

        imageUrl: null,

        details: [

          DetailItem(
            icon: Icons.badge_outlined,
            label: "Admission No",
            value:
                student['admissionNo'] ?? '',
          ),

          DetailItem(
            icon: Icons.confirmation_number_outlined,
            label: "Roll No",
            value:
                student['rollNo'] ?? '',
          ),

          DetailItem(
            icon: Icons.male,
            label: "Gender",
            value:
                student['gender'] ?? '',
          ),

          DetailItem(
            icon: Icons.cake_outlined,
            label: "Date of Birth",
            value:
                student['dateOfBirth'] ?? '',
          ),

          DetailItem(
            icon: Icons.bloodtype_outlined,
            label: "Blood Group",
            value:
                student['bloodGroup'] ?? '',
          ),

          DetailItem(
            icon: Icons.flag_outlined,
            label: "Nationality",
            value:
                student['nationality'] ?? '',
          ),

          DetailItem(
            icon: Icons.account_balance_outlined,
            label: "Religion",
            value:
                student['religion'] ?? '',
          ),

          DetailItem(
            icon: Icons.groups_outlined,
            label: "Caste",
            value:
                student['caste'] ?? '',
          ),

          DetailItem(
            icon: Icons.credit_card_outlined,
            label: "Aadhaar No",
            value:
                student['aadhaarNo'] ?? '',
          ),

          DetailItem(
            icon: Icons.school_outlined,
            label: "Class",
            value:
                student['className'] ?? '',
          ),

          DetailItem(
            icon: Icons.group_work_outlined,
            label: "Section",
            value:
                student['sectionName'] ?? '',
          ),

          DetailItem(
            icon: Icons.person_outline,
            label: "Father Name",
            value:
                student['fatherName'] ?? '',
          ),

          DetailItem(
            icon: Icons.work_outline,
            label: "Father Occupation",
            value:
                student['fatherOccupation'] ?? '',
          ),

          DetailItem(
            icon: Icons.phone_outlined,
            label: "Father Mobile",
            value:
                student['fatherMobile'] ?? '',
          ),

          DetailItem(
            icon: Icons.email_outlined,
            label: "Father Email",
            value:
                student['fatherEmail'] ?? '',
          ),

          DetailItem(
            icon: Icons.person_2_outlined,
            label: "Mother Name",
            value:
                student['motherName'] ?? '',
          ),

          DetailItem(
            icon: Icons.work_outline,
            label: "Mother Occupation",
            value:
                student['motherOccupation'] ?? '',
          ),

          DetailItem(
            icon: Icons.phone_outlined,
            label: "Mother Mobile",
            value:
                student['motherMobile'] ?? '',
          ),

          DetailItem(
            icon: Icons.email_outlined,
            label: "Mother Email",
            value:
                student['motherEmail'] ?? '',
          ),

          DetailItem(
            icon: Icons.home_outlined,
            label: "Present Address",
            value:
                student['presentAddress'] ?? '',
          ),

          DetailItem(
            icon: Icons.location_on_outlined,
            label: "Permanent Address",
            value:
                student['permanentAddress'] ?? '',
          ),
        ],
      );
    },
  );
}

  // =========================================================
  // GENDER CHIP
  // =========================================================

Widget buildGenderChip(String gender) {
  final isSelected =
      selectedGender == gender;

  IconData? icon;

  if (gender == "Male") {
    icon = Icons.male;
  } else if (gender == "Female") {
    icon = Icons.female;
  } else {
    icon = Icons.groups_rounded;
  }

  return GestureDetector(
    onTap: () {
      setState(() {
        selectedGender = gender;
      });

      filterStudents();
    },

    child: Container(
      margin:
          const EdgeInsets.only(right: 10),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color: isSelected
            ? Colors.deepPurple
            : Colors.white,

        borderRadius:
            BorderRadius.circular(30),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [

          Icon(
            icon,
            size: 18,

            color: isSelected
                ? Colors.white
                : Colors.black87,
          ),

          const SizedBox(width: 6),

          Text(
            gender,

            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Colors.black87,

              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

  // =========================================================
  // STUDENT CARD
  // =========================================================

  Widget buildStudentCard(dynamic student) {
    final isMale =
        student['gender'] == "Male";

return GestureDetector(
  onTap: () {
    showStudentPopup(student);
  },

  child: Container(
      margin:
          const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          CircleAvatar(
            radius: 30,

            backgroundColor:
                AvatarUtils.getAvatarColor(
              student['firstName'] ?? '',
            ),

            child: Text(
              AvatarUtils.getInitial(
                student['firstName'] ?? '',
              ),

              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,

                color:
                    AvatarUtils.getTextColor(
                  student['firstName'] ?? '',
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        TextUtils.capitalizeWords(
                          "${student['firstName'] ?? ''} ${student['lastName'] ?? ''}",
                        ),

                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                buildInfoRow(
                  Icons.badge_outlined,
                  student['admissionNo'] ?? '',
                ),

                const SizedBox(height: 8),

                buildInfoRow(
                  Icons.confirmation_number_outlined,
                  student['rollNo'] ?? '',
                ),

                const SizedBox(height: 8),

                buildInfoRow(
                  Icons.school_outlined,
                  student['className'] ?? '-',
                ),

                const SizedBox(height: 3),

                Row(
                  children: [

                    Icon(
                      Icons.phone_outlined,
                      size: 18,
                      color: Colors.deepPurple,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        student['mobile'] ?? '',
                      ),
                    ),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),

                      decoration: BoxDecoration(
                        color: isMale
                            ? Colors.blue.withOpacity(0.08)
                            : Colors.pink.withOpacity(0.08),

                        borderRadius:
                            BorderRadius.circular(30),
                      ),

                      child: Row(
                       mainAxisSize: MainAxisSize.min,
                        children: [

                          Icon(
                            isMale
                                ? Icons.male
                                : Icons.female,
                            size: 16,

                            color: isMale
                                ? Colors.blue
                                : Colors.pink,
                          ),

                          const SizedBox(width: 4),

                          Text(
                            student['gender'] ?? '',

                            style: TextStyle(
                              color: isMale
                                  ? Colors.blue
                                  : Colors.pink,

                              fontWeight:
                                  FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // INFO ROW
  // =========================================================

  Widget buildInfoRow(
    IconData icon,
    String text,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.deepPurple,
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(text),
        ),
      ],
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus:
          widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage:
          widget.navigateToPage,
      refreshPhoto:
          widget.refreshPhoto,

child: CustomScrollView(
  slivers: [

    // =========================================
    // SLIDING HEADER
    // =========================================

    SliverToBoxAdapter(
      child: SupportHeader(
        topLabel: "Academics",
        title: "Student Directory",
        subtitle:
            "Manage and view student\n records with ease.",
        imagePath: "assets/images/class.png",
        gradientColors: const [
          Color(0xFF7F5CFF),
          Color(0xFFB084FF),
        ],
      ),
    ),

    // =========================================
    // STICKY FILTER SECTION
    // =========================================

    SliverPersistentHeader(
      pinned: true,
      delegate: _StickyFilterDelegate(
        child: Container(
          color: const Color(0xFFF6F1F8),

          padding: const EdgeInsets.fromLTRB(
            16,
            10,
            16,
            10,
          ),

          child: Column(
            children: [

              // =========================
              // DROPDOWNS
              // =========================

              Row(
                children: [

                  Expanded(
                    child:
                        DropdownButtonFormField<int?>(
                      isExpanded: true,

                      initialValue: classes.any(
                        (c) =>
                            c['id'] ==
                            selectedClassId,
                      )
                          ? selectedClassId
                          : null,

                      decoration: InputDecoration(
                        labelText: "Select Class",

                        filled: true,
                        fillColor: Colors.white,

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                      ),

                      items: [
                        const DropdownMenuItem(
                          value: -1,
                          child: Text("All Classes"),
                        ),

                        ...classes.map((cls) {
                          return DropdownMenuItem(
                            value: cls['id'],
                            child: Text(cls['name']),
                          );
                        }),
                      ],

                      onChanged: (value) {
                        setState(() {
                          selectedClassId = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child:
                        DropdownButtonFormField<int?>(
                      isExpanded: true,

                      initialValue: sections.any(
                        (s) =>
                            s['id'] ==
                            selectedSectionId,
                      )
                          ? selectedSectionId
                          : null,

                      decoration: InputDecoration(
                        labelText: "Select Section",

                        filled: true,
                        fillColor: Colors.white,

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                      ),

                      items: [
                        const DropdownMenuItem(
                          value: -1,
                          child: Text("All Sections"),
                        ),

                        ...sections.map((section) {
                          return DropdownMenuItem(
                            value: section['id'],
                            child: Text(section['name']),
                          );
                        }),
                      ],

                      onChanged: (value) {
                        setState(() {
                          selectedSectionId = value;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // =========================
              // SEARCH
              // =========================

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(20),

                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                    ),
                  ],
                ),

                child: TextField(
                  controller: searchController,

                  onChanged: (_) {
                    filterStudents();
                  },

                  decoration: const InputDecoration(
                    hintText: "Search students...",

                    prefixIcon:
                        Icon(Icons.search),

                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // =========================
              // GENDER CHIPS
              // =========================

              Row(
                children: [
                  buildGenderChip("All"),
                  buildGenderChip("Male"),
                  buildGenderChip("Female"),
                ],
              ),

              const SizedBox(height: 10),

              // =========================
              // BUTTON
              // =========================

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.deepPurple,

                    foregroundColor:
                        Colors.white,

                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 16,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                  ),

                  onPressed: loadStudents,

                  icon: const Icon(Icons.refresh),

                  label: const Text(
                    "Load Students",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),

    // =========================================
    // STUDENT LIST
    // =========================================

    isLoading
        ? const SliverFillRemaining(
            child: Center(
              child:
                  CircularProgressIndicator(),
            ),
          )

        : filteredStudents.isEmpty

            ? const SliverFillRemaining(
                child: Center(
                  child:
                      Text("No students found"),
                ),
              )

            : SliverPadding(
                padding:
                    const EdgeInsets.all(16),

                sliver: SliverList(
                  delegate:
                      SliverChildBuilderDelegate(
                    (context, index) {
                      return buildStudentCard(
                        filteredStudents[index],
                      );
                    },
                    childCount:
                        filteredStudents.length,
                  ),
                ),
              ),
        ],
      ),
    ); 
  }
}

class _StickyFilterDelegate
    extends SliverPersistentHeaderDelegate {

  final Widget child;

  _StickyFilterDelegate({
    required this.child,
  });

  @override
  double get minExtent => 222;

  @override
  double get maxExtent => 222;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(
    covariant SliverPersistentHeaderDelegate oldDelegate,
  ) {
    return true;
  }
}
