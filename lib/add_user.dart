import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/form_widget.dart';
import '../widgets/location_selector.dart';
import 'api_service.dart';

const primaryColor = Color(0xFF0D47A1);

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final aboutController = TextEditingController();

  final presentAddressController = TextEditingController();
  final presentLandmarkController = TextEditingController();
  final presentPincodeController = TextEditingController();

  final permanentAddressController = TextEditingController();
  final permanentLandmarkController = TextEditingController();
  final permanentPincodeController = TextEditingController();
  final designationController = TextEditingController();

  File? _image;
  final ImagePicker _picker = ImagePicker();
  List<dynamic> authGroups = [];
  int? selectedGroupId;

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;

  int? selectedPermanentCountry;
  int? selectedPermanentState;
  int? selectedPermanentCity;

  bool sameAddress = false;
  bool isLoading = false;

  bool usernameError = false;
  bool emailError = false;
  bool passwordError = false;
  bool confirmPasswordError = false;
  bool phoneError = false;
  bool designationError = false;

  bool firstNameError = false;
  bool lastNameError = false;

  List<dynamic> schools = [];
  int? selectedSchoolId;

  String? emailErrorText;
  String? confirmPasswordErrorText;
  String? phoneErrorText;
  String? designationErrorText;

  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  @override
void initState() {
  super.initState();
  loadAuthGroups();
  loadSchools();
}

Future<void> loadSchools() async {
  try {
    final data = await ApiService.getSchools();
    setState(() {
      schools = data;
    });
  } catch (e) {
    print("Error loading schools: $e");
  }
}

Future<void> loadAuthGroups() async {
  try {
    final data = await ApiService.getAuthGroups();
    setState(() {
      authGroups = data;
    });
  } catch (e) {
    print("Error loading groups: $e");
  }
}

Future<void> pickImage() async {
  final picked = await _picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 85,
  );

  if (picked != null) {
    setState(() {
      _image = File(picked.path);
    });
  }
}

