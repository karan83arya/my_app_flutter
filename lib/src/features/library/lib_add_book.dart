import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/form_widget.dart';
import 'package:my_app/src/core/api/api_service.dart';

const primaryColor = Color(0xFF5B2EFF);

class AddBookPage extends StatefulWidget {

  final bool isEdit;

  final Map<String, dynamic>? editBook;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const AddBookPage({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
    this.isEdit = false,
    this.editBook,
  });

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {

  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final isbnController = TextEditingController();
  final quantityController = TextEditingController();
  final locationController = TextEditingController();
  final priceController = TextEditingController();
  final fineController = TextEditingController();

  List<dynamic> classes = [];
  List<dynamic> subjects = [];

  int? selectedClassId;
  int? selectedSubjectId;

  bool isLoadingBook = false;
  bool existingBookFound = false;

  String? existingImageUrl;

  File? selectedImage;

  final ImagePicker picker = ImagePicker();

  String? validateForm() {

    if (isbnController.text.trim().isEmpty) {
      return "ISBN required";
    }

    if (!RegExp(r'^[0-9]{13}$')
        .hasMatch(isbnController.text.trim())) {
      return "ISBN must be 13 digits";
    }

    if (titleController.text.trim().isEmpty) {
      return "Title required";
    }

    if (authorController.text.trim().isEmpty) {
      return "Author required";
    }

    if (selectedClassId == null) {
      return "Please select class";
    }

    if (selectedSubjectId == null) {
      return "Please select subject";
    }

    if (quantityController.text.trim().isEmpty) {
      return "Quantity required";
    }

    final qty = int.tryParse(
      quantityController.text.trim(),
    );

    if (qty == null || qty <= 0) {
      return "Invalid quantity";
    }

    if (priceController.text.trim().isEmpty) {
      return "Price required";
    }

    final price = double.tryParse(
      priceController.text.trim(),
    );

    if (price == null || price <= 0) {
      return "Invalid price";
    }

    if (fineController.text.trim().isEmpty) {
      return "Fine required";
    }

    return null;
  }

  @override
void initState() {

  super.initState();

  loadDropdowns();

  if (widget.isEdit &&
      widget.editBook != null) {

    final book =
        widget.editBook!;

    titleController.text =
        book['title'] ?? '';

    authorController.text =
        book['author'] ?? '';

    isbnController.text =
        (book['isbn'] ?? '')
            .toString();

    quantityController.text =
        (book['quantity'] ?? 0)
            .toString();

    locationController.text =
        book['location'] ?? '';

    fineController.text =
        (book['finePerDay'] ?? 0)
            .toString();

    selectedClassId =
        book['classId'];

    selectedSubjectId =
        book['subjectId'];

    existingImageUrl =
        book['image'];
  }
}

  Future<void> loadDropdowns() async {

    try {

      final classData =
          await ApiService.getClasses();

      final subjectData =
          await ApiService.getSubjects();

      setState(() {

        classes = classData;
        subjects = subjectData;
      });

    } catch (e) {

      print(e);
    }
  }

  Future<void> pickImage() async {

    final XFile? image =
        await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (image != null) {

      setState(() {

        selectedImage =
            File(image.path);

        existingImageUrl = null;
      });
    }
  }

Future<void> fetchBookByISBN(
  String isbn,
) async {

  try {

    setState(() {
      isLoadingBook = true;
    });

    final data =
        await ApiService
            .getBookByISBN(isbn);

    print("BOOK FETCH DATA: $data");

    if (data != null) {

      existingBookFound = true;

      titleController.text =
          data['title'] ?? '';

      authorController.text =
          data['author'] ?? '';

      locationController.text =
          data['location'] ?? '';

      fineController.text =
        (data['finePerDay'] ?? '')
        .toString();

      selectedClassId =
          int.tryParse(
            data['classId'].toString(),
          );

      selectedSubjectId =
          int.tryParse(
            data['subjectId'].toString(),
          );

      existingImageUrl =
          data['image'];

      setState(() {});

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Existing book found",
          ),
        ),
      );
    }

