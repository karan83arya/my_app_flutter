import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';

const primaryColor = Color(0xFF7F5CFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class AddFeeStructurePage extends StatefulWidget {

  final int schoolId;

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const AddFeeStructurePage({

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
  State<AddFeeStructurePage> createState() =>
      _AddFeeStructurePageState();
}

class _AddFeeStructurePageState
    extends State<AddFeeStructurePage> {

  final feeHeadController =
      TextEditingController();

  final amountController =
      TextEditingController();

  final dueDateController =
      TextEditingController();

  final descriptionController =
      TextEditingController();


  bool isLoading = true;
  int? selectedClass;

  int? selectedFinancialYear;

  String? selectedFrequency;

  bool isMandatory = false;

  List financialYears = [];
  List classes = [];

  List frequencies = [

    {
      "id": "Monthly",
      "name": "Monthly",
    },

    {
      "id": "Quarterly",
      "name": "Quarterly",
    },

    {
      "id": "Half Yearly",
      "name": "Half Yearly",
    },

    {
      "id": "Yearly",
      "name": "Yearly",
    },
  ];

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
                  "Fee Structure",

              title:
                  "Add Fee Structure",

              subtitle:
                  "Create and manage fee \nstructures easily.",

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

  padding: const EdgeInsets.all(16),

  child: Container(

              width: double.infinity,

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

                        width: 54,

                        height: 54,

                        decoration:
                            BoxDecoration(

                          color:
                              const Color(
                            0xFFF3EEFF,
                          ),

                          borderRadius:
                              BorderRadius
                                  .circular(
                            16,
                          ),
                        ),

                        child:
                            const Icon(

                          Icons
                              .account_balance_wallet_outlined,

                          color:
                              primaryColor,

                          size: 28,
                        ),
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      const Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(

                              "Add Fee Structure",

                              style:
                                  TextStyle(

                                fontSize:
                                    24,

                                fontWeight:
                                    FontWeight
                                        .bold,

                                color:
                                    textPrimary,
                              ),
                            ),

                            SizedBox(
                              height: 4,
                            ),

                            Text(

                              "Create new fee structure for students.",

                              style:
                                  TextStyle(

                                color:
                                    textSecondary,

                                fontSize:
                                    14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  buildLabel(
                    "Fee Head Name *",
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  buildTextField(

                    controller:
                        feeHeadController,

                    hint:
                        "e.g. Tuition Fee, Library Fee, Sports Fee...",
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  Row(

                    children: [

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            buildLabel(
                              "Class *",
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
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            buildLabel(
                              "Financial Year *",
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            buildDropdown(

                              value:
                                  selectedFinancialYear,

                              items:
                                  financialYears,

                              hint:
                                  "Select Year",

                              onChanged:
                                  (value) {

                                setState(() {

                                  selectedFinancialYear =
                                      value;

                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  Row(

                    children: [

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            buildLabel(
                              "Payment Frequency *",
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            buildDropdown(

                              value:
                                  selectedFrequency,

                              items:
                                  frequencies,

                              hint:
                                  "Select Frequency",

                              onChanged:
                                  (value) {

                                setState(() {

                                  selectedFrequency =
                                      value;

                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            buildLabel(
                              "Amount (₹) *",
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            buildTextField(

                              controller:
                                  amountController,

                              hint: "0.00",

                              keyboardType:
                                  TextInputType
                                      .number,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  buildLabel(
                    "Due Date",
                  ),

                  const SizedBox(
                    height: 8,
                  ),

InkWell(

  onTap: () async {

    final pickedDate =
        await showDatePicker(

      context: context,

      initialDate:
          DateTime.now(),

      firstDate:
          DateTime(2020),

      lastDate:
          DateTime(2100),
    );

    if (pickedDate != null) {

      dueDateController.text =

"${pickedDate.year}-"
"${pickedDate.month.toString().padLeft(2, '0')}-"
"${pickedDate.day.toString().padLeft(2, '0')}";
    }
  },

  child: AbsorbPointer(

    child: buildTextField(

      controller:
          dueDateController,

      hint:
          "Due Date",
    ),
  ),
),

                  const SizedBox(
                    height: 22,
                  ),

                  buildLabel(
                    "Description / Notes",
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  TextField(

                    controller:
                        descriptionController,

                    maxLines: 4,

                    decoration:
                        InputDecoration(

                      hintText:
                          "Optional notes about this fee head...",

                      filled: true,

                      fillColor:
                          Colors.white,

                      contentPadding:
                          const EdgeInsets.all(
                        18,
                      ),

                      enabledBorder:
                          OutlineInputBorder(

                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),

                        borderSide:
                            BorderSide(

                          color: Colors
                              .grey
                              .shade300,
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
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Row(

                    children: [

                      Switch(

                        value:
                            isMandatory,

                        activeThumbColor:
                            primaryColor,

                        onChanged:
                            (value) {

                          setState(() {

                            isMandatory =
                                value;

                          });
                        },
                      ),

                      const SizedBox(
                        width: 6,
                      ),

                      const Expanded(

                        child: Text(

                          "Mandatory Fee",

                          style: TextStyle(

                            fontWeight:
                                FontWeight.w600,

                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 28,
                  ),

                  Row(

                    children: [

                      Expanded(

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

                            minimumSize:
                                const Size(
                              double.infinity,
                              56,
                            ),

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                          ),

onPressed: () async {

  try {

    await ApiService.addFeeStructure(

      schoolId:
          widget.schoolId,

      classId:
          selectedClass!,

      feeHead:
          feeHeadController.text,

      amount:
          double.parse(
        amountController.text,
      ),

      frequency:
          selectedFrequency!,

      financialYearId:
          selectedFinancialYear!,

      dueDate:
          dueDateController.text,

      createdBy:
          widget.userId ?? 0,

      description:
          descriptionController.text,

      isMandatory:
          isMandatory ? 1 : 0,
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      const SnackBar(

        content: Text(
          "Fee Structure Added Successfully",
        ),
      ),
    );

    Navigator.pop(context);

  } catch (e) {

    print(e);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(
        content: Text(
          e.toString(),
        ),
      ),
    );
  }
},

                          label:
                              const Text(

                            "Save Fee Structure",

                            style:
                                TextStyle(

                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight.bold,

                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      SizedBox(

                        height: 56,

                        child:
                            OutlinedButton
                                .icon(

                          style:
                              OutlinedButton
                                  .styleFrom(

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                          ),

                          onPressed: () {

                            feeHeadController
                                .clear();

                            amountController
                                .clear();

                            dueDateController
                                .clear();

                            descriptionController
                                .clear();

                            setState(() {

                              selectedClass =
                                  null;

                              selectedFinancialYear =
                                  null;

                              selectedFrequency =
                                  null;

                              isMandatory =
                                  false;
                            });
                          },

                          icon: const Icon(
                            Icons.refresh,
                          ),

                          label: const Text(
                            "Reset",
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

    TextInputType? keyboardType,
  }) {

    return TextField(

      controller: controller,

      keyboardType:
          keyboardType,

decoration:
    InputDecoration(

  hintText: hint,

  suffixIcon:

      controller ==
              dueDateController

          ? const Icon(
              Icons.calendar_month,
              color: primaryColor,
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
                e['name']
                    .toString(),
              ),
            );

          }).toList(),

          onChanged: onChanged,
        ),
      ),
    );
  }
}
