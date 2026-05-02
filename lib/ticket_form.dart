import 'package:flutter/material.dart';
import 'api_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

const primaryColor = Color(0xFF0D47A1);

class RaiseTicketPage extends StatefulWidget {
  final int userId;

  const RaiseTicketPage({super.key, required this.userId});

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
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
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
              style: const TextStyle(color: Colors.black, fontSize: 16),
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
          border: const OutlineInputBorder(),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Raise Ticket"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              buildField("Title", titleController, required: true),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Category *",
                  border: OutlineInputBorder(),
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
                value: selectedCommunicationMethod,
                decoration: const InputDecoration(
                  labelText: "Preferred Communication Method",
                  border: OutlineInputBorder(),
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
                value: selectedPriority,
                decoration: const InputDecoration(
                  labelText: "Priority",
                  border: OutlineInputBorder(),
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

              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.upload),
                label: const Text("Upload Screenshot (optional)"),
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
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Submit Ticket",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}