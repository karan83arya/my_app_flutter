import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:my_app/src/core/api/api_service.dart';

const primaryColor = Color(0xFF0D47A1);

class ProfilePage extends StatefulWidget {
  final int userId;

  const ProfilePage({
    super.key,
    required this.userId,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final phoneController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final aboutController = TextEditingController();
  final addressController = TextEditingController();
  final presentAddressController = TextEditingController();
  final presentLandmarkController = TextEditingController();
  final presentCityController = TextEditingController();
  final presentStateController = TextEditingController();
  final presentPincodeController = TextEditingController();

  final permanentAddressController = TextEditingController();
  final permanentLandmarkController = TextEditingController();
  final permanentCityController = TextEditingController();
  final permanentStateController = TextEditingController();
  final permanentPincodeController = TextEditingController();
  final designationController = TextEditingController();

  String? photoUrl;

  List countries = [];
  List presentStates = [];
  List permanentStates = [];
  List presentCities = [];
  List permanentCities = [];

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;

  int? selectedPermanentCountry;
  int? selectedPermanentState;
  int? selectedPermanentCity;

  bool sameAddress = false;
  File? _image;
  final ImagePicker _picker = ImagePicker();

  bool isEditing = false;
  bool isLoading = true;

  String username = "";
  String email = "";

  // FIX: use a timestamp key to force image reload every time
  String _photoTimestamp = DateTime.now().millisecondsSinceEpoch.toString();

  bool phoneError = false;
  String? phoneErrorText;



  @override
  void initState() {
    super.initState();
    fetchUser();
    loadCountries();
  }


  Future<void> loadCountries() async {
    countries = await ApiService.getCountries();
    setState(() {});
  }

Future<void> loadPresentStates(int countryId) async {
  presentStates = await ApiService.getStates(countryId);
  setState(() {});
}

Future<void> loadPermanentStates(int countryId) async {
  permanentStates = await ApiService.getStates(countryId);
  setState(() {});
}

Future<void> loadPresentCities(int stateId) async {
  presentCities = await ApiService.getCities(stateId);
  setState(() {});
}

Future<void> loadPermanentCities(int stateId) async {
  permanentCities = await ApiService.getCities(stateId);
  setState(() {});
}

Future<void> fetchUser() async {
  try {
    final res = await ApiService.getUserById(widget.userId);

    username = res["username"] ?? "";
    email = res["emailId"] ?? "";

    phoneController.text = res["mobile"]?.toString() ?? "";
    designationController.text = res["designationId"]?.toString() ?? "";
    firstNameController.text = res["firstName"] ?? "";
    lastNameController.text = res["lastName"] ?? "";
    aboutController.text = res["about"] ?? "";

    presentAddressController.text = res["presentAddress"] ?? "";
    presentLandmarkController.text = res["presentLandmark"] ?? "";
    presentPincodeController.text = res["presentPincode"] ?? "";

    permanentAddressController.text = res["permanentAddress"] ?? "";
    permanentLandmarkController.text = res["permanentLandmark"] ?? "";
    permanentPincodeController.text = res["permanentPincode"] ?? "";

    // 🔥 FIX COUNTRY
    selectedCountry = 105;
    selectedPermanentCountry = 105;

    // 🔥 LOAD STATES FIRST
    await loadPresentStates(105);
    await loadPermanentStates(105);

    // 🔥 NOW set selected values (IMPORTANT)
    selectedState = res["presentState"];
    selectedCity = res["presentCity"];

    selectedPermanentState = res["permanentState"];
    selectedPermanentCity = res["permanentCity"];

    // 🔥 THEN load cities
    if (selectedState != null) {
      await loadPresentCities(selectedState!);
    }

    if (selectedPermanentState != null) {
      await loadPermanentCities(selectedPermanentState!);
    }

    setState(() {
      photoUrl = res['profileImage'];
      isLoading = false;
    });

  } catch (e) {
    print("ERROR: $e");
    setState(() {
      isLoading = false;
    });
  }
}

  Future<void> pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85, // FIX: compress image to avoid invalid data issues
    );

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    aboutController.dispose();
    designationController.dispose();
    addressController.dispose();
    presentAddressController.dispose();
    presentLandmarkController.dispose();
    presentCityController.dispose();
    presentStateController.dispose();
    presentPincodeController.dispose();
    permanentAddressController.dispose();
    permanentLandmarkController.dispose();
    permanentCityController.dispose();
    permanentStateController.dispose();
    permanentPincodeController.dispose();
    super.dispose();
  }

