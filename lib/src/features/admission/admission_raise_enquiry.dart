import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/modern_input.dart';
import 'package:my_app/src/widgets/location_selector.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF6A35FF);

class RaiseEnquiryPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int? schoolId;

  const RaiseEnquiryPage({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
    required this.schoolId,
  });

  @override
  State<RaiseEnquiryPage> createState() =>
      _RaiseEnquiryPageState();
}

class _RaiseEnquiryPageState
    extends State<RaiseEnquiryPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController =
      TextEditingController();
  final questionController =
      TextEditingController();
  final dobController = TextEditingController();
  final nationalityController =
      TextEditingController();
  final schoolController =
      TextEditingController();
  final fatherController =
      TextEditingController();
  final motherController =
      TextEditingController();
  final yearController = TextEditingController();
  final campusController =
      TextEditingController();
  final pincodeController =
      TextEditingController();
  final hdyhauController =
      TextEditingController();

  String? gender;
  String? heardFromValue;

  List<String> heardFromOptions = [
    "Website",
    "Social Media",
    "Newspaper",
    "Friend/Family",
    "Other",
  ];

  List classes = [];

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;
  int? selectedClass;

  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadClasses();
  }

  Future<void> loadClasses() async {
    final fetched = await ApiService.getClasses();

    setState(() {
      classes = fetched;
    });
  }

  Future<void> _selectDate(
    BuildContext context,
  ) async {
    DateTime now = DateTime.now();

    final DateTime? picked =
        await showDatePicker(
      context: context,
      initialDate:
          DateTime(now.year - 10),
      firstDate: DateTime(1950),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        dobController.text =
            "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";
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

      child: Scaffold(
        backgroundColor:
            const Color(0xFFF5F7FB),

        body: SafeArea(
          child: Column(
            children: [
              buildTopHeader(),

              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.all(
                    10,
                  ),

                  child: Column(
                    children: [
                      buildStudentSection(),

                      const SizedBox(
                        height: 10,
                      ),

                      buildParentSection(),

                      const SizedBox(
                        height: 10,
                      ),

                      buildAddressSection(),

                      const SizedBox(
                        height: 10,
                      ),

                      buildCourseSection(),

                      const SizedBox(
                        height: 10,
                      ),

                      buildAdditionalSection(),

                      const SizedBox(
                        height: 24,
                      ),

                      buildBottomButtons(),

                      const SizedBox(
                        height: 20,
                      ),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: const [
                          Icon(
                            Icons
                                .lock_outline_rounded,
                            size: 16,
                            color:
                                Colors.grey,
                          ),

                          SizedBox(width: 8),

                          Text(
                            "Your information is secure and will not be shared.",
                            style: TextStyle(
                              color:
                                  Colors
                                      .grey,
                              fontSize:
                                  13,
                              fontWeight:
                                  FontWeight
                                      .w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 30,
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

  // =========================================================
  // HEADER
  // =========================================================

  Widget buildTopHeader() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),

      decoration: const BoxDecoration(
        gradient: LinearGradient(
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
        children: [

          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: Colors.white
                  .withOpacity(0.15),

              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons
                  .assignment_outlined,
              color: Colors.white,
            ),
          ),

          const SizedBox(width:8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  "Raise Enquiry",

                  style: TextStyle(
                    color:
                        Colors.white,

                    fontSize: 24,

                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  "Fill in the details below to raise a new enquiry",

                  style: TextStyle(
                    color:
                        Colors.white70,

                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STUDENT
  // =========================================================

Widget buildStudentSection() {

  return buildSectionCard(

    icon: Icons.person_outline,

    title: "Student Details",

    child: Column(

      children: [

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Student Name",

                controller: nameController,

                isRequired: true,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "Date of Birth",

                controller: dobController,

                isRequired: true,

                readOnly: true,

                suffixIcon:
                    Icons.calendar_today_outlined,

                onTap: () => _selectDate(context),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Gender",

                isDropdown: true,

                value: gender,

                items: [

                  "Male",
                  "Female",

                ].map((e) {

                  return DropdownMenuItem(

                    value: e,

                    child: Text(e),
                  );

                }).toList(),

                onChanged: (val) {

                  setState(() {

                    gender = val;
                  });
                },
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "Nationality",

                controller:
                    nationalityController,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        ModernInput(

          label: "Current School / College",

          controller: schoolController,
        ),
      ],
    ),
  );
}

  // =========================================================
  // PARENT
  // =========================================================

Widget buildParentSection() {

  return buildSectionCard(

    icon: Icons.groups_2_outlined,

    title: "Parent / Guardian Details",

    child: Column(

      children: [

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Father's Name",

                controller: fatherController,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "Mother's Name",

                controller: motherController,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Mobile Number",

                controller: phoneController,

                keyboardType:
                    TextInputType.phone,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "Email Address",

                controller: emailController,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  // =========================================================
  // ADDRESS
  // =========================================================
Widget buildAddressSection() {

  return buildSectionCard(

    icon: Icons.location_on_outlined,

    title: "Address Details",

    child: Column(

      children: [

        ModernInput(

          label: "Address",

          controller: addressController,

          isMultiline: true,

          maxLines: 3,
        ),

        const SizedBox(height: 8),

        LocationSelector(

          initialCountry:
              selectedCountry,

          initialState:
              selectedState,

          initialCity:
              selectedCity,

          onChanged:
              (c, s, ci) {

            selectedCountry = c;

            selectedState = s;

            selectedCity = ci;
          },
        ),

        const SizedBox(height: 8),

        ModernInput(

          label: "Pincode",

          controller: pincodeController,

          keyboardType:
              TextInputType.number,
        ),
      ],
    ),
  );
}

  // =========================================================
  // COURSE
  // =========================================================

Widget buildCourseSection() {

  return buildSectionCard(

    icon: Icons.school_outlined,

    title: "Course Details",

    child: Column(

      children: [

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Class / Grade",

                isDropdown: true,

                value: selectedClass,

                isRequired: true,

                items: classes.map((e) {

                  return DropdownMenuItem(

                    value: e['id'],

                    child: Text(e['name']),
                  );

                }).toList(),

                onChanged: (val) {

                  setState(() {

                    selectedClass = val;
                  });
                },
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "Academic Year",

                controller: yearController,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(

          children: [

            Expanded(

              child: ModernInput(

                label: "Preferred Campus",

                controller: campusController,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(

              child: ModernInput(

                label: "How did you hear about us?",

                isDropdown: true,

                value: heardFromValue,

                items: heardFromOptions
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      ),
                    )
                    .toList(),

                onChanged: (value) {
                  setState(() {
                    heardFromValue = value as String?;
                    hdyhauController.text = heardFromValue ?? '';
                  });
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  // =========================================================
  // ADDITIONAL
  // =========================================================

Widget buildAdditionalSection() {

  return buildSectionCard(

    icon: Icons.chat_bubble_outline,

    title: "Additional Information",

    child: ModernInput(

      label: "Questions / Queries",

      controller: questionController,

      isMultiline: true,

      maxLines: 5,
    ),
  );
}

  // =========================================================
  // BUTTONS
  // =========================================================

  Widget buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style:
                OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 18,
              ),

              side: BorderSide(
                color:
                    Colors.grey.shade300,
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
              clearForm();
            },

            child: const Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,

              children: [
                Icon(
                  Icons.refresh_rounded,
                  color:
                      primaryColor,
                ),

                SizedBox(width: 10),

                Text(
                  "Reset Form",

                  style: TextStyle(
                    color:
                        primaryColor,

                    fontWeight:
                        FontWeight
                            .w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          flex: 2,

          child: ElevatedButton(
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  primaryColor,

              padding:
                  const EdgeInsets.symmetric(
                vertical: 18,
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

            onPressed:
                isSubmitting
                    ? null
                    : () async {
setState(() {
  isSubmitting = true;
});

try {

  await ApiService.createAdmissionEnquiry(

    studentName:
        nameController.text.trim(),

    dateOfBirth:
        dobController.text.trim(),

    gender: gender ?? "",

    nationality:
        nationalityController.text.trim(),

    currentInstitution:
        schoolController.text.trim(),

    fatherName:
        fatherController.text.trim(),

    motherName:
        motherController.text.trim(),

    mobile:
        phoneController.text.trim(),

    email:
        emailController.text.trim(),

    schoolId: widget.schoolId ?? 0,

    address:
        addressController.text.trim(),

    countryId:
        selectedCountry ?? 0,

    stateId:
        selectedState ?? 0,

    cityId:
        selectedCity ?? 0,

    addressPincode:
        pincodeController.text.trim(),

    courseApplying:
        selectedClass.toString(),

    academicYear:
        yearController.text.trim(),

    preferredCampus:
        campusController.text.trim(),

    heardFrom:
        hdyhauController.text.trim(),

    specialRequirements: "",

    questions:
        questionController.text.trim(),
  );


  ScaffoldMessenger.of(context)
      .showSnackBar(

    const SnackBar(

      backgroundColor:
          Colors.green,

      content: Text(
        "Enquiry Submitted Successfully",
      ),
    ),
  );

  clearForm();

  /// REDIRECT TO LIST
  widget.navigateToPage(
    "admission_enquiries",
  );

} catch (e) {

  ScaffoldMessenger.of(context)
      .showSnackBar(

    SnackBar(

      backgroundColor:
          Colors.red,

      content: Text(
        "Error: $e",
      ),
    ),
  );

} finally {

  if (mounted) {

    setState(() {
      isSubmitting = false;
    });
  }
}
                      },

            child: isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,

                    child:
                        CircularProgressIndicator(
                      color:
                          Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,

                    children: [
                      Icon(
                        Icons.send_rounded,
                        color:
                            Colors.white,
                      ),

                      SizedBox(
                          width: 10),

                      Text(
                        "Submit Enquiry",

                        style: TextStyle(
                          color: Colors
                              .white,

                          fontWeight:
                              FontWeight
                                  .w700,

                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // COMMON CARD
  // =========================================================

  Widget buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,

                decoration:
                    BoxDecoration(
                  color: Color.fromARGB(255, 53, 53, 53)
                      .withOpacity(
                    0.08,
                  ),

                  shape:
                      BoxShape.circle,
                ),

                child: Icon(
                  icon,
                  color:Color.fromARGB(255, 53, 53, 53),
                ),
              ),

              const SizedBox(
                  width: 12),

              Text(
                title,

                style: const TextStyle(
                  color:Color.fromARGB(255, 53, 53, 53),

                  fontSize: 18,

                  fontWeight:
                      FontWeight
                          .w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          child,
        ],
      ),
    );
  }
  
  // =========================================================
  // CLEAR FORM
  // =========================================================

  void clearForm() {
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    addressController.clear();
    questionController.clear();
    dobController.clear();
    nationalityController.clear();
    schoolController.clear();
    fatherController.clear();
    motherController.clear();
    yearController.clear();
    campusController.clear();
    pincodeController.clear();
    hdyhauController.clear();

    setState(() {
      gender = null;
      heardFromValue = null;
      selectedCountry = null;
      selectedState = null;
      selectedCity = null;
      selectedClass = null;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    questionController.dispose();
    dobController.dispose();
    nationalityController.dispose();
    schoolController.dispose();
    fatherController.dispose();
    motherController.dispose();
    yearController.dispose();
    campusController.dispose();
    pincodeController.dispose();
    hdyhauController.dispose();

    super.dispose();
  }
}
