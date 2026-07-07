import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/book_request_popup.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class RequestNewBookPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int? schoolId;

  const RequestNewBookPage({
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
  State<RequestNewBookPage> createState() =>
      _RequestNewBookPageState();
}

class _RequestNewBookPageState
    extends State<RequestNewBookPage> {

  final searchController =
      TextEditingController();

  List<dynamic> books = [];
  List<dynamic> filteredBooks = [];

  List<dynamic> classes = [];
  List<dynamic> subjects = [];

  int? selectedClassId;
  int? selectedSubjectId;

  @override
  void initState() {
    super.initState();
    loadBooks();
    loadFilters();
  }

 Future<void> loadBooks() async {

  try {

    final data =
        await ApiService.getBooks(
  widget.userId!,
  widget.schoolId!,
);

    print("BOOK DATA = $data");

    setState(() {

      books = data;
      filteredBooks = data;

    });

  } catch (e) {

    print("BOOK LOAD ERROR = $e");
  }
}

Future<void> loadFilters() async {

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

    print(
      "FILTER LOAD ERROR: $e",
    );
  }
}

void clearFilters() {

  setState(() {

    selectedClassId = null;

    selectedSubjectId = null;

    searchController.clear();

    filteredBooks = books;

  });
}

  void searchBooks(String value) {

    value = value.toLowerCase();

    final results =
        books.where((book) {

      final title =
          book['title']
              .toString()
              .toLowerCase();

      final author =
          book['author']
              .toString()
              .toLowerCase();

      final isbn =
          book['isbn']
              .toString()
              .toLowerCase();

      return title.contains(value) ||
          author.contains(value) ||
          isbn.contains(value);

    }).toList();

    setState(() {

      filteredBooks = results;

    });
  }

void applyFilters() {

  List<dynamic> results = books;

  // SEARCH FILTER

  final query =
      searchController.text
          .toLowerCase();

  if (query.isNotEmpty) {

    results = results.where((book) {

      final title =
          book['title']
              .toString()
              .toLowerCase();

      final author =
          book['author']
              .toString()
              .toLowerCase();

      final isbn =
          book['isbn']
              .toString()
              .toLowerCase();

      return title.contains(query) ||
          author.contains(query) ||
          isbn.contains(query);

    }).toList();
  }

  // CLASS FILTER

  if (selectedClassId != null) {

    results = results.where((book) {

      return book['classId'] ==
          selectedClassId;

    }).toList();
  }

  // SUBJECT FILTER

  if (selectedSubjectId != null) {

    results = results.where((book) {

      return book['subjectId'] ==
          selectedSubjectId;

    }).toList();
  }

  setState(() {

    filteredBooks = results;

  });
}


Future<void> requestBook({

  required dynamic book,

  required DateTime issueDate,
  required DateTime dueDate,

}) async {

  try {

    await ApiService.createBookRequest(

      userId: widget.userId!,

      bookId: book['id'],

      issueDate:
          issueDate
              .toIso8601String()
              .split('T')[0],

      dueDate:
          dueDate
              .toIso8601String()
              .split('T')[0],

    );

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        backgroundColor:
            Colors.green,

        content: Text(
          "${book['title']} requested successfully",
        ),
      ),
    );

  } catch (e) {

    print(e);

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        backgroundColor: Colors.red,

        content: Text(
          "Failed to request book",
        ),
      ),
    );
  }
}

