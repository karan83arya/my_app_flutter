import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/web/web_admitcard.dart';

class GenerateAdmitCardPage extends StatefulWidget {
  final int schoolId;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const GenerateAdmitCardPage({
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
  State<GenerateAdmitCardPage> createState() =>
      _GenerateAdmitCardPageState();
}

class _GenerateAdmitCardPageState
    extends State<GenerateAdmitCardPage> {
  bool isLoading = true;

  List classes = [];
  List exams = [];
  List students = [];
  List sessions = [];

  int? selectedYear;
  int? selectedClass;
  int? selectedExam;
  int? selectedStudent;

  @override
  void initState() {
    super.initState();
    loadData();
  }

Future<void> loadData() async {

  try {

    final fy =
        await ApiService.getFinancialYears();

    final cls =
        await ApiService.getClasses();

    final exm =
        await ApiService.getExamTypes(

      schoolId: widget.schoolId,

    );

    setState(() {

      sessions = fy;

      classes = cls;

      exams = exm;

      isLoading = false;

    });

  } catch (e) {

    print(e);

    setState(() {

      isLoading = false;

    });
  }
}

Future<void> loadStudents() async {

  if (

      selectedClass == null ||

      selectedYear == null

  ) {

    setState(() {

      students = [];

      selectedStudent = null;

    });

    return;
  }

  try {

    final data =
        await ApiService.getStudentsBySchool(

      schoolId: widget.schoolId,

      financialYearId: selectedYear,

      classId: selectedClass,

    );

    setState(() {

      students = data;

      selectedStudent = null;

    });

  } catch (e) {

    print(e);
  }
}

  void resetForm() {
    setState(() {
      selectedClass = null;
      selectedExam = null;
      selectedStudent = null;
      students = [];
    });
  }

  // Future<void> generateAdmitCard() async {
  //   if (
  //     selectedClass == null ||
  //     selectedExam == null ||
  //     selectedStudent == null
  //   ) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           "Please fill all fields",
  //         ),
  //       ),
  //     );
  //     return;
  //   }

  //   try {
  //     await ApiService.generateAdmitCard(
  //       classId: selectedClass!,
  //       examId: selectedExam!,
  //       studentId: selectedStudent!,
  //     );

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           "Admit Card Generated Successfully",
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     print(e);
  //   }
  // }

  void directPrint() {
    if (
      selectedClass == null ||
      selectedExam == null ||
      selectedStudent == null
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

    print("Direct Print");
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
                    topLabel: "Examinations",
                    title: "Generate Admit Card",
                    subtitle:
                        "Generate and print admit card for a student.",
                    imagePath:
                        "assets/images/admitcard.png",

                    gradientColors: const [
                      Color(0xFF7F5CFF),
                      Color(0xFFB084FF),
                    ],
                  imageHeight: 230,
                  imageWidth: 230,
                  imageRight: -25,
                  imageBottom: -60,

                  ),

                  Padding(
                    padding: EdgeInsets.all(
                      width * 0.035,
                    ),

                    child: Container(
                      padding: EdgeInsets.all(
                        width * 0.045,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(24),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              0.03,
                            ),

                            blurRadius: 10,

                            offset: const Offset(
                              0,
                              4,
                            ),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              Container(
                                width: 42,
                                height: 42,

                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFFF1EBFF),

                                  borderRadius:
                                      BorderRadius.circular(
                                    14,
                                  ),
                                ),

                                child: const Icon(
                                  Icons.badge_outlined,
                                  color:
                                      Color(0xFF7F5CFF),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [
                                    Text(
                                      "Generate Admit Card",

                                      style: TextStyle(
                                        fontSize:
                                            textScale > 1.1
                                                ? 18
                                                : 20,

                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 4,
                                    ),

                                    Text(
                                      "Select class, exam and student to generate admit card.",

                                      style: TextStyle(
                                        fontSize:
                                            textScale > 1.1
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

                          SizedBox(
                            height: width * 0.045,
                          ),

                          Divider(
                            color:
                                Colors.grey.shade200,
                          ),

                          SizedBox(
                            height: width * 0.04,
                          ),

                          buildModernDropdown(
                            context: context,
                            label: "Class",
                            icon:
                                Icons.menu_book_rounded,
                            value: selectedClass,
                            items: classes,
                            itemLabel: "name",

onChanged: (v) async {

  setState(() {

    selectedClass = v;

    selectedStudent = null;

    students = [];

  });

  await loadStudents();
},
                          ),

SizedBox(
  height: width * 0.04,
),

buildModernDropdown(

  context: context,

  label: "Financial Year",

  icon: Icons.calendar_month,

  value: selectedYear,

  items: sessions,

  itemLabel: "name",

  onChanged: (v) async {

    setState(() {

      selectedYear = v;

      selectedStudent = null;

      students = [];

    });

    await loadStudents();
  },
),



                          SizedBox(
                            height: width * 0.04,
                          ),

                          buildModernDropdown(
                            context: context,
                            label: "Exam",
                            icon:
                                Icons.description_outlined,
                            value: selectedExam,
                            items: exams,
                            itemLabel: "name",

                            onChanged: (v) {
                              setState(() {
                                selectedExam = v;
                              });
                            },
                          ),

                          SizedBox(
                            height: width * 0.04,
                          ),

Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    Padding(
      padding: const EdgeInsets.only(
        left: 10,
        bottom: 6,
      ),

      child: Text(
        "Student",

        style: TextStyle(
          fontSize:
              textScale > 1.1
                  ? 12
                  : 13,

          color: Colors.grey.shade700,

          fontWeight:
              FontWeight.w600,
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

        borderRadius:
            BorderRadius.circular(16),

        color: Colors.white,
      ),

      child: DropdownButtonHideUnderline(

        child: DropdownButton<int>(

          value: selectedStudent,

          isExpanded: true,

          hint: const Text(
            "Select Student",
          ),

          items: students.map((student) {

            return DropdownMenuItem<int>(

              value: student["id"],

              child: Text(

                "${student["firstName"] ?? ""} "
                "${student["lastName"] ?? ""}"
                " (${student["admissionNo"] ?? ""})",

                overflow:
                    TextOverflow.ellipsis,
              ),
            );

          }).toList(),

          onChanged: (value) {

            setState(() {

              selectedStudent = value;
            });
          },
        ),
      ),
    ),
  ],
),

                          SizedBox(
                            height: width * 0.06,
                          ),

                          Row(
                            children: [

                              Expanded(
                                flex: 2,

                                child: SizedBox(
                                  height: 52,

                                  child: ElevatedButton(
                                    style:
                                        ElevatedButton.styleFrom(
                                      elevation: 0,

                                      backgroundColor:
                                          const Color(
                                        0xFF7F5CFF,
                                      ),

                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          16,
                                        ),
                                      ),
                                    ),

onPressed: () {

  if (

    selectedClass == null ||

    selectedExam == null ||

    selectedStudent == null

  ) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(

        content: Text(
          "Please fill all fields",
        ),
      ),
    );

    return;
  }

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => WebAdmitCardPage(

        studentId:
            selectedStudent!,

        examId:
            selectedExam!,
      ),
    ),
  );
},

                                    child: FittedBox(
                                      fit:
                                          BoxFit.scaleDown,

                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment
                                                .center,

                                        children: const [
                                          Icon(
                                            Icons.badge,
                                            color:
                                                Colors.white,
                                            size: 18,
                                          ),

                                          SizedBox(
                                            width: 6,
                                          ),

                                          Text(
                                            "Generate Admit Card",

                                            overflow:
                                                TextOverflow
                                                    .ellipsis,

                                            style:
                                                TextStyle(
                                              color:
                                                  Colors.white,

                                              fontWeight:
                                                  FontWeight
                                                      .bold,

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
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 10,
            bottom: 6,
          ),

          child: Text(
            label,

            style: TextStyle(
              fontSize:
                  textScale > 1.1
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

            borderRadius:
                BorderRadius.circular(16),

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
                    color:
                        const Color(0xFF7F5CFF),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      "Select $label",

                      overflow:
                          TextOverflow.ellipsis,

                      style: TextStyle(
                        color:
                            Colors.grey.shade500,

                        fontSize:
                            textScale > 1.1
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
                        color: const Color(
                          0xFF7F5CFF,
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: Text(
                          item['termType'] != null

                            ? "${item[itemLabel]} (${item['termType']})"

                            : item[itemLabel].toString(),

                          overflow:
                              TextOverflow
                                  .ellipsis,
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
