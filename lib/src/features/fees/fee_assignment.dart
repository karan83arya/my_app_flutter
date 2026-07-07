import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/support_header.dart';

const primaryColor = Color(0xFF7F5CFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class AssignFeePage extends StatefulWidget {

  final int schoolId;

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const AssignFeePage({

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
  State<AssignFeePage> createState() =>
      _AssignFeePageState();
}

class _AssignFeePageState
    extends State<AssignFeePage> {

  int? selectedYear;

  int? selectedFeeStructure;

  int? selectedClass;

  bool selectAllStudents = false;

  final amountController =
      TextEditingController();

  final dueDateController =
      TextEditingController();

  bool isLoading = true;
  List financialYears = [];
  List classes = [];

  List feeStructures = [];
List students = [];

List selectedStudents = [];

  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {
    try {
      final fy = await ApiService.getFinancialYears();
      final cls = await ApiService.getClasses();
      setState(() {
        financialYears = fy;
        classes = cls;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadFeeStructures() async {

  if (selectedYear == null) {
    return;
  }

  try {

    final data =
        await ApiService
            .getFeeStructuresByYear(

      schoolId:
          widget.schoolId,

      financialYearId:
          selectedYear!,
    );

    setState(() {

      feeStructures = data;

    });

  } catch (e) {

    print(e);
  }
}

Future<void> loadStudents() async {

  if (selectedYear == null ||
      selectedClass == null) {

    return;
  }

  try {

    final data =
        await ApiService
            .getStudentsByClass(

      schoolId:
          widget.schoolId,

      financialYearId:
          selectedYear!,

      classId:
          selectedClass!,
    );

    setState(() {

      students = data;

    });

  } catch (e) {

    print(e);
  }
}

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

      child: SingleChildScrollView(

        child: Column(

          children: [

            SupportHeader(

              topLabel:
                  "Fee Assignment",

              title:
                  "Assign Fee",

              subtitle:
                  "Assign selected fee structure \nto students easily.",

              imagePath:
                  "assets/images/fee2.png",

              gradientColors: const [

                Color(0xFF7F5CFF),

                Color(0xFFB084FF),
              ],
                imageHeight: 130,
                imageWidth: 130,
                imageRight: -25,
                imageBottom: -10,
            ),


            Padding(

              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),

              child: Column(

                children: [

                  // STEP 1

                  Container(

                    width:
                        double.infinity,

                    padding:
                        const EdgeInsets.all(
                      22,
                    ),

                    decoration:
                        BoxDecoration(

                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        28,
                      ),

                      boxShadow: [

                        BoxShadow(

                          color: Colors.black
                              .withOpacity(
                            0.04,
                          ),

                          blurRadius: 18,

                          offset:
                              const Offset(
                            0,
                            8,
                          ),
                        ),
                      ],
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Row(

                          children: [

                            Container(

                              child:
                                  const Icon(

                                Icons.settings,

                                color:
                                    primaryColor,

                                size: 24,
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            const Expanded(

                              child: Text(

                                "Step 1 — Select Fee Structure",

                                style:
                                    TextStyle(

                                  fontSize:
                                      18,

                                  fontWeight:
                                      FontWeight
                                          .bold,

                                  color:
                                      primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 28,
                        ),

                        buildLabel(
                          "Financial Year *",
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        buildDropdown(

                          value:
                              selectedYear,

                          items:
                              financialYears,

                          hint:
                              "Select Year",
onChanged:
    (value) async {

  setState(() {

    selectedYear =
        value;

    selectedFeeStructure =
        null;
  });

  await loadFeeStructures();
},
                        ),

                        const SizedBox(height: 22),

                        buildLabel(
                          "Fee Structure *",
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        buildDropdown(

                          value:
                              selectedFeeStructure,

                          items:
                              feeStructures,

                          hint:
                              "Select Fee Head",

onChanged: (value) {

  setState(() {

    selectedFeeStructure =
        value;

    final selectedData =
        feeStructures.firstWhere(

      (e) => e['id'] == value,
    );

    amountController.text =

        selectedData['amount']
            .toString();

    dueDateController.text =

        selectedData['dueDate']
            ?.toString() ??
        "";
  });
},
                        ),

                        const SizedBox(height: 22),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  buildLabel(
                                    "Total Amount (₹) *",
                                  ),

                                  const SizedBox(
                                    height: 8,
                                  ),

                                  buildTextField(

                                    controller:
                                        amountController,

                                    hint:
                                        "Auto-filled",
                                  ),

                                  const SizedBox(
                                    height: 6,
                                  ),

                                  const Text(

                                    "Auto-filled from selected Fee Structure. Override if needed.",

                                    style:
                                        TextStyle(

                                      color:
                                          textSecondary,

                                      fontSize:
                                          12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            Expanded(

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  buildLabel(
                                    "Due Date",
                                  ),

                                  const SizedBox(
                                    height: 8,
                                  ),

                                  InkWell(

                                    onTap:
                                        () async {

                                      final pickedDate =
                                          await showDatePicker(

                                        context:
                                            context,

                                        initialDate:
                                            DateTime
                                                .now(),

                                        firstDate:
                                            DateTime(
                                                2020),

                                        lastDate:
                                            DateTime(
                                                2100),
                                      );

                                      if (pickedDate !=
                                          null) {

                                        dueDateController
                                                .text =

                                            "${pickedDate.day.toString().padLeft(2, '0')}-"
                                            "${pickedDate.month.toString().padLeft(2, '0')}-"
                                            "${pickedDate.year}";
                                      }
                                    },

                                    child:
                                        AbsorbPointer(

                                      child:
                                          buildTextField(

                                        controller:
                                            dueDateController,

                                        hint:
                                            "Due Date",
                                      ),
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

                  const SizedBox(
                    height: 20,
                  ),

                  // STEP 2

                  Container(

                    width:
                        double.infinity,

                    padding:
                        const EdgeInsets.all(
                      22,
                    ),

                    decoration:
                        BoxDecoration(

                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        28,
                      ),

                      boxShadow: [

                        BoxShadow(

                          color: Colors.black
                              .withOpacity(
                            0.04,
                          ),

                          blurRadius: 18,

                          offset:
                              const Offset(
                            0,
                            8,
                          ),
                        ),
                      ],
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Row(

                          children: [

                            Container(

                              child:
                                  const Icon(

                                Icons.groups,

                                color:
                                    primaryColor,

                                size: 24,
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            const Expanded(

                              child: Text(

                                "Step 2 — Select Students",

                                style:
                                    TextStyle(

                                  fontSize:
                                      18,

                                  fontWeight:
                                      FontWeight
                                          .bold,

                                  color:
                                      primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 28,
                        ),

                        buildLabel(
                          "Class",
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        buildDropdown(

                          value:
                              selectedClass,

                          items:
                              classes,

                          hint:
                              "Select Class",

                          onChanged:
                              (value) {

                            setState(() {

                              selectedClass =
                                  value;

                            });
                          },
                        ),

                        const SizedBox(
                          height: 22,
                        ),

                        SizedBox(

                          width:
                              double.infinity,

                          height: 56,

                          child:
                              OutlinedButton
                                  .icon(

                            style:
                                OutlinedButton
                                    .styleFrom(

                              side:
                                  const BorderSide(

                                color:
                                    Colors.green,
                              ),

                              shape:
                                  RoundedRectangleBorder(

                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  18,
                                ),
                              ),
                            ),

onPressed: () async {

  await loadStudents();
},

                            icon:
                                const Icon(

                              Icons.groups,

                              color:
                                  Colors.green,
                            ),

                            label:
                                const Text(

                              "Load Students",

                              style:
                                  TextStyle(

                                color:
                                    Colors.green,

                                fontWeight:
                                    FontWeight
                                        .bold,

                                fontSize:
                                    16,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        Row(

                          children: [

                            Checkbox(

                              value:
                                  selectAllStudents,

                              activeColor:
                                  primaryColor,

onChanged: (value) {

  setState(() {

    selectAllStudents =
        value ?? false;

    if (selectAllStudents) {

      selectedStudents = students
          .map((e) => e['id'])
          .toList();

    } else {

      selectedStudents = [];
    }
  });
},
                            ),

                            const Expanded(

                              child: Text(

                                "Select All Students",

                                style:
                                    TextStyle(

                                  fontWeight:
                                      FontWeight
                                          .w600,

                                  fontSize:
                                      16,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 28,
                        ),

students.isEmpty

    ? Center(

        child: Column(

          children: [

            Icon(

              Icons.arrow_upward,

              color: Colors
                  .grey
                  .shade400,
            ),

            const SizedBox(
              height: 8,
            ),

            const Text(

              'Select a class and click "Load Students"',

              textAlign:
                  TextAlign.center,

              style: TextStyle(

                color:
                    textSecondary,

                fontSize: 14,
              ),
            ),
          ],
        ),
      )

    : Column(

        children: [

          Wrap(

            spacing: 10,

            runSpacing: 10,

            children:
                students.map((student) {

              final isSelected =
                  selectedStudents.contains(
                student['id'],
              );

              return GestureDetector(

                onTap: () {

                  setState(() {

                    if (isSelected) {

                      selectedStudents.remove(
                        student['id'],
                      );

                    } else {

                      selectedStudents.add(
                        student['id'],
                      );
                    }
                  });
                },

                child: Container(

                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(
                    14,
                  ),

                  decoration:
                      BoxDecoration(

                    border: Border.all(

                      color: isSelected

                          ? primaryColor

                          : Colors.grey
                              .shade300,
                    ),

                    borderRadius:
                        BorderRadius
                            .circular(
                      16,
                    ),

                    color: isSelected

                        ? const Color(
                            0xFFF3EEFF,
                          )

                        : Colors.white,
                  ),

                  child: Row(

                    children: [

                      Checkbox(

                        value:
                            isSelected,

                        activeColor:
                            primaryColor,

                        onChanged:
                            (value) {

                          setState(() {

                            if (value ==
                                true) {

                              selectedStudents
                                  .add(
                                student['id'],
                              );

                            } else {

                              selectedStudents
                                  .remove(
                                student['id'],
                              );
                            }
                          });
                        },
                      ),

                      const SizedBox(
                        width: 4,
                      ),

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(

                              student[
                                  'fullName'],

                              style:
                                  const TextStyle(

                                fontWeight:
                                    FontWeight
                                        .bold,

                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(

                              student[
                                  'admissionNo'],

                              style:
                                  const TextStyle(

                                color:
                                    textSecondary,

                                fontSize:
                                    12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );

            }).toList(),
          ),

          const SizedBox(
            height: 16,
          ),

          Align(

            alignment:
                Alignment.centerLeft,

            child: Text(

              "${selectedStudents.length} students selected",

              style: const TextStyle(

                fontWeight:
                    FontWeight.w600,

                color:
                    primaryColor,
              ),
            ),
          ),
        ],
      ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 26,
                  ),

                  SizedBox(

                    width:
                        double.infinity,

                    height: 58,

                    child:
                        ElevatedButton
                            .icon(

                      icon:
                          const Icon(

                        Icons.save,

                        color:
                            Colors.white,
                      ),

                      style:
                          ElevatedButton
                              .styleFrom(

                        backgroundColor:
                            primaryColor,

                        elevation: 0,

                        shape:
                            RoundedRectangleBorder(

                          borderRadius:
                              BorderRadius
                                  .circular(
                            18,
                          ),
                        ),
                      ),

onPressed: () async {

  if (selectedStudents.isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          'Please select students',
        ),
      ),
    );

    return;
  }

  if (selectedFeeStructure == null) {

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          'Please select fee structure',
        ),
      ),
    );

    return;
  }

final success =
    await ApiService
        .assignFeeToStudents(

  studentIds:
      selectedStudents.cast<int>(),

  feeStructureId:
      selectedFeeStructure!,

  schoolId:
      widget.schoolId,

  financialYearId:
      selectedYear!,

  totalAmount:
      double.parse(
    amountController.text,
  ),

  dueDate:
      dueDateController.text,

  createdBy:
      widget.userId!,
);

  if (success) {

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          'Fee assigned successfully',
        ),
      ),
    );

  } else {

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          'Failed to assign fee',
        ),
      ),
    );
  }
},

                      label:
                          const Text(

                        "Assign Fee to Students",

                        style:
                            TextStyle(

                          color:
                              Colors.white,

                          fontSize:
                              16,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabel(
    String text,
  ) {

    return Text(

      text,

      style: const TextStyle(

        fontWeight:
            FontWeight.w600,

        color: textPrimary,

        fontSize: 15,
      ),
    );
  }

  Widget buildTextField({

    required TextEditingController
        controller,

    required String hint,
  }) {

    return TextField(

      controller: controller,

      decoration:
          InputDecoration(

        hintText: hint,

        suffixIcon:

            controller ==
                    dueDateController

                ? const Icon(
                    Icons.calendar_month,
                    color:
                        primaryColor,
                  )

                : null,

        filled: true,

        fillColor: Colors.white,

        contentPadding:
            const EdgeInsets.symmetric(

          horizontal: 18,

          vertical: 18,
        ),

        enabledBorder:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide(

            color:
                Colors.grey.shade300,
          ),
        ),

        focusedBorder:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              const BorderSide(

            color:
                primaryColor,
          ),
        ),
      ),
    );
  }

  Widget buildDropdown({

    required dynamic value,

    required List items,

    required String hint,

    required Function(dynamic)
        onChanged,
  }) {

    return Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      decoration:
          BoxDecoration(

        color: Colors.white,

        border: Border.all(
          color:
              Colors.grey.shade300,
        ),

        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),

      child:
          DropdownButtonHideUnderline(

        child: DropdownButton(

          value: value,

          isExpanded: true,

          hint: Text(hint),

          icon: const Icon(
            Icons.keyboard_arrow_down,
          ),

items: items.map((e) {

  return DropdownMenuItem(

    value: e['id'],

    child: Text(

      e['feeHead'] ??
      e['name'] ??
      e['class_name'] ??
      '',

    ),
  );

}).toList(),

          onChanged: onChanged,
        ),
      ),
    );
  }
}
