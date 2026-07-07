import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/web/web_receipt_page.dart';

class CollectFeePage extends StatefulWidget {
  final int schoolId;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const CollectFeePage({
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
  State<CollectFeePage> createState() =>
      _CollectFeePageState();
}

class _CollectFeePageState
    extends State<CollectFeePage> {

  bool isLoading = true;
  List sessions = [];
  int? selectedYear;
  int? selectedClass;
  int? selectedStudent;
  int? selectedFee;

  String paymentMode = "Cash";

  final amountController =
      TextEditingController();

  final remarksController =
      TextEditingController();

  DateTime paymentDate =
      DateTime.now();

  // TEMP DATA
  List financialYears = [];
  List classes = [];
  List students = [];
  List fees = [];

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
        sessions = fy;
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

Future<void> loadStudents() async {

  if (selectedClass == null ||
      selectedYear == null) {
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

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;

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
  topLabel: "Fees",
  title: "Collect Fee",
  subtitle:
      "Collect student fee and \ngenerate receipt instantly.",
  imagePath: "assets/images/fee1.png",
  gradientColors: const [
    Color(0xFF7F5CFF),
    Color(0xFFB084FF),
  ],

  imageHeight: 195,
  imageWidth: 195,
  imageRight: -25,
  imageBottom: -90,
),

            Padding(
              padding:
                  const EdgeInsets.all(16),

              child: Container(
                padding:
                    const EdgeInsets.all(20),

                decoration:
                    BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                          24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(
                              0.03),
                      blurRadius: 10,
                    )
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
                          width: 45,
                          height: 45,
                          decoration:
                              BoxDecoration(
                            color:
                                const Color(
                                    0xFFF1EBFF),

                            borderRadius:
                                BorderRadius
                                    .circular(
                                        14),
                          ),

                          child: const Icon(
                            Icons.currency_rupee,
                            color: Color(
                                0xFF7F5CFF),
                          ),
                        ),

                        const SizedBox(
                            width: 12),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Collect Fee",
                                style:TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text("Fill details and collect fee.",
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              )
                            ],
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 25),

                    buildDropdown(
                      label: "Financial Year",
                      value: selectedYear,
                      icon: Icons.calendar_month,
                      items: sessions,
                      itemLabel: "name",
                      onChanged: (value) async {
                        setState(() {
                          selectedYear = value;
                          selectedStudent = null;
                        });
                        await loadStudents();
                      },
                    ),

                    const SizedBox(height: 18),

                    buildDropdown(
                      label: "Class",
                      value: selectedClass,
                      icon: Icons.school_outlined,
                      items: classes,
                      itemLabel: "name",
                      onChanged: (value) async {
                        setState(() {
                          selectedClass = value;
                          selectedStudent = null;
                          students = [];
                        });
                        await loadStudents();
                      },
                    ),

                    const SizedBox(height: 18),

Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [

    const Text(
      "Student",
      style: TextStyle(
        fontWeight: FontWeight.w600,
      ),
    ),

    const SizedBox(height: 6),

    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        borderRadius:
            BorderRadius.circular(16),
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
              ),
            );

          }).toList(),

onChanged: (value) async {

  setState(() {
    selectedStudent = value;
    selectedFee = null;
    fees = [];
  });

  if (value != null) {

final data =
    await ApiService.getStudentFees(

  studentId: value,

  schoolId: widget.schoolId,

);


    setState(() {
      fees = data;
    });
  }
},
        ),
      ),
    ),
  ],
),

                    const SizedBox(
                        height: 18),

Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    const Text(
      "Fee Head",
      style: TextStyle(
        fontWeight:
            FontWeight.w600,
      ),
    ),

    const SizedBox(height: 6),

    Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),

      decoration: BoxDecoration(

        border: Border.all(
          color:
              Colors.grey.shade300,
        ),

        borderRadius:
            BorderRadius.circular(
                16),
      ),

      child:
          DropdownButtonHideUnderline(

        child: DropdownButton<int>(

          value: selectedFee,

          isExpanded: true,

          hint: const Text(
            "Select Fee Head",
          ),

          items: fees.map((fee) {

            return DropdownMenuItem<int>(

              value: fee["id"],

              child: Text(

                "${fee["feeHead"]} "
                "(Due ₹${fee["dueAmount"]})",

              ),
            );

          }).toList(),

          onChanged: (value) {

            setState(() {

              selectedFee = value;

              final selected =
                  fees.firstWhere(
                (e) =>
                    e["id"] == value,
              );

              amountController.text =
                  selected["dueAmount"]
                      .toString();
            });
          },
        ),
      ),
    ),
  ],
),


                    const SizedBox(
                        height: 18),

                    buildTextField(
                      label:
                          "Amount (₹)",
                      controller:
                          amountController,
                      icon:
                          Icons.currency_rupee,
                    ),

                    const SizedBox(
                        height: 18),

                    buildDatePicker(),

                    const SizedBox(
                        height: 18),

                    buildPaymentMode(),

                    const SizedBox(
                        height: 18),

                    buildRemarks(),

                    const SizedBox(
                        height: 25),

                    SizedBox(
                      width:
                          double.infinity,
                      height: 55,

                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              const Color(
                                  0xFF7F5CFF),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        16),
                          ),
                        ),