Widget buildBookCard(dynamic book) {

final quantity =
    int.tryParse(
      book['quantity'].toString(),
    ) ?? 0;

final borrowed =
    int.tryParse(
      book['borrowed'].toString(),
    ) ?? 0;

final available =
    (quantity - borrowed) < 0
        ? 0
        : (quantity - borrowed);

final isAvailable =
    available > 0;

  return Container(
    margin: const EdgeInsets.only(
      bottom: 18,
    ),

    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),

      border: Border(
        left: BorderSide(
          color: isAvailable
              ? Colors.green
              : Colors.red,
          width: 3,
        ),
      ),

      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),

    child: Padding(padding: const EdgeInsets.all(14),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
Column(
  children: [
book['image'] != null &&
        book['image']
            .toString()
            .isNotEmpty

    ? ClipRRect(

        borderRadius:
            BorderRadius.circular(14),

        child: Image.network(

          book['image'],

          width: 74,
          height: 110,

          fit: BoxFit.cover,

          errorBuilder:
              (
                context,
                error,
                stackTrace,
              ) {

            return Container(

              width: 74,
              height: 110,

              color:
                  Colors.grey.shade200,

              child: const Icon(
                Icons.menu_book,
                color: Colors.grey,
              ),
            );
          },
        ),
      )

    : Container(

        width: 74,
        height: 110,

        decoration: BoxDecoration(

          color:
              Colors.grey.shade200,

          borderRadius:
              BorderRadius.circular(
            14,
          ),
        ),

        child: const Icon(
          Icons.menu_book,
          color: Colors.grey,
        ),
      ),

    const SizedBox(height: 12),

    SizedBox(
      width: 90,
      height: 38,

      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isAvailable
                  ? primaryColor
                  : Colors.grey.shade300,

          elevation: 0,

          padding: EdgeInsets.zero,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),

        onPressed:
            isAvailable
                ? () {
showDialog(
  context: context,

  builder: (_) {

    return BookRequestPopup(

      book: book,

onConfirm: (
  issueDate,
  dueDate,
) async {

  await requestBook(
    book: book,
    issueDate: issueDate,
    dueDate: dueDate,
  );
  await loadBooks();
},
    );
  },
);
                  }
                : null,

        child: Text(
          isAvailable
              ? "Request"
              : "Out",

          style: TextStyle(
            color: isAvailable
                ? Colors.white
                : Colors.grey.shade700,

            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    ),
  ],
),

const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book['title'] ??
                                "No Title",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                              height: 1.3,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text("${book['author']}",

                            style: const TextStyle(
                              color: textSecondary,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            "ISBN: ${book['isbn']}",
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text("Available",
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),

                        Text(available.toString(),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight:
                                FontWeight.bold,
                            color: isAvailable
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),

                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: Text(
                        book['className'] ??
                            "Class",

                        style: const TextStyle(
                          fontSize: 11,
                          color: primaryColor,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),

                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        book['subjectName'] ??
                            "Subject",
                        style: const TextStyle(
                          fontSize: 11,
                          color: primaryColor,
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
  );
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

        child: Column(
          children: [

            Padding(
padding:
    const EdgeInsets.fromLTRB(
  16,
  12,
  16,
  8,
),

              child: Row(
                children: [

                  Expanded(
                    child: Container(
                      height: 40,

                      decoration:
                          BoxDecoration(
                        color: const Color.fromARGB(255, 255, 255, 255),

                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                          ),
                        ],
                      ),

                      child: TextField(
                        controller:
                            searchController,

                        onChanged: (value) {
                          applyFilters();
                        },

                        decoration:
                            const InputDecoration(
                          border:
                              InputBorder.none,
                          prefixIcon:
                              Icon(Icons.search),

                          hintText:
                              "Search books by title, author or ISBN...",
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: 16,
  ),

  child: Row(
    children: [

      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
          ),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),

            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),

child: DropdownButton<int>(
  value: selectedClassId,
  isExpanded: true,

  hint: const Text(
    "Class",
  ),

  items: classes.map((cls) {

    return DropdownMenuItem<int>(
      value: cls['id'],

      child: Text(
        cls['name'],
      ),
    );

  }).toList(),

  onChanged: (value) {

    setState(() {

      selectedClassId = value;

    });

    applyFilters();
  },
),
        ),
      ),

      const SizedBox(width: 12),

      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
          ),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),

            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),

child: DropdownButton<int>(
  value: selectedSubjectId,
  isExpanded: true,

  hint: const Text(
    "Subject",
  ),

  items: subjects.map((sub) {

    return DropdownMenuItem<int>(
      value: sub['id'],

      child: Text(
        sub['name'],
      ),
    );

  }).toList(),

  onChanged: (value) {

    setState(() {

      selectedSubjectId = value;

    });

    applyFilters();
  },
),
        ),
      ),

      const SizedBox(width: 10),

GestureDetector(

  onTap: clearFilters,

  child: Container(

    height: 45,
    width: 45,

    decoration: BoxDecoration(

      color: Colors.red.shade50,

      borderRadius:
          BorderRadius.circular(16),

      border: Border.all(
        color: Colors.red.shade100,
      ),
    ),

    child: Icon(
      Icons.close_rounded,
      color: Colors.red.shade400,
    ),
  ),
),
    ],
  ),
),

const SizedBox(height: 14),

            Expanded(
              child:
                  ListView.builder(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                itemCount:
                    filteredBooks.length,

                itemBuilder:
                    (context, index) {

                  return buildBookCard(
                    filteredBooks[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