  void copyAddress() {
    permanentAddressController.text = presentAddressController.text;
    permanentLandmarkController.text = presentLandmarkController.text;
    permanentCityController.text = presentCityController.text;
    permanentStateController.text = presentStateController.text;
    permanentPincodeController.text = presentPincodeController.text;
  }

Widget buildField(String label, TextEditingController controller,
    {bool enabled = true}) {
  bool isPhone = label == "Phone";
  bool isFieldEnabled = enabled && isEditing;

  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: TextField(
      controller: controller,
      enabled: isFieldEnabled,
      keyboardType: isPhone ? TextInputType.number : TextInputType.text,
      inputFormatters: isPhone
          ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ]
          : [],
      style: TextStyle(
        color: isFieldEnabled ? Colors.black : Colors.black54,
      ),
      decoration: InputDecoration(
        labelText: label,

        // 👇 THIS is what you were missing
        labelStyle: TextStyle(
          color: isFieldEnabled ? Colors.black : Colors.black45,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),

        // 👇 Disabled border styling
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isFieldEnabled ? Colors.grey : Colors.grey.shade400,
          ),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade400,
          ),
        ),

        filled: true,
        fillColor: isFieldEnabled
            ? Colors.white
            : Colors.grey.shade200.withOpacity(0.7),

        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    ),
  );
}

Widget buildDropdown({
  required String label,
  required int? value,
  required List items,
  required Function(int?) onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: DropdownButtonFormField<int>(
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(
  labelText: label,

  labelStyle: TextStyle(
    color: isEditing ? Colors.black : Colors.black45,
  ),

  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
  ),

  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(
      color: isEditing ? Colors.grey : Colors.grey.shade400,
    ),
  ),

  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(
      color: Colors.grey.shade400,
    ),
  ),

  filled: true,
  fillColor:
      isEditing ? Colors.white : Colors.grey.shade200.withOpacity(0.7),
),
      items: items.map<DropdownMenuItem<int>>((item) {
        return DropdownMenuItem(
          value: item['id'],
          child: Text(
            item['name'],
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isEditing ? Colors.black : Colors.black54,
            ),
          ),
        );
      }).toList(),
      onChanged: isEditing ? onChanged : null,
      icon: Icon(
        Icons.arrow_drop_down,
        color: isEditing ? Colors.black : Colors.grey,
      ),
    ),
  );
}