onPressed: () async {

  if (selectedStudent == null ||
      selectedFee == null ||
      amountController.text.isEmpty) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(
        content: Text(
          "Please fill all required fields",
        ),
      ),
    );

    return;
  }

  try {

    final result =
        await ApiService.collectFee(

      studentId: selectedStudent!,

      studentFeeId: selectedFee!,

      schoolId: widget.schoolId,

      amount: double.parse(
        amountController.text,
      ),

      paymentDate:
          paymentDate
              .toIso8601String()
              .split("T")
              .first,

      paymentMode: paymentMode,

      remarks:
          remarksController.text,

      createdBy:
          widget.userId!,

    );

    if (result != null &&
        result['success'] == true) {

      final receiptNo =
          result['receiptNo'];

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            "Receipt Generated: $receiptNo",
          ),
        ),
      );

      // ====================
      // OPEN RECEIPT PAGE
      // ====================

Navigator.push(

  context,

  MaterialPageRoute(

    builder: (_) => ReceiptPdfPage(

      paymentId:
          result['paymentId'],
    ),
  ),
);

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            result?['message'] ??
            "Failed",
          ),
        ),
      );
    }

  } catch (e) {

    print(e);

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        content: Text(
          e.toString(),
        ),
      ),
    );
  }
},
                        child:
                            const Text(
                          "Collect & Generate Receipt",
                          style:
                              TextStyle(
                            color: Colors
                                .white,
                            fontSize: 15,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildDropdown({
    required String label,
    required dynamic value,
    required List items,
    required String itemLabel,
    required IconData icon,
    required Function(dynamic)
        onChanged,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        Text(
          label,
          style: const TextStyle(
            fontWeight:
                FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 14,
          ),
          decoration: BoxDecoration(
            border: Border.all(
                color:
                    Colors.grey.shade300),
            borderRadius:
                BorderRadius.circular(
                    16),
          ),
          child:
              DropdownButtonHideUnderline(
            child: DropdownButton(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons
                  .keyboard_arrow_down),

              hint: Text(
                  "Select $label"),

              items: items.map((e) {
                return DropdownMenuItem(
                  value: e['id'],
                  child: Text(
                      e[itemLabel]
                          .toString()),
                );
              }).toList(),

              onChanged: onChanged,
            ),
          ),
        )
      ],
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController
        controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType:
              TextInputType.number,
          decoration:
              InputDecoration(
            prefixIcon: Icon(icon),
            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                      16),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDatePicker() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
            "Payment Date"),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final picked =
                await showDatePicker(
              context: context,
              initialDate:
                  paymentDate,
              firstDate:
                  DateTime(2020),
              lastDate:
                  DateTime(2100),
            );

            if (picked != null) {
              setState(() {
                paymentDate =
                    picked;
              });
            }
          },
          child: Container(
            height: 56,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            decoration:
                BoxDecoration(
              border: Border.all(
                  color: Colors
                      .grey.shade300),
              borderRadius:
                  BorderRadius.circular(
                      16),
            ),
            child: Row(
              children: [
                const Icon(
                    Icons.calendar_month),
                const SizedBox(
                    width: 10),
                Text(
                  "${paymentDate.day}-${paymentDate.month}-${paymentDate.year}",
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPaymentMode() {
    return buildDropdown(
      label: "Payment Mode",
      value: paymentMode,
      icon: Icons.payment,
      items: [
        {"id": "Cash", "name": "Cash"},
        {"id": "UPI", "name": "UPI"},
        {"id": "Cheque", "name": "Cheque"},
        {"id": "DD", "name": "Demand Draft"},
        {"id": "Online", "name": "Online"},
      ],
      itemLabel: "name",
      onChanged: (value) {
        setState(() {
          paymentMode =
              value.toString();
        });
      },
    );
  }

  Widget buildRemarks() {
    return TextField(
      controller:
          remarksController,
      maxLines: 4,
      decoration:
          InputDecoration(
        hintText:
            "Optional remarks",
        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  16),
        ),
      ),
    );
  }
}