    else {

      existingBookFound = false;

      titleController.clear();
      authorController.clear();
      locationController.clear();
      fineController.clear();

      selectedClassId = null;
      selectedSubjectId = null;

      existingImageUrl = null;

      setState(() {});

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "New record",
          ),
        ),
      );
    }

  } catch (e) {

    print("BOOK FETCH ERROR: $e");

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content: Text(
          "Error: $e",
        ),

        backgroundColor: Colors.red,
      ),
    );

  } finally {

    setState(() {
      isLoadingBook = false;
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

      child: Container(

        color: const Color(
          0xFFF5F7FB,
        ),

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.only(
            bottom: 100,
          ),

          child: Column(

            children: [

              SupportHeader(

                topLabel: "Library",

                title: widget.isEdit
                      ? "Edit Book"

                      : "Add Book",

subtitle: widget.isEdit

    ? "Update fine and book image."

    : "Fill in the details below to add a new book.",

                imagePath:
                    "assets/images/lib2.png",

                gradientColors: const [

                  Color(0xFF5B2EFF),
                  Color(0xFF9D6BFF),
                ],
              ),

              Padding(

                padding:
                    const EdgeInsets.all(16),

                child: Column(

                  children: [

                    AppSection(

                      title: "Book Information",
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment .start,

                          children: [

                            const Padding(

                              padding:
                                  EdgeInsets.only(
                                left: 4,
                                bottom: 10,
                              ),

                              child: Text(

                                "Book Cover Image",

                                style: TextStyle(
                                  color:
                                      Color.fromARGB(255, 5, 0, 21),

                                  fontWeight:
                                      FontWeight
                                          .w600,

                                  fontSize: 14,
                                ),
                              ),
                            ),

                            GestureDetector(

                              onTap: pickImage,

                              child: Container(

                                width:
                                    double.infinity,

                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  vertical: 24,
                                  horizontal: 16,
                                ),

                                decoration:
                                    BoxDecoration(

                                  color:
                                      Colors.grey
                                          .shade50,

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    18,
                                  ),

                                  border:
                                      Border.all(

                                    color:
                                        primaryColor
                                            .withOpacity(
                                      0.25,
                                    ),
                                  ),
                                ),

                                child: Column(

                                  children: [

                                    if (selectedImage !=
                                        null)

                                      ClipRRect(

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          14,
                                        ),

                                        child:
                                            Image.file(

                                          selectedImage!,

                                          width: 120,
                                          height: 170,

                                          fit:
                                              BoxFit
                                                  .cover,
                                        ),
                                      )

                                    else if (existingImageUrl !=
                                        null)

                                      ClipRRect(

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          14,
                                        ),

                                        child:
                                            Image.network(

                                          existingImageUrl!,

                                          width: 120,
                                          height: 170,

                                          fit:
                                              BoxFit
                                                  .cover,
                                        ),
                                      )

                                    else

                                      Column(

                                        children: [

                                          Icon(

                                            Icons
                                                .cloud_upload_outlined,

                                            color:
                                                primaryColor,

                                            size: 38,
                                          ),

                                          const SizedBox(
                                            height:
                                                10,
                                          ),

                                          const Text(

                                            "Upload book cover image",

                                            style:
                                                TextStyle(

                                              fontWeight:
                                                  FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),

                                    const SizedBox(
                                      height: 16,
                                    ),

                                    Container(

                                      padding:
                                          const EdgeInsets
                                              .symmetric(
                                        horizontal:
                                            18,
                                        vertical:
                                            10,
                                      ),

                                      decoration:
                                          BoxDecoration(

                                        color:
                                            primaryColor,

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          10,
                                        ),
                                      ),

                                      child:
                                          const Text(

                                        "Choose Image",

                                        style:
                                            TextStyle(

                                          color:
                                              Colors
                                                  .white,

                                          fontWeight:
                                              FontWeight
                                                  .w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),
                          ],
                        ),

                        AppTextField(

                          label: "ISBN",
                          readOnly: widget.isEdit,
                          controller: isbnController,
                          isRequired: true,
                          keyboardType: TextInputType.number,
                          maxLength: 13,
onChanged: widget.isEdit

    ? null

    : (value) {

        if (
            value.trim().length == 13 &&
            !isLoadingBook
        ) {

          fetchBookByISBN(
            value.trim(),
          );
        }
      },
                        ),

                        AppTextField(

                          label: "Title",
                          readOnly: widget.isEdit,
                          controller: titleController,

                          isRequired: true,
                        ),

                        AppTextField(

                          label: "Author",
                          readOnly: widget.isEdit,
                          controller:
                              authorController,

                          isRequired: true,
                        ),

                        AppDropdown(

                          label: "Class",
                          enabled: !widget.isEdit,
                          value:
                              selectedClassId,

                          items: classes,

                          isRequired: true,

                          onChanged: (value) {

                            setState(() {
                              selectedClassId =
                                  value;
                            });
                          },
                        ),

                        AppDropdown(

                          label: "Subject",
                          enabled: !widget.isEdit,
                          value:
                              selectedSubjectId,

                          items: subjects,

                          isRequired: true,

                          onChanged: (value) {

                            setState(() {
                              selectedSubjectId =
                                  value;
                            });
                          },
                        ),

                        AppTextField(

                          label:
                              "Shelf Location",
                          readOnly: widget.isEdit,
                          controller:
                              locationController,
                        ),

                        AppTextField(

                          label: "Quantity",
                          readOnly: widget.isEdit,
                          controller:
                              quantityController,

                          keyboardType:
                              TextInputType.number,

                          isRequired: true,
                        ),

if (!widget.isEdit)

  AppTextField(
    label: "Price",
    controller: priceController,
    keyboardType: TextInputType.number,
    isRequired: true,
  ),

                        AppTextField(

                          label:
                              "Fine (per day)",

                          controller:
                              fineController,

                          keyboardType:
                              TextInputType.number,

                          isRequired: true,
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(

                          children: [

                            Expanded(

                              child: SizedBox(

                                height: 52,

                                child:
                                    OutlinedButton(

                                  onPressed: () {
                                    Navigator.pop(
                                        context);
                                  },

                                  child:
                                      const Text(
                                    "Cancel",
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            Expanded(

                              child: SizedBox(

                                height: 52,

                                child:
                                    ElevatedButton(

                                  style:
                                      ElevatedButton
                                          .styleFrom(

                                    backgroundColor:
                                        primaryColor,
                                  ),

                                  onPressed:
                                      () async {

                                    final validationError =
                                        validateForm();

                                    if (validationError != null) {

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(

                                        SnackBar(
                                          content: Text(validationError),
                                          backgroundColor: Colors.red,
                                        ),
                                      );

                                      return;
                                    }

                                    try {

                                      String?
                                          imagePath =
                                          existingImageUrl;

                                      if (selectedImage !=
                                          null) {

                                        imagePath =
                                            await ApiService
                                                .uploadBookImage(

                                          selectedImage!,
                                          widget.userId!,
                                        );
                                      }

if (widget.isEdit) {

  await ApiService.updateBook(

    bookId:
        widget.editBook!['id'],

    fine:
        double.parse(
      fineController.text,
    ),

    image: imagePath,
  );

} else {

  await ApiService
      .createOrUpdateBook(

    userId:
        widget.userId!,

    title:
        titleController.text.trim(),

    author:
        authorController.text.trim(),

    isbn:
        isbnController.text.trim(),

    classId:
        selectedClassId!,

    subjectId:
        selectedSubjectId!,

    quantity:
        int.parse(
      quantityController.text,
    ),

    price:
        double.parse(
      priceController.text,
    ),

    fine:
        double.parse(
      fineController.text,
    ),

    location:
        locationController.text.trim(),

    image:
        imagePath,
      );
}

                                      ScaffoldMessenger.of(
                                              context)
                                          .showSnackBar(

                                        SnackBar(

                                          content: Text(

                                          widget.isEdit

                                              ? "Book updated successfully"

                                              : existingBookFound

                                                  ? "Book quantity updated"

                                                  : "Book added successfully",
                                          ),

                                          backgroundColor:
                                              Colors.green,
                                        ),
                                      );

                                      Navigator.pop(
                                        context,
                                        true,
                                      );

                                    } catch (e) {

                                      ScaffoldMessenger
                                              .of(
                                                  context)
                                          .showSnackBar(

                                        SnackBar(

                                          content:
                                              Text(
                                            e.toString(),
                                          ),
                                        ),
                                      );
                                    }
                                  },

                                  child:
                                    Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.book_outlined,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        widget.isEdit

                                            ? "Edit"

                                            : "Save Book",

                                        style:
                                            TextStyle(

                                          color:
                                              Colors
                                                  .white,

                                          fontWeight:
                                              FontWeight
                                                  .w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