Widget buildProfileImage() {
  Widget imageWidget;

  if (_image != null) {
    imageWidget = Image.file(_image!, fit: BoxFit.cover);
  } else if (photoUrl != null && photoUrl!.isNotEmpty) {
    imageWidget = Image.network(
      photoUrl!,
      fit: BoxFit.cover,
      key: ValueKey(photoUrl),
      headers: const {
        "Accept": "image/jpeg, image/png, image/*",
      },
      errorBuilder: (_, error, __) {
        print("Profile image error: $error");
        return const Icon(Icons.person, size: 40);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      },
    );
  } else {
    imageWidget = const Icon(Icons.person, size: 40);
  }

  return Stack(
    children: [
      CircleAvatar(
        radius: 50,
        backgroundColor: primaryColor.withOpacity(0.2),
        child: ClipOval(
          child: SizedBox(width: 100, height: 100, child: imageWidget),
        ),
      ),
      Positioned(
        bottom: 0,
        right: 0,
        child: GestureDetector(
          onTap: isEditing ? pickImage : null,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
          ),
        ),
      ),
    ],
  );
}

  Future<void> handleSave() async {
    bool isValid = true;

    if (phoneController.text.isNotEmpty && phoneController.text.length != 10) {
      phoneError = true;
      phoneErrorText = "Enter 10 digit phone number";
      isValid = false;
    }

    setState(() {});
    if (!isValid) return;

    try {
      await ApiService.updateUser(widget.userId, {
        "username": username,
        "emailId": email,
        "mobile": phoneController.text,
        "firstName": firstNameController.text,
        "lastName": lastNameController.text,
        "about": aboutController.text,
        "designationId": designationController.text,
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
        await ApiService.uploadProfileImage(widget.userId, _image!.path);

        setState(() {
          _image = null;
          // FIX: refresh timestamp so the network image reloads fresh
          _photoTimestamp = DateTime.now().millisecondsSinceEpoch.toString();
        });

        // FIX: small delay to let backend finish writing the file before fetching
        await Future.delayed(const Duration(milliseconds: 500));

        await fetchUser(); 
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );

      await fetchUser();
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildProfileImage(),
            const SizedBox(height: 20),

            TextField(
              enabled: false,
              controller: TextEditingController(text: username),
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              enabled: false,
              controller: TextEditingController(text: email),
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            buildField("First Name", firstNameController),
            buildField("Last Name", lastNameController),
            buildField("Phone", phoneController),
            buildField("About", aboutController),
            buildField("Designation ID", designationController),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Present Address",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            buildField("Address", presentAddressController),
            buildField("Landmark", presentLandmarkController),


buildDropdown(
  label: "City",
  value: selectedCity,
  items: presentCities,
  onChanged: (value) {
    setState(() {
      selectedCity = value;
    });
  },
),

buildDropdown(
  label: "State",
  value: selectedState,
  items: presentStates,
  onChanged: (value) {
    setState(() {
      selectedState = value;
    });
    loadPresentCities(value!); // ✅ FIXED
  },
),

buildDropdown(
  label: "Country",
  value: selectedCountry,
  items: countries,
  onChanged: (value) {
    setState(() {
      selectedCountry = value;
      loadPresentStates(value!);
    });
  },
),

            

            buildField("Pincode", presentPincodeController),

            const SizedBox(height: 20),

            Row(
              children: [
                Checkbox(
                  value: sameAddress,
                  onChanged: (value) {
                    setState(() {
                      sameAddress = value!;
                      if (sameAddress) {
                        copyAddress();

                        // also copy dropdown values
                        selectedPermanentCountry = selectedCountry;
                        selectedPermanentState = selectedState;
                        selectedPermanentCity = selectedCity;
                      }
                    });
                  },
                ),
                const Text("Permanent address same as present"),
              ],
            ),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Permanent Address",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),

            buildField(
              "Address",
              permanentAddressController,
              enabled: !sameAddress,
            ),

            buildField(
              "Landmark",
              permanentLandmarkController,
              enabled: !sameAddress,
            ),

buildDropdown(
  label: "Country",
  value: selectedPermanentCountry,
  items: countries,
  onChanged: (value) {
    setState(() {
      selectedPermanentCountry = value;
    });
    loadPermanentStates(value!);
  },
),

buildDropdown(
  label: "State",
  value: selectedPermanentState,
  items: permanentStates,
  onChanged: (value) {
    setState(() {
      selectedPermanentState = value;
    });
    loadPermanentCities(value!); // ✅ FIXED
  },
),

buildDropdown(
  label: "City",
  value: selectedPermanentCity,
  items: permanentCities, // ✅ FIXED
  onChanged: (value) {
    setState(() {
      selectedPermanentCity = value;
    });
  },
),

            const SizedBox(height: 5),

            buildField(
              "Pincode",
              permanentPincodeController,
              enabled: !sameAddress,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                if (isEditing) {
                  await handleSave();
                }
                setState(() {
                  isEditing = !isEditing;
                });
              },
              child: Text(isEditing ? "Save" : "Edit Profile"),
            ),
          ],
        ),
      ),
    );
  }
}