Future<void> copyAddress() async {
  permanentAddressController.text = presentAddressController.text;
  permanentLandmarkController.text = presentLandmarkController.text;
  permanentPincodeController.text = presentPincodeController.text;

  selectedPermanentCountry = selectedCountry;
  selectedPermanentState = selectedState;
  selectedPermanentCity = selectedCity;

  setState(() {});
}

  Future<void> createUser() async {
    setState(() {
      usernameError = false;
      emailError = false;
      passwordError = false;
      confirmPasswordError = false;
      phoneError = false;
      designationError = false;
      emailErrorText = null;
      confirmPasswordErrorText = null;
      phoneErrorText = null;
      designationErrorText = null;
    });

    bool isValid = true;

    if (usernameController.text.isEmpty) {
      usernameError = true;
      isValid = false;
    }

    if (emailController.text.isEmpty) {
      emailError = true;
      emailErrorText = "Email required";
      isValid = false;
    } else if (!isValidEmail(emailController.text.trim())) {
      emailError = true;
      emailErrorText = "Enter valid email";
      isValid = false;
    }

    if (passwordController.text.isEmpty) {
      passwordError = true;
      isValid = false;
    }

    if (confirmPasswordController.text.isEmpty) {
      confirmPasswordError = true;
      confirmPasswordErrorText = "Confirm password required";
      isValid = false;
    } else if (confirmPasswordController.text != passwordController.text) {
      confirmPasswordError = true;
      confirmPasswordErrorText = "Passwords do not match";
      isValid = false;
    }

    if (phoneController.text.isNotEmpty && phoneController.text.length != 10) {
      phoneError = true;
      phoneErrorText = "Enter 10 digit phone";
      isValid = false;
    }

    if (firstNameController.text.isEmpty) {
      firstNameError = true;
      isValid = false;
    }

    if (lastNameController.text.isEmpty) {
      lastNameError = true;
      isValid = false;
    }

    setState(() {});
    if (!isValid) return;

    setState(() => isLoading = true);

    try {
      final userId = await ApiService.addUser({
        "username": usernameController.text,
        "password": passwordController.text,
        "email_id": emailController.text,
        "mobile": phoneController.text,
        "first_name": firstNameController.text,
        "last_name": lastNameController.text,
        "about": aboutController.text,
        "designationId": designationController.text,
        "user_type_id": selectedGroupId,
        "schoolId": selectedSchoolId,
        "presentAddress": presentAddressController.text,
        "presentLandmark": presentLandmarkController.text,
        "presentCity": selectedCity,
        "presentState": selectedState,
        "presentPincode": presentPincodeController.text,
        "permanentAddress": permanentAddressController.text,
        "permanentLandmark": permanentLandmarkController.text,
        "permanentCity": selectedPermanentCity,
        "permanentState": selectedPermanentState,
        "permanentPincode": permanentPincodeController.text,
      });

      if (_image != null) {
        await ApiService.uploadProfileImage(userId, _image!.path);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User created successfully")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to create user")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add User", style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            
            ProfileImagePicker(
              imageFile: _image,
              enabled: true,
              onPick: pickImage,
            ),

            const SizedBox(height: 20),

            AppSection(
              title: "Basic Info",
              children: [
                AppTextField(
                  label: "Email",
                  controller: emailController,
                  isRequired: true,
                  errorText: emailError ? emailErrorText : null,
                  onChanged: (value) {
                    setState(() {
                      if (value.isEmpty) {
                        emailError = true;
                        emailErrorText = "Email required";
                      } else if (!isValidEmail(value)) {
                        emailError = true;
                        emailErrorText = "Enter valid email";
                      } else {
                        emailError = false;
                        emailErrorText = null;
                      }
                    });
                  }
                ),

                AppTextField(
                  label: "First Name",
                  controller: firstNameController,
                  isRequired: true,
                  errorText: firstNameError ? "Required" : null,
                  onChanged: (value) {
                    setState(() {
                      if (value.trim().isEmpty) {
                        firstNameError = true;
                      } else {
                        firstNameError = false;
                      }
                    });
                  },
                ),

                AppTextField(
                  label: "Last Name",
                  isRequired: true,
                  controller: lastNameController,
                  errorText: lastNameError ? "Required" : null,
                  onChanged: (value) {
                    setState(() {
                      if (value.trim().isEmpty) {
                        lastNameError = true;
                      } else {
                        lastNameError = false;
                      }
                    });
                  },
                ),

                AppTextField(
                  label: "Phone",
                  controller: phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  errorText: phoneError ? phoneErrorText : null,
                  onChanged: (value) {
                    setState(() {
                      if (value.isNotEmpty && value.length != 10) {
                        phoneError = true;
                        phoneErrorText = "Enter 10 digit phone";
                      } else {
                        phoneError = false;
                        phoneErrorText = null;
                      }
                    });
                  },
                ),


              ],
            ),

            const SizedBox(height: 10),

            AppSection(
              title: "Present Address",
              children: [
                AppTextField(label: "Address", controller: presentAddressController),
                AppTextField(label: "Landmark", controller: presentLandmarkController),

                LocationSelector(
                  enabled: true,
                  initialCountry: selectedCountry ?? 105,
                  initialState: selectedState,
                  initialCity: selectedCity,
                  onChanged: (c, s, ci) {
                    selectedCountry = c;
                    selectedState = s;
                    selectedCity = ci;
                  },
                ),

                AppTextField(label: "Pincode", controller: presentPincodeController),
              ],
            ),

            const SizedBox(height: 10),

            // 🔁 SAME ADDRESS CHECKBOX
            Row(
              children: [
                Checkbox(
                  value: sameAddress,
                  onChanged: (value) async {
                  setState(() {
                    sameAddress = value!;
                  });

                  if (sameAddress) {
                    await copyAddress();
                    setState(() {});
                  }
                }
                ),
                const Text("Permanent address same as present"),
              ],
            ),

            AppSection(
            title: "Permanent Address",
            children: [
              AppTextField(
                label: "Address",
                controller: permanentAddressController,
                enabled: !sameAddress,
              ),
              AppTextField(
                label: "Landmark",
                controller: permanentLandmarkController,
                enabled: !sameAddress,
              ),

              LocationSelector(
                enabled: !sameAddress,
                initialCountry: selectedPermanentCountry ?? 105,
                initialState: selectedPermanentState,
                initialCity: selectedPermanentCity,
                onChanged: (c, s, ci) {
                  selectedPermanentCountry = c;
                  selectedPermanentState = s;
                  selectedPermanentCity = ci;
                },
              ),

              AppTextField(
                label: "Pincode",
                controller: permanentPincodeController,
                enabled: !sameAddress,
              ),
            ],
          ),

            const SizedBox(height: 20),

            AppSection(
              title: "Other Details",
              children: [
                AppTextField(
                  label: "Password",
                  controller: passwordController,
                  isRequired: true,
                  obscure: true,
                  errorText: passwordError ? "Required" : null,
                ),

                AppTextField(
                  label: "Confirm Password",
                  controller: confirmPasswordController,
                  isRequired: true,
                  obscure: true,
                  errorText: confirmPasswordError ? confirmPasswordErrorText : null,
                  onChanged: (value) {
                    setState(() {
                      if (value != passwordController.text) {
                        confirmPasswordError = true;
                        confirmPasswordErrorText = "Passwords do not match";
                      } else {
                        confirmPasswordError = false;
                        confirmPasswordErrorText = null;
                      }
                    });
                  }
                ),

                AppTextField(
                  label: "Username",
                  controller: usernameController,
                  isRequired: true,
                  errorText: usernameError ? "Required" : null,
                    onChanged: (_) {
                      setState(() => usernameError = false);
                    },
                ),

                AppDropdown(
                  label: "Select User Type",
                  value: selectedGroupId,
                  items: authGroups,
                  isRequired: true,
                  onChanged: (value) {
                    setState(() {
                      selectedGroupId = value;
                    });
                  },
                ),

                AppDropdown(
                  label: "Select School",
                  value: selectedSchoolId,
                  items: schools,
                  onChanged: (value) {
                    setState(() {
                      selectedSchoolId = value;
                    });
                  },
                ),

                AppTextField(
                  label: "Designation",
                  controller: designationController,
                ),

                AppTextField(
                  label: "About",
                  controller: aboutController,
                ),

              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : createUser,
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Create User", style: TextStyle(color: Colors.white)),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}