import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/location_selector.dart';
import 'package:my_app/src/widgets/modern_input.dart';

const primaryColor = Color(0xFF6A35FF);

class AddUserPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const AddUserPage({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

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
  List<dynamic> schools = [];

  int? selectedGroupId;
  int? selectedSchoolId;

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;

  int? selectedPermanentCountry;
  int? selectedPermanentState;
  int? selectedPermanentCity;

  bool sameAddress = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    loadAuthGroups();
    loadSchools();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    aboutController.dispose();

    presentAddressController.dispose();
    presentLandmarkController.dispose();
    presentPincodeController.dispose();

    permanentAddressController.dispose();
    permanentLandmarkController.dispose();
    permanentPincodeController.dispose();

    designationController.dispose();

    super.dispose();
  }

  Future<void> loadSchools() async {
    try {
      final data = await ApiService.getSchools();

      if (!mounted) return;

      setState(() {
        schools = data ?? [];
      });
    } catch (e) {
      debugPrint("School Error : $e");
    }
  }

  Future<void> loadAuthGroups() async {
    try {
      final data = await ApiService.getAuthGroups();

      if (!mounted) return;

      setState(() {
        authGroups = data ?? [];
      });
    } catch (e) {
      debugPrint("Group Error : $e");
    }
  }

  Future<void> pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (picked != null) {
        if (!mounted) return;

        setState(() {
          _image = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint("Image Error : $e");
    }
  }

  Future<void> copyAddress() async {
    permanentAddressController.text =
        presentAddressController.text;

    permanentLandmarkController.text =
        presentLandmarkController.text;

    permanentPincodeController.text =
        presentPincodeController.text;

    selectedPermanentCountry = selectedCountry;
    selectedPermanentState = selectedState;
    selectedPermanentCity = selectedCity;

    if (!mounted) return;

    setState(() {});
  }

  bool isValidEmail(String email) {
    final regex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    return regex.hasMatch(email);
  }

  Future<void> createUser() async {
    if (firstNameController.text.trim().isEmpty) {
      showMessage("First name required");
      return;
    }

    if (lastNameController.text.trim().isEmpty) {
      showMessage("Last name required");
      return;
    }

    if (usernameController.text.trim().isEmpty) {
      showMessage("Username required");
      return;
    }

    if (emailController.text.isEmpty ||
        !isValidEmail(emailController.text.trim())) {
      showMessage("Enter valid email");
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      showMessage("Password required");
      return;
    }

    if (passwordController.text !=
        confirmPasswordController.text) {
      showMessage("Passwords do not match");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final userId = await ApiService.addUser({
        "username": usernameController.text.trim(),
        "password": passwordController.text.trim(),
        "email_id": emailController.text.trim(),
        "mobile": phoneController.text.trim(),
        "first_name": firstNameController.text.trim(),
        "last_name": lastNameController.text.trim(),
        "about": aboutController.text.trim(),
        "designationId":
            designationController.text.trim(),
        "user_type_id": selectedGroupId,
        "schoolId": selectedSchoolId,
        "presentAddress":
            presentAddressController.text.trim(),
        "presentLandmark":
            presentLandmarkController.text.trim(),
        "presentCity": selectedCity,
        "presentState": selectedState,
        "presentPincode":
            presentPincodeController.text.trim(),
        "permanentAddress":
            permanentAddressController.text.trim(),
        "permanentLandmark":
            permanentLandmarkController.text.trim(),
        "permanentCity": selectedPermanentCity,
        "permanentState": selectedPermanentState,
        "permanentPincode":
            permanentPincodeController.text.trim(),
      });

      if (_image != null) {
        await ApiService.uploadProfileImage(
          userId,
          _image!.path,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "User created successfully",
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint("Create User Error : $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Failed : ${e.toString()}",
          ),
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: primaryColor,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          ...children,
        ],
      ),
    );
  }

  Widget twoFields({
    required Widget left,
    required Widget right,
  }) {
    return Row(
      children: [
        Expanded(child: left),

        const SizedBox(width: 14),

        Expanded(child: right),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,

      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              /// HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8B7CFF),
                      Color(0xFF6A35FF),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(30),
                ),

                child: Row(
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color:
                            Colors.white.withOpacity(.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),

                    const SizedBox(width: 14),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Add New User",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            "Create and manage user accounts easily",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// PROFILE
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(.04),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),

                child: Column(
                  children: [
                    GestureDetector(
                      onTap: pickImage,

                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor:
                                primaryColor
                                    .withOpacity(.10),
                            backgroundImage:
                                _image != null
                                    ? FileImage(_image!)
                                    : null,
                            child: _image == null
                                ? const Icon(
                                    Icons.person,
                                    size: 60,
                                    color:
                                        primaryColor,
                                  )
                                : null,
                          ),

                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding:
                                  const EdgeInsets.all(
                                      8),
                              decoration:
                                  const BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      "Upload Profile Photo",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// BASIC INFO
              buildSection(
                title: "Basic Information",
                icon: Icons.badge_outlined,

                children: [
                  twoFields(
                    left: ModernInput(
                      label: "First Name",
                      controller:
                          firstNameController,
                      isRequired: true,
                    ),

                    right: ModernInput(
                      label: "Last Name",
                      controller:
                          lastNameController,
                      isRequired: true,
                    ),
                  ),

                  const SizedBox(height: 16),

                  twoFields(
                    left: ModernInput(
                      label: "Email Address",
                      controller: emailController,
                      isRequired: true,
                      keyboardType:
                          TextInputType.emailAddress,
                      suffixIcon:
                          Icons.email_outlined,
                    ),

                    right: ModernInput(
                      label: "Phone Number",
                      controller: phoneController,
                      keyboardType:
                          TextInputType.phone,
                      suffixIcon:
                          Icons.phone_outlined,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ModernInput(
                    label: "Username",
                    controller:
                        usernameController,
                    isRequired: true,
                    suffixIcon:
                        Icons.person_outline,
                  ),
                ],
              ),

              /// PRESENT ADDRESS
              buildSection(
                title: "Present Address",
                icon:
                    Icons.location_on_outlined,

                children: [
                  ModernInput(
                    label: "Address",
                    controller:
                        presentAddressController,
                    isMultiline: true,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  twoFields(
                    left: ModernInput(
                      label: "Landmark",
                      controller:
                          presentLandmarkController,
                    ),

                    right: ModernInput(
                      label: "Pincode",
                      controller:
                          presentPincodeController,
                      keyboardType:
                          TextInputType.number,
                    ),
                  ),

                  const SizedBox(height: 16),

                  LocationSelector(
                    enabled: true,
                    initialCountry:
                        selectedCountry ?? 105,
                    initialState:
                        selectedState,
                    initialCity:
                        selectedCity,

                    onChanged: (c, s, ci) {
                      selectedCountry = c;
                      selectedState = s;
                      selectedCity = ci;
                    },
                  ),
                ],
              ),

              /// SAME ADDRESS
              Container(
                margin:
                    const EdgeInsets.only(bottom: 18),
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(20),
                ),

                child: CheckboxListTile(
                  value: sameAddress,
                  activeColor: primaryColor,

                  title: const Text(
                    "Permanent address same as present",
                  ),

                  onChanged: (value) async {
                    setState(() {
                      sameAddress = value ?? false;
                    });

                    if (sameAddress) {
                      await copyAddress();
                    }
                  },
                ),
              ),

              /// PERMANENT ADDRESS
              buildSection(
                title: "Permanent Address",
                icon: Icons.home_work_outlined,

                children: [
                  ModernInput(
                    label: "Address",
                    controller:
                        permanentAddressController,
                    isMultiline: true,
                    maxLines: 3,
                    readOnly: sameAddress,
                  ),

                  const SizedBox(height: 16),

                  twoFields(
                    left: ModernInput(
                      label: "Landmark",
                      controller:
                          permanentLandmarkController,
                      readOnly: sameAddress,
                    ),

                    right: ModernInput(
                      label: "Pincode",
                      controller:
                          permanentPincodeController,
                      keyboardType:
                          TextInputType.number,
                      readOnly: sameAddress,
                    ),
                  ),

                  const SizedBox(height: 16),

                  LocationSelector(
                    enabled: !sameAddress,
                    initialCountry:
                        selectedPermanentCountry ??
                            105,
                    initialState:
                        selectedPermanentState,
                    initialCity:
                        selectedPermanentCity,

                    onChanged: (c, s, ci) {
                      selectedPermanentCountry =
                          c;

                      selectedPermanentState =
                          s;

                      selectedPermanentCity =
                          ci;
                    },
                  ),
                ],
              ),

              /// OTHER DETAILS
              buildSection(
                title: "Other Details",
                icon:
                    Icons.settings_outlined,

                children: [
                  twoFields(
                    left: ModernInput(
                      label: "Password",
                      controller:
                          passwordController,
                      isRequired: true,
                      suffixIcon:
                          Icons.lock_outline,
                    ),

                    right: ModernInput(
                      label: "Confirm Password",
                      controller:
                          confirmPasswordController,
                      isRequired: true,
                      suffixIcon:
                          Icons.lock_reset_outlined,
                    ),
                  ),

                  const SizedBox(height: 16),

                  twoFields(
                    left: ModernInput(
                      label: "Designation",
                      controller:
                          designationController,
                      suffixIcon:
                          Icons.work_outline,
                    ),

                    right: ModernInput(
                      label: "About User",
                      controller:
                          aboutController,
                      suffixIcon:
                          Icons.info_outline,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ModernInput(
                    label: "User Type",
                    isDropdown: true,
                    value: selectedGroupId,

                    items:
                        authGroups
                            .map<
                                DropdownMenuItem<
                                    dynamic>>(
                      (e) {
                        return DropdownMenuItem<
                            dynamic>(
                          value: e['id'],
                          child: Text(
                            e['group_name']
                                    ?.toString() ??
                                'No Group',
                          ),
                        );
                      },
                    ).toList(),

                    onChanged: (value) {
                      setState(() {
                        selectedGroupId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  ModernInput(
                    label: "School",
                    isDropdown: true,
                    value: selectedSchoolId,

                    items:
                        schools
                            .map<
                                DropdownMenuItem<
                                    dynamic>>(
                      (e) {
                        return DropdownMenuItem<
                            dynamic>(
                          value: e['id'],
                          child: Text(
                            e['name']
                                    ?.toString() ??
                                'No School',
                          ),
                        );
                      },
                    ).toList(),

                    onChanged: (value) {
                      setState(() {
                        selectedSchoolId = value;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// BUTTONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      style:
                          OutlinedButton.styleFrom(
                        minimumSize:
                            const Size(0, 58),

                        side: const BorderSide(
                          color: primaryColor,
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  18),
                        ),
                      ),

                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    flex: 2,

                    child: ElevatedButton(
                      onPressed:
                          isLoading
                              ? null
                              : createUser,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            primaryColor,
                        minimumSize:
                            const Size(0, 58),
                        elevation: 0,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  18),
                        ),
                      ),

                      child:
                          isLoading
                              ? const SizedBox(
                                height: 22,
                                width: 22,
                                child:
                                    CircularProgressIndicator(
                                      color:
                                          Colors
                                              .white,
                                      strokeWidth:
                                          2.5,
                                    ),
                              )
                              : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment
                                        .center,
                                children: [
                                  Icon(
                                    Icons
                                        .arrow_forward,
                                    color:
                                        Colors
                                            .white,
                                  ),

                                  SizedBox(
                                    width: 10,
                                  ),

                                  Text(
                                    "Create User",
                                    style: TextStyle(
                                      color:
                                          Colors
                                              .white,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      fontSize:
                                          16,
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}