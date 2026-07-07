import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

class AdmissionConvertPage extends StatefulWidget {

  final int enquiryId;

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const AdmissionConvertPage({
    super.key,
    required this.enquiryId,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<AdmissionConvertPage> createState() =>
      _AdmissionConvertPageState();
}

class _AdmissionConvertPageState
    extends State<AdmissionConvertPage> {

  bool loading = true;

  Map enquiry = {};

  List classes = [];

  List financialYears = [];

  List sections = [];

  String? selectedClass;

  String? selectedFinancialYear;

  String? selectedSection;

  String? selectedBloodGroup;

  DateTime admissionDate = DateTime.now();

  final List bloodGroups = [

    "A+",
    "A-",
    "B+",
    "B-",
    "AB+",
    "AB-",
    "O+",
    "O-",
  ];

  final TextEditingController lastNameController =
      TextEditingController();

  final Color primary =
      const Color(0xFF5B2EFF);

  @override
  void initState() {

    super.initState();

    fetchConvertData();
  }

Future<void> fetchConvertData() async {

  try {

    /// GET ENQUIRY
    final enquiryData =
        await ApiService.getEnquiryById(
      widget.enquiryId,
    );

    /// GET CLASSES
    final classesData =
        await ApiService.getClasses();

    /// GET FINANCIAL YEARS
    final fyData =
        await ApiService.getFinancialYears();

    setState(() {

      enquiry = enquiryData ?? {};

      classes = classesData ?? [];

      financialYears = fyData ?? [];

      /// PREFILL VALUES
      selectedClass =
          enquiry['classId']?.toString();

      selectedFinancialYear =
          enquiry['financialYearId']
              ?.toString();

      selectedBloodGroup =
          enquiry['bloodGroup']
              ?.toString();

      loading = false;
    });

    /// LOAD SECTIONS IF CLASS EXISTS
    if (selectedClass != null &&
        selectedFinancialYear != null) {

      await loadSections();
    }

    /// SPLIT NAME
    final parts =
        (enquiry['studentName'] ?? '')
            .toString()
            .trim()
            .split(' ');

    if (parts.length > 1) {

      lastNameController.text =
          parts.sublist(1).join(' ');
    }

  } catch (e) {

    print("ERROR FETCHING CONVERT DATA");
    print(e);

    setState(() {

      loading = false;
    });
  }
}

  Future<void> loadSections() async {

    if (selectedClass == null ||
        selectedFinancialYear == null) {
      return;
    }

    try {

      final response =
          await ApiService.getSectionsByClass(

        enquiry['schoolId'].toString(),

        selectedClass.toString(),

        selectedFinancialYear.toString(),
      );

      setState(() {

        sections = response;

        selectedSection = null;
      });

    } catch (e) {

      print(e);
    }
  }

  String formatDate(dynamic value) {

    try {

      if (value == null) return '';

      final date =
          DateTime.parse(value.toString());

      return DateFormat(
        "dd MMM yyyy",
      ).format(date);

    } catch (e) {

      return value.toString();
    }
  }

@override
Widget build(BuildContext context) {

  if (loading) {

    return const Scaffold(

      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  final parts =
      (enquiry['studentName'] ?? '')
          .toString()
          .split(' ');

  final firstName =
      parts.isNotEmpty
          ? parts.first
          : '';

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

    child: Scaffold(

      backgroundColor:
          const Color(0xFFF5F6FB),

      body: SafeArea(

        child: Column(

          children: [

            /// FIXED HEADER
            Container(

              width: double.infinity,

              padding:
                  const EdgeInsets.fromLTRB(
                16,
                18,
                16,
                18,
              ),

              decoration:
                  const BoxDecoration(

                gradient: LinearGradient(

                  begin:
                      Alignment.topLeft,

                  end:
                      Alignment.bottomRight,

colors: [

  Color(0xFF735CFF),

  Color(0xFF9A8BFF),
],
                ),

                borderRadius:
                    BorderRadius.only(

                  bottomLeft:
                      Radius.circular(28),

                  bottomRight:
                      Radius.circular(28),
                ),
              ),

              child: Row(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  /// LOGO
                  Container(

                    width: 56,

                    height: 56,

                    decoration:
                        BoxDecoration(

                      color: Colors.white
                          .withOpacity(
                        0.12,
                      ),

                      shape:
                          BoxShape.circle,
                    ),

                    child: const Icon(

                      Icons
                          .school_outlined,

                      color:
                          Colors.white,

                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 14),

                  /// TEXT
                  Expanded(

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: const [

                        Text(

                          "Convert Enquiry To Admission",

                          style: TextStyle(

                            color:
                                Colors.white,

                            fontSize: 20,

                            fontWeight:
                                FontWeight
                                    .w800,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(

                          "Update the details below and convert this enquiry into an admission.",

                          style: TextStyle(

                            color:
                                Colors.white70,

                            fontSize: 13,

                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// SCROLLABLE BODY
            Expanded(

              child:
                  SingleChildScrollView(

                padding:
                    const EdgeInsets.fromLTRB(
                  10,
                  12,
                  10,
                  24,
                ),

                child: Column(

                  children: [

Container(

  width: double.infinity,

  padding: const EdgeInsets.all(16),

  decoration: BoxDecoration(

    color: const Color(0xFFF7F9FC),

    borderRadius: BorderRadius.circular(18),

    border: Border(

      left: BorderSide(

        color: primary,

        width: 4,
      ),
    ),
  ),

  child: Column(

    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      /// TITLE
      Row(

        children: [

          Icon(
            Icons.info_rounded,
            size: 18,
            color: primary,
          ),

          const SizedBox(width: 8),

          Text(

            "Enquiry Summary",

            style: TextStyle(

              fontSize: 18,

              fontWeight: FontWeight.w700,

              color: primary,
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      /// ROW 1
      Row(

        children: [

          Expanded(

            child: summaryTextItem(
              "Student Name",
              enquiry['studentName'] ?? '',
            ),
          ),

          const SizedBox(width: 18),

          Expanded(

            child: summaryTextItem(
              "Father's Name",
              enquiry['fatherName'] ?? '',
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      /// ROW 2
      Row(

        children: [

          Expanded(

            child: summaryTextItem(
              "Gender",
              enquiry['gender'] ?? '',
            ),
          ),

          const SizedBox(width: 18),

          Expanded(

            child: summaryTextItem(

              "Date of Birth",

              formatDate(
                enquiry['dateOfBirth'],
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      /// ROW 3
      Row(

        children: [

          Expanded(

            child: summaryTextItem(
              "Mobile",
              enquiry['mobile'] ?? '',
            ),
          ),

          const SizedBox(width: 18),

          Expanded(

            child: summaryTextItem(
              "Class Applied",
              enquiry['courseApplying'] ?? '',
            ),
          ),
        ],
      ),
    ],
  ),
),

                    const SizedBox(height: 10),

                    /// ADMISSION DETAILS
                    buildCard(

                      child: Column(

                        children: [

                          buildHeading(
                            Icons.school_outlined,
                            "Admission Details",
                          ),

                          const SizedBox(
                            height: 14,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child:
                                    modernDropdown(

                                  label:
                                      "Financial Year *",

                                  value:
                                      selectedFinancialYear,

                                  items:
                                      financialYears.map((e) {

                                    return DropdownMenuItem(

                                      value:
                                          e['id']
                                              .toString(),

                                      child: Text(
                                        e['name'],
                                      ),
                                    );
                                  }).toList(),

                                  onChanged: (v) {

                                    setState(() {

                                      selectedFinancialYear =
                                          v.toString();
                                    });

                                    loadSections();
                                  },
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(

                                child:
                                    modernDropdown(

                                  label:
                                      "Class / Grade *",

                                  value:
                                      selectedClass,

                                  items:
                                      classes.map((e) {

                                    return DropdownMenuItem(

                                      value:
                                          e['id']
                                              .toString(),

                                      child: Text(
                                        e['name'],
                                      ),
                                    );
                                  }).toList(),

                                  onChanged: (v) {

                                    setState(() {

                                      selectedClass =
                                          v.toString();
                                    });

                                    loadSections();
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child:
                                    modernDropdown(

                                  label:
                                      "Section *",

                                  value:
                                      selectedSection,

                                  items:
                                      sections.map((e) {

                                    return DropdownMenuItem(

                                      value:
                                          e['id']
                                              .toString(),

                                      child: Text(
                                        e['name'],
                                      ),
                                    );
                                  }).toList(),

                                  onChanged: (v) {

                                    setState(() {

                                      selectedSection =
                                          v.toString();
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(

                                child:
                                    modernDropdown(

                                  label:
                                      "Blood Group",

                                  value:
                                      selectedBloodGroup,

                                  items:
                                      bloodGroups.map((e) {

                                    return DropdownMenuItem(

                                      value: e,

                                      child: Text(e),
                                    );
                                  }).toList(),

                                  onChanged: (v) {

                                    setState(() {

                                      selectedBloodGroup =
                                          v.toString();
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          modernField(

                            label:
                                "Admission Date *",

                            value: DateFormat(
                              "dd MMM yyyy",
                            ).format(
                              admissionDate,
                            ),

                            icon:
                                Icons.calendar_today_outlined,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),
                    
                    /// CONFIRM DATA
                    buildCard(

                      child: Column(

                        children: [

                          buildHeading(
                            Icons.person_outline,
                            "Confirm Enquiry Data",
                          ),

                          const SizedBox(
                            height: 14,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child: modernField(
                                  label:
                                      "First Name",
                                  value:
                                      firstName,
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

Expanded(

  child: modernField(

    label: "Last Name",

    value: lastNameController.text,
  ),
),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child: modernField(
                                  label: "Gender",
                                  value:
                                      enquiry['gender'] ?? '',
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(

                                child:
                                    modernField(

                                  label:
                                      "Date of Birth",

                                  value:
                                      formatDate(
                                    enquiry[
                                        'dateOfBirth'],
                                  ),

                                  icon:
                                      Icons.calendar_today_outlined,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child: modernField(
                                  label:
                                      "Father's Name",

                                  value:
                                      enquiry['fatherName'] ?? '',
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(

                                child: modernField(
                                  label:
                                      "Mother's Name",

                                  value:
                                      enquiry['motherName'] ?? '',
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

modernField(

  label: "Mobile Number",

  value: enquiry['mobile'] ?? '',
),

const SizedBox(
  height: 10,
),

modernField(

  label: "Email Address",

  value: enquiry['email'] ?? '',
),

                          const SizedBox(
                            height: 14,
                          ),

                          /// WARNING
                          Container(

                            padding:
                                const EdgeInsets.all(
                              14,
                            ),

                            decoration:
                                BoxDecoration(

                              color:
                                  const Color(
                                0xFFFFF8EA,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),

                              border: Border.all(
                                color:
                                    const Color(
                                  0xFFFFD36A,
                                ),
                              ),
                            ),

                            child: Row(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                const Icon(

                                  Icons
                                      .warning_amber_rounded,

                                  color:
                                      Colors.orange,

                                  size: 30,
                                ),

                                const SizedBox(
                                  width: 12,
                                ),

                                Expanded(

                                  child: Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,

                                    children: const [

                                      Text(

                                        "Confirm Conversion",

                                        style:
                                            TextStyle(

                                          fontSize:
                                              16,

                                          fontWeight:
                                              FontWeight
                                                  .w700,
                                        ),
                                      ),

                                      SizedBox(
                                        height: 4,
                                      ),

                                      Text(

                                        "This will create a new student record and mark the enquiry as Admitted.",

                                        style:
                                            TextStyle(
                                          height:
                                              1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(
                            height: 14,
                          ),

                          /// BUTTONS
                          Row(

                            children: [

                              Expanded(

                                child: SizedBox(

                                  height: 52,

                                  child:
                                      OutlinedButton.icon(

                                    style:
                                        OutlinedButton
                                            .styleFrom(

                                      side:
                                          BorderSide(
                                        color:
                                            primary,
                                      ),

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          16,
                                        ),
                                      ),
                                    ),

                                    onPressed: () {

                                      setState(() {

                                        selectedClass =
                                            null;

                                        selectedSection =
                                            null;

                                        selectedBloodGroup =
                                            null;

                                        selectedFinancialYear =
                                            null;
                                      });
                                    },

                                    icon: Icon(
                                      Icons.refresh,
                                      color:
                                          primary,
                                    ),

                                    label: Text(

                                      "Reset",

                                      style:
                                          TextStyle(
                                        color:
                                            primary,

                                        fontWeight:
                                            FontWeight
                                                .w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(

                                flex: 2,

                                child: SizedBox(

                                  height: 52,

                                  child:
                                      ElevatedButton.icon(

                                    style:
                                        ElevatedButton
                                            .styleFrom(

                                      backgroundColor: Color(0xFFB084FF),

                                      elevation: 0,

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          16,
                                        ),
                                      ),
                                    ),

                                    onPressed: () {

                                      ScaffoldMessenger.of(
                                              context)
                                          .showSnackBar(

                                        const SnackBar(

                                          content:
                                              Text(
                                            "Convert to Admission clicked",
                                          ),
                                        ),
                                      );
                                    },

                                    icon:
                                        const Icon(

                                      Icons.send_rounded,

                                      color:
                                          Colors.white,
                                    ),

                                    label:
                                        const Text(

                                      "Convert to Admission",

                                      style:
                                          TextStyle(

                                        color:
                                            Colors.white,

                                        fontWeight:
                                            FontWeight
                                                .w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 16,
                          ),

                          Row(

                            children: [

                              Icon(
                                Icons.lock_outline,
                                size: 16,
                                color: Colors
                                    .grey.shade500,
                              ),

                              const SizedBox(
                                width: 6,
                              ),

                              Expanded(

                                child: Text(

                                  "Your information is secure and will not be shared.",

                                  style: TextStyle(

                                    fontSize: 12,

                                    color: Colors
                                        .grey
                                        .shade600,
                                  ),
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
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget buildCard({
    required Widget child,
  }) {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withOpacity(
              0.04,
            ),

            blurRadius: 12,

            offset:
                const Offset(0, 4),
          ),
        ],
      ),

      child: child,
    );
  }

Widget buildHeading(
  IconData icon,
  String title,
) {

  return Row(

    children: [

      Container(

        width: 42,

        height: 42,

        decoration: BoxDecoration(

          shape: BoxShape.circle,

          color: Colors.black.withOpacity(
            0.08,
          ),
        ),

        child: Icon(
          icon,
          color: const Color.fromARGB(255, 53, 53, 53),
          size: 20,
        ),
      ),

      const SizedBox(width: 12),

      Text(

        title,

        style: TextStyle(

          fontSize: 18,

          fontWeight:
              FontWeight.w600,

          color: const Color.fromARGB(255, 53, 53, 53),
        ),
      ),
    ],
  );
}

  Widget summaryRow(

    IconData icon1,
    String label1,
    String value1,

    IconData icon2,
    String label2,
    String value2,
  ) {

    return Row(

      children: [

        Expanded(

          child: summaryItem(
            icon1,
            label1,
            value1,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(

          child: summaryItem(
            icon2,
            label2,
            value2,
          ),
        ),
      ],
    );
  }

  Widget summaryItem(
    IconData icon,
    String label,
    String value,
  ) {

    return Row(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Container(

          width: 42,

          height: 42,

          decoration: BoxDecoration(

            shape: BoxShape.circle,

            color:
                primary.withOpacity(
              0.08,
            ),
          ),

          child: Icon(
            icon,
            size: 18,
            color: primary,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              Text(

                label,

                style: TextStyle(

                  fontSize: 12,

                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 4),

              Text(

                value,

                maxLines: 2,

                overflow:
                    TextOverflow.ellipsis,

                style: const TextStyle(

                  fontSize: 15,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

Widget summaryTextItem(

  String label,

  String value,
) {

  return Column(

    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      Text(

        label,

        style: TextStyle(

          fontSize: 12,

          color: Colors.grey.shade500,

          fontWeight: FontWeight.w500,
        ),
      ),

      const SizedBox(height: 4),

      Text(

        value.isEmpty ? "-" : value,

        maxLines: 2,

        overflow: TextOverflow.ellipsis,

        style: const TextStyle(

          fontSize: 16,

          fontWeight: FontWeight.w500,

          color: Color.fromARGB(255, 70, 70, 70),
        ),
      ),
    ],
  );
}

  Widget modernDropdown({

    required String label,

    required String? value,

    required List<DropdownMenuItem>
        items,

    required Function(dynamic)
        onChanged,
  }) {

    return Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),

      child: DropdownButtonFormField(

        initialValue: value,

        isExpanded: true,

        decoration: InputDecoration(

          border: InputBorder.none,

          labelText: label,

          labelStyle: TextStyle(
            fontSize: 13,
            color:
                Colors.grey.shade600,
          ),
        ),

        items: items,

        onChanged: onChanged,
      ),
    );
  }

  Widget modernField({

    required String label,

    required String value,

    IconData? icon,
  }) {

    return Container(

      padding:
          const EdgeInsets.symmetric(

        horizontal: 14,

        vertical: 14,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),

      child: Row(

        children: [

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  label,

                  style: TextStyle(

                    fontSize: 12,

                    color:
                        Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(

                  value,

                  maxLines: 2,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(

                    color: Colors.grey.shade600,

                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          if (icon != null)
            Icon(
              icon,
              size: 18,
              color:
                  Colors.grey.shade600,
            ),
        ],
      ),
    );
  }
}
