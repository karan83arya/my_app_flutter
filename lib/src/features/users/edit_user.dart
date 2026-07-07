import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/form_widget.dart';
import 'package:my_app/src/widgets/location_selector.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF0D47A1);

class EditUserPage extends StatefulWidget {

  final Map user;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const EditUserPage({

    super.key,

    required this.user,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  final phoneController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final aboutController = TextEditingController();
  final designationController = TextEditingController();

  final presentAddressController = TextEditingController();
  final presentLandmarkController = TextEditingController();
  final presentPincodeController = TextEditingController();

  final permanentAddressController = TextEditingController();
  final permanentLandmarkController = TextEditingController();
  final permanentPincodeController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  int? selectedGroupId;
  List<dynamic> authGroups = [];

  File? _image;          // new selected image
  String? imageUrl;      // existing image from backend

  final ImagePicker _picker = ImagePicker();
  

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;

  int? selectedPermanentCountry;
  int? selectedPermanentState;
  int? selectedPermanentCity;

  bool sameAddress = false;
  bool isEditing = false;
  bool isLoading = true;

  late String username;
  late String email;
  late int userId;


  @override
  void initState() {
    super.initState();
    userId = widget.user['id']; // only ID from list
    loadAuthGroups();
    _fetchFull(); // EVERYTHING else comes from backend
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

  Future<void> _fetchFull() async {
    try {
      final res = await ApiService.getUserById(userId);
      setState(() {
        username = res['username'] ?? '';
        email = res['emailId'] ?? '';
        usernameController.text = res['username'] ?? '';
        emailController.text = res['emailId'] ?? '';
        phoneController.text = res['mobile']?.toString() ?? '';
        firstNameController.text = res['firstName'] ?? '';
        lastNameController.text = res['lastName'] ?? '';
        aboutController.text = res['about'] ?? '';
        designationController.text = res['designationId']?.toString() ?? '';
        presentAddressController.text = res['presentAddress'] ?? '';
        presentLandmarkController.text = res['presentLandmark'] ?? '';
        selectedState = res["presentState"];
        selectedCity = res["presentCity"];
        presentPincodeController.text = res['presentPincode'] ?? '';
        permanentAddressController.text = res['permanentAddress'] ?? '';
        permanentLandmarkController.text = res['permanentLandmark'] ?? '';
        selectedPermanentState = res["permanentState"];
        selectedPermanentCity = res["permanentCity"];
        permanentPincodeController.text = res['permanentPincode'] ?? '';
        selectedCountry = 105;
        selectedPermanentCountry = 105;
        isLoading = false;
        imageUrl = res['profileImage'];
        selectedGroupId = int.tryParse(res['userType']?.toString() ?? '');
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void copyAddress() {
    permanentAddressController.text = presentAddressController.text;
    permanentLandmarkController.text = presentLandmarkController.text;
    permanentPincodeController.text = presentPincodeController.text;

    selectedPermanentCountry = selectedCountry;
    selectedPermanentState = selectedState;
    selectedPermanentCity = selectedCity;

    setState(() {});
  }

Future<void> _save() async {
  try {
    await ApiService.updateUser(userId, {
      'username': usernameController.text,
      'emailId': emailController.text,
      'mobile': phoneController.text,
      'firstName': firstNameController.text,
      'lastName': lastNameController.text,
      'about': aboutController.text,
      'designationId': designationController.text,
      'presentAddress': presentAddressController.text,
      'presentLandmark': presentLandmarkController.text,
      'presentCity': selectedCity,
      'presentState': selectedState,
      'presentPincode': presentPincodeController.text,
      'permanentAddress': permanentAddressController.text,
      'permanentLandmark': permanentLandmarkController.text,
      'permanentCity': selectedPermanentCity,
      'permanentState': selectedPermanentState,
      'permanentPincode': permanentPincodeController.text,
      'userTypeId': selectedGroupId,
    });

    if (_image != null) {
      await ApiService.uploadProfileImage(userId, _image!.path);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User updated successfully')),
    );

    Navigator.pop(context, true);

  } catch (e) {
    print("SAVE ERROR: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Update failed')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return AppLayout(
        menus: widget.menus,
        isLoadingMenus: widget.isLoadingMenus,
        photoUrl: widget.photoUrl,
        userId: widget.userId,
        navigateToPage: widget.navigateToPage,
        refreshPhoto: widget.refreshPhoto,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return AppLayout(
      menus: widget.menus,    
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            ProfileImagePicker(
              imageFile: _image,
              imageUrl: imageUrl,
              enabled: isEditing,
              onPick: pickImage,
            ),

            const SizedBox(height: 20),

            AppSection(
              title: "Basic Info",
              children: [

                AppTextField(label: "Username",controller: usernameController,readOnly: true,),
                AppTextField(label: "Email",controller: emailController,readOnly: true,),
                AppTextField(label: "First Name", controller: firstNameController, enabled: isEditing),
                AppTextField(label: "Last Name", controller: lastNameController, enabled: isEditing),
                AppTextField(label: "Phone", controller: phoneController, enabled: isEditing),
                AppTextField(label: "Designation", controller: designationController, enabled: isEditing),
                AppDropdown(
                  label: "User Type",
                  value: selectedGroupId,
                  items: authGroups,
                  enabled: isEditing,
                  onChanged: (value) {
                    setState(() {
                      selectedGroupId = value;
                    });
                  },
                ),
                AppTextField(label: "About", controller: aboutController, enabled: isEditing),
              ],
            ),

            AppSection(
              title: "Present Address",
              children: [
                AppTextField(label: "Address", controller: presentAddressController, enabled: isEditing),
                AppTextField(label: "Landmark", controller: presentLandmarkController, enabled: isEditing),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: LocationSelector(
                    enabled: isEditing,
                    initialCountry: selectedCountry ?? 105,
                    initialState: selectedState,
                    initialCity: selectedCity,
                    onChanged: (c, s, ci) {
                      selectedCountry = c;
                      selectedState = s;
                      selectedCity = ci;
                    },
                  ),
                ),
                AppTextField(label: "Pincode", controller: presentPincodeController, enabled: isEditing),
              ],
            ),

            Row(
              children: [
                Checkbox(
                  value: sameAddress,
                  onChanged: isEditing
                      ? (v) {
                          setState(() {
                            sameAddress = v!;
                            if (sameAddress) copyAddress();
                          });
                        }
                      : null,
                ),
                const Text("Permanent address same as present"),
              ],
            ),

            AppSection(
              title: "Permanent Address",
              children: [
                AppTextField(label: "Address", controller: permanentAddressController, enabled: isEditing && !sameAddress),
                AppTextField(label: "Landmark", controller: permanentLandmarkController, enabled: isEditing && !sameAddress),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child :LocationSelector(
                    enabled: isEditing && !sameAddress,
                    initialCountry: selectedPermanentCountry ?? 105,
                    initialState: selectedPermanentState,
                    initialCity: selectedPermanentCity,
                    onChanged: (c, s, ci) {
                      selectedPermanentCountry = c;
                      selectedPermanentState = s;
                      selectedPermanentCity = ci;
                    },
                  ),
                ),
                AppTextField(label: "Pincode", controller: permanentPincodeController, enabled: isEditing && !sameAddress),
              ],
            ),

            if (isEditing)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                  child: const Text("Save Changes", style: TextStyle(color: Colors.white)),
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
