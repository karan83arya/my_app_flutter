import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';

const primaryColor = Color(0xFF0D47A1);

class RaiseTicketPage extends StatefulWidget {

  final int userId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userIdValue;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const RaiseTicketPage({

    super.key,

    required this.userId,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userIdValue,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<RaiseTicketPage> createState() => _RaiseTicketPageState();
}

class _RaiseTicketPageState extends State<RaiseTicketPage> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedPriority = "Medium";
  String? selectedCategory;
  String? selectedCommunicationMethod;

  bool isLoading = false;

  File? selectedImage; // ✅ moved inside state

  final List<String> categories = [
    "Academic Issue",
    "Fee Payment Issue",
    "Login Problem",
    "Exam/Result Query",
    "Technical Support",
  ];
    final List<String> communicationMethods = [
    "Direct Call",
    "Live Chat",
    "Email",
    "Online Meeting",
    "WhatsApp",
  ];

Future<void> submitTicket() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => isLoading = true);

  try {
    // ✅ Step 1: Create ticket FIRST
    final ticketId = await ApiService.createTicket(
      userId: widget.userId,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      category: selectedCategory!,
      communication_method: selectedCommunicationMethod,
      priority: selectedPriority,
    );

    // ✅ Step 2: Upload image AFTER ticket is created
    if (selectedImage != null) {
      await ApiService.uploadTicketImage(
        ticketId,
        selectedImage!.path,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Ticket submitted successfully")),
    );

    Navigator.pop(context, true);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Failed to submit ticket")),
    );
  }

  setState(() => isLoading = false);
}

  Widget buildField(String label, TextEditingController controller,
      {bool required = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        controller: controller,
        maxLines: maxLines,
        validator: required
            ? (value) =>
                value == null || value.trim().isEmpty ? "Required" : null
            : null,
        decoration: InputDecoration(
          alignLabelWithHint: true,
          label: RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(
  color: Colors.black54,
  fontSize: 15,
  fontWeight: FontWeight.w500,
),
              children: required
                  ? const [
                      TextSpan(
                        text: " *",
                        style: TextStyle(color: Colors.red),
                      ),
                    ]
                  : [],
            ),
          ),
border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

enabledBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

focusedBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: BorderSide(
    color: primaryColor,
    width: 1.8,
  ),
),

errorBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: BorderSide(
    color: Colors.red,
    width: 1.5,
  ),
),

focusedErrorBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: BorderSide(
    color: Colors.red,
    width: 1.8,
  ),
),

filled: true,
fillColor: const Color(0xFFF7F9FC),

contentPadding: const EdgeInsets.symmetric(
  horizontal: 16,
  vertical: 20,
),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus:widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userIdValue,
      navigateToPage:widget.navigateToPage,
      refreshPhoto:widget.refreshPhoto,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6EA8FF),
              Color(0xFF4596F5),
            ],
          ),
        ),

        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: 24,
          ),

        child: Form(
          key: _formKey,
          child: Column(
            children: [

              SupportHeader(
                topLabel: "Support Center",
                title: "Raise a Ticket",
                subtitle: "Let us know your issue and\nour team will assist you.",
                imagePath: "assets/images/support_bg.png",
                gradientColors: const [
                  Color(0xFF0F82FF),
                  Color(0xFF56CCF2),
                ],
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),

                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.96),
                  borderRadius: BorderRadius.circular(30),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    buildField("Title", titleController, required: true),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: "Category *",

                        filled: true,
                        fillColor: const Color(0xFFF7F9FC),

                        contentPadding: const EdgeInsets.symmetric(                     
                          horizontal: 16,
                          vertical: 20,
                        ),
                      border: OutlineInputBorder(                     
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: Color(0xFFD9E2F2),
                          width: 1.4,
                        ),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: Color(0xFFD9E2F2),
                          width: 1.4,
                        ),
                      ),

                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: primaryColor,
                          width: 1.8,
                        ),
                      ),
                      ),
                items: categories
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedCategory = value);
                },
                validator: (value) =>
                    value == null ? "Select category" : null,
              ),

              const SizedBox(height: 14),

              buildField("Description", descriptionController,
                  required: true, maxLines: 4),

              DropdownButtonFormField<String>(
                initialValue: selectedCommunicationMethod,
decoration: InputDecoration(
  labelText: "Preferred Communication Method",

  filled: true,
  fillColor: const Color(0xFFF7F9FC),

  contentPadding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 20,
  ),

border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

enabledBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

focusedBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: primaryColor,
    width: 1.8,
  ),
),
),
                items: communicationMethods
                    .map((method) => DropdownMenuItem(
                          value: method,
                          child: Text(method),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedCommunicationMethod = value);
                },
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                initialValue: selectedPriority,
decoration: InputDecoration(
  labelText: "Priority",


  filled: true,
  fillColor: const Color(0xFFF7F9FC),

  contentPadding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 20,
  ),
border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

enabledBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: Color(0xFFD9E2F2),
    width: 1.4,
  ),
),

focusedBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(20),
  borderSide: const BorderSide(
    color: primaryColor,
    width: 1.8,
  ),
),
),
                items: ["Low", "Medium", "High"]
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(p),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedPriority = value!);
                },
              ),

              const SizedBox(height: 15),

GestureDetector(
  onTap: pickImage,

  child: Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),

    decoration: BoxDecoration(
      color: const Color(0xFFF5F6FF),
      borderRadius: BorderRadius.circular(20),

      border: Border.all(
        color: const Color(0xFFD6DBFF),
        width: 1.5,
      ),
    ),

    child: Column(
      children: const [

        Icon(
          Icons.cloud_upload_outlined,
          color: primaryColor,
          size: 34,
        ),

        SizedBox(height: 12),

        Text(
          "Upload Screenshot (optional)",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
        ),

        SizedBox(height: 6),

        Text(
          "JPG, PNG up to 5MB",
          style: TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
      ],
    ),
  ),
),

              // ✅ SAFE preview
if (selectedImage != null) ...[
  const SizedBox(height: 10),

  InkWell(
    onTap: () {
showDialog(
              context: context,
              barrierColor: Colors.black,
              builder: (_) => Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      child: Image.file(
  selectedImage!,
  width: MediaQuery.of(context).size.width,
  height: MediaQuery.of(context).size.height,
  fit: BoxFit.contain,
),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const CircleAvatar(
                        backgroundColor: Colors.black,
                        child: Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
    },
    child: Row(
      children: const [
        Icon(Icons.attachment, color: Colors.blue),
        SizedBox(width: 6),
        Text(
          "View",
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      ],
    ),
  ),
],

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Submit Ticket",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
),
),
);
  }
}
