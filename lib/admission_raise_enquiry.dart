import 'package:flutter/material.dart';
import 'api_service.dart';
import '../widgets/form_widget.dart';
import '../widgets/location_selector.dart';

class RaiseEnquiryPage extends StatefulWidget {
  const RaiseEnquiryPage({super.key});

  @override
  State<RaiseEnquiryPage> createState() => _RaiseEnquiryPageState();
}

class _RaiseEnquiryPageState extends State<RaiseEnquiryPage> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final questionController = TextEditingController();
  final dobController = TextEditingController();
  final nationalityController = TextEditingController();
  final schoolController = TextEditingController();
  final fatherController = TextEditingController();
  final motherController = TextEditingController();
  final yearController = TextEditingController();
  final campusController = TextEditingController();
  final pincodeController = TextEditingController();
  final hdyhauController = TextEditingController();

  String? gender;
  List classes = [];

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;
  int? selectedClass;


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


  // ============================
  // 🔹 DATE
  // ============================
  Future<void> _selectDate(BuildContext context) async {
  DateTime now = DateTime.now();

  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: DateTime(now.year - 10),
    firstDate: DateTime(1950),
    lastDate: now,
  );

  if (picked != null) {
    setState(() {
      dobController.text =
          "${picked.day.toString().padLeft(2, '0')}-"
          "${picked.month.toString().padLeft(2, '0')}-"
          "${picked.year}";
    });
  }
}

  // ============================
  // 🔹 BUILD
  // ============================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Add Student Enquiry"),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔹 Student Details
             AppSection(
              title: "Student Details",
              children: [
                AppTextField(
                  label: "Student Name",
                  controller: nameController,
                  isRequired: true,
                ),

                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: AbsorbPointer(
                    child: AppTextField(
                      label: "Date of Birth",
                      controller: dobController,
                      isRequired: true,
                    ),
                  ),
                ),

                DropdownButtonFormField<String>(
                  value: gender,
                  decoration: InputDecoration(
                    labelText: "Gender",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: ["Male", "Female"]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => gender = val),
                ),

                const SizedBox(height: 15),

                AppTextField(label: "Nationality", controller: nationalityController),
                AppTextField(label: "Current School/College", controller: schoolController),
              ],
             ),

              // 🔹 Parent Details
              AppSection(
                title: "Parent Details",
                children: [
                  AppTextField(label: "Father's Name", controller: fatherController),
                  AppTextField(label: "Mother's Name", controller: motherController),
                  AppTextField(label: "Mobile Number", controller: phoneController),
                  AppTextField(label: "Email Address", controller: emailController),
                ],
              ),

              // 🔹 Address Details
              AppSection(
                title: "Address Details",
                children: [
                  AppTextField(
                    label: "Address",
                    controller: addressController,
                  ),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: LocationSelector(
                      initialCountry: selectedCountry,
                      initialState: selectedState,
                      initialCity: selectedCity,
                      onChanged: (c, s, ci) {
                        selectedCountry = c;
                        selectedState = s;
                        selectedCity = ci;
                      },
                    ),
                  ),

                  AppTextField(
                    label: "Pincode",
                    controller: pincodeController,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),

              // 🔹 Course Details
              AppSection(
                title: "Course Details",
                children: [
                  AppDropdown(
                    label: "Class",
                    value: selectedClass,
                    items: classes,
                    onChanged: (val) {
                      setState(() {
                        selectedClass = val;
                      });
                    },
                    isRequired: true,
                  ),

                  AppTextField(label: "Academic Year", controller: yearController),
                  AppTextField(label: "Preferred Campus", controller: campusController),
                  AppTextField(label: "How did you hear about us?", controller: hdyhauController),
                ],
              ),

              // 🔹 Additional Info
              AppSection(
                title: "Additional Information",
                children: [
                  AppTextField(
                    label: "Questions / Queries",
                    controller: questionController,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔹 Submit
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                onPressed: () async {

                // 🔥 VALIDATION

                  if (nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Student name required")),
                    );
                    return;
                  }

                  if (gender == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Select gender")),
                    );
                    return;
                  }

                  if (selectedClass == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Select class")),
                    );
                    return;
                  }

                  if (selectedCountry == null ||
                      selectedState == null ||
                      selectedCity == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Complete address selection")),
                    );
                    return;
                  }

                  try {
                    await ApiService.createAdmissionEnquiry(
                      studentName: nameController.text,
                      dateOfBirth: dobController.text,
                      gender: gender!,
                      nationality: nationalityController.text,
                      currentInstitution: schoolController.text,

                      fatherName: fatherController.text,
                      motherName: motherController.text,
                      mobile: phoneController.text,
                      email: emailController.text,

                      schoolId: selectedClass!,
                      address: addressController.text,
                      countryId: selectedCountry!,
                      stateId: selectedState!,
                      cityId: selectedCity!,
                      addressPincode: pincodeController.text,

                      courseApplying: "N/A",
                      academicYear: yearController.text,
                      preferredCampus: campusController.text,
                      heardFrom: hdyhauController.text,

                      specialRequirements: null,
                      questions: questionController.text,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enquiry Submitted")),
                    );

                    Navigator.pop(context);

                  } catch (e) {
                    print("❌ Submit Error: $e");
                  }
                },
                  child: const Text(
                    "Submit Enquiry",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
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