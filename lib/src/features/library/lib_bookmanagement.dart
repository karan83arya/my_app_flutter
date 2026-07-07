import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/library/lib_add_book.dart';
import 'dart:async';
import 'package:my_app/src/features/library/lib_book_details.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);

class BookManagementPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int? schoolId;

  const BookManagementPage({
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
  State<BookManagementPage> createState() =>
      _BookManagementPageState();
}

class _BookManagementPageState extends State<BookManagementPage> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = "All Books";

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
    await ApiService.getAllBooks(
  widget.schoolId ?? 0,
);

  setState(() {
    books = data;
  });
  filterBooks(selectedFilter);

  } catch (e) {

    print("BOOK FETCH ERROR: $e");

  }
}

int getIssuedCount() {

  int total = 0;

  for (var book in books) {

    total += (book['borrowed'] ?? 0) as int;
  }

  return total;
}

int getAvailableCount() {

  int total = 0;

  for (var book in books) {

    final quantity = book['quantity'] ?? 0;

    final borrowed = book['borrowed'] ?? 0;

    total += (quantity - borrowed) as int;
  }

  return total;
}

String getStatusText(int? status) {

  switch(status) {

    case 0:
      return "Available";

    case 1:
      return "Issued";

    case 2:
      return "Reserved";

    default:
      return "Unknown";
  }
}


Future<void> loadFilters() async {

  try {

    final classData = await ApiService.getClasses();

    final subjectData = await ApiService.getSubjects();

    setState(() {

      classes = classData;

      subjects = subjectData;

    });

  } catch (e) {

    print("FILTER LOAD ERROR: $e");

  }
}

void searchBooks(String query) {

  query = query.toLowerCase();

  List<dynamic> baseList = books;

  final cleanFilter =
      selectedFilter.split(" (")[0];

  if (cleanFilter == "Issued") {

    baseList = books.where((book) {

      final borrowed =
          book['borrowed'] ?? 0;

      return borrowed > 0;

    }).toList();

  } else if (cleanFilter == "Available") {

    baseList = books.where((book) {

      final quantity =
          book['quantity'] ?? 0;

      final borrowed =
          book['borrowed'] ?? 0;

      return (quantity - borrowed) > 0;

    }).toList();
  }

  final results = baseList.where((book) {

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

  setState(() {

    filteredBooks = results;
  });
}

void filterBooks(String filter) {
  selectedFilter = filter;
  final cleanFilter =
      filter.split(" (")[0];

  if (cleanFilter == "All Books") {

    filteredBooks = books;

  } else if (cleanFilter == "Issued") {

    filteredBooks = books.where((book) {

      final borrowed =
          book['borrowed'] ?? 0;

      return borrowed > 0;

    }).toList();

  } else if (cleanFilter == "Available") {

    filteredBooks = books.where((book) {

      final quantity =
          book['quantity'] ?? 0;

      final borrowed =
          book['borrowed'] ?? 0;

      return (quantity - borrowed) > 0;

    }).toList();

  } else {

    filteredBooks = books;
  }

  setState(() {});
}

  void applyAdvancedFilters() {

  List<dynamic> results = books;

  if (selectedClassId != null) {

    results = results.where((book) {

      return book['classId'] == selectedClassId;

    }).toList();
  }

  if (selectedSubjectId != null) {

    results = results.where((book) {

      return book['subjectId'] == selectedSubjectId;

    }).toList();
  }

  setState(() {

    filteredBooks = results;

  });
}

  Widget buildFilterChip(
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = selectedFilter.split(" (")[0] ==
          label.split(" (")[0];

    return GestureDetector(
      onTap: () {
        filterBooks(label);
      },
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color:
              isSelected ? color : Colors.white,
          borderRadius:
              BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(0.04),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? Colors.white
                  : color,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Available":
        return Colors.green;
      case "Issued":
        return Colors.orange;
      case "Reserved":
        return Colors.red;
      default:
        return primaryColor;
    }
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

      floatingActionButton: CustomFloatingButton(
        label: "Add Book",
        icon: Icons.add,
        onPressed: () async {

  final result = await Navigator.push(
    context,

    MaterialPageRoute(

      builder: (context) => AddBookPage(

        menus: widget.menus,
        isLoadingMenus: widget.isLoadingMenus,
        photoUrl: widget.photoUrl,
        userId: widget.userId,
        navigateToPage: widget.navigateToPage,
        refreshPhoto: widget.refreshPhoto,
      ),
    ),
  );

  if (result == true) {

    loadBooks();
  }
},
      ),

      child: Container(
        color: const Color(0xFFF5F7FB),

        child: Column(
          children: [
            // ================= HEADER =================

            SupportHeader(
              topLabel: "Library",
              title: "Book Management",
              subtitle:
                  "Manage library books and organize your collection efficiently.",
              imagePath:
                  "assets/images/lib2.png",
              gradientColors: const [
                Color(0xFF5B2EFF),
                Color(0xFF9D6BFF),
              ],
            ),

// ================= SEARCH + FILTER =================

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Row(
    children: [
      // SEARCH FIELD
      Expanded(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: TextField(
            controller: searchController,
            onChanged: searchBooks,
            decoration: const InputDecoration(
              hintText:
                  "Search books by title, ISBN or author...",
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 18,
              ),
            ),
          ),
        ),
      ),

      const SizedBox(width: 10),

      // FILTER BUTTON
      Container(
        height: 54,
        width: 54,
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
onPressed: () {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(24),
      ),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Filter Books",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<int>(
                  initialValue: selectedClassId,
                  decoration: InputDecoration(
                    labelText: "Select Class",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: classes.map((cls) {
                    return DropdownMenuItem<int>(
                      value: cls['id'],
                      child: Text(cls['name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() {
                      selectedClassId = value;
                    });
                  },
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<int>(
                  initialValue: selectedSubjectId,
                  decoration: InputDecoration(
                    labelText: "Select Subject",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: subjects.map((sub) {
                    return DropdownMenuItem<int>(
                      value: sub['id'],
                      child: Text(sub['name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() {
                      selectedSubjectId = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      applyAdvancedFilters();
                      Navigator.pop(context);
                    },
                    child: const Text("Apply Filters"),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
},
          icon: const Icon(
            Icons.tune_rounded,
            color: Colors.white,
          ),
        ),
      ),
    ],
  ),
),

            const SizedBox(height: 12),

            // ================= FILTER CHIPS =================

            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                children: [
                  buildFilterChip(
                    "All Books",
                    Icons.menu_book_outlined,
                    primaryColor,
                  ),

                  buildFilterChip(
                    "Available (${getAvailableCount()})",
                    Icons.check_circle_outline,
                    Colors.green,
                  ),

                  buildFilterChip(
                    "Issued (${getIssuedCount()})",
                    Icons.access_time,
                    Colors.orange,
                  ),

                  buildFilterChip(
                    "Reserved",
                    Icons.bookmark_outline,
                    Colors.red,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ================= BOOK LIST =================

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: filteredBooks.length,
                itemBuilder:(context, index) {
                  final book = filteredBooks[index];
                  final status = getStatusText(book['status']);
                  final statusColor = getStatusColor(status);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        left: BorderSide(
                          color: statusColor,
                          width: 4,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment:CrossAxisAlignment.start,
                        children: [
book['image'] != null &&
        book['image']
            .toString()
            .isNotEmpty

    ? ClipRRect(

        borderRadius:
            BorderRadius.circular(12),

        child: Image.network(

          book['image'],

          width: 58,
          height: 82,

          fit: BoxFit.cover,

          errorBuilder:
              (
                context,
                error,
                stackTrace,
              ) {

            return Container(

              width: 58,
              height: 82,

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

        width: 58,
        height: 82,

        decoration: BoxDecoration(

          color:
              Colors.grey.shade200,

          borderRadius:
              BorderRadius.circular(
            12,
          ),
        ),

        child: const Icon(
          Icons.menu_book,
          color: Colors.grey,
        ),
      ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        book['title'] ?? "No Title",
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ),

                                    PopupMenuButton<String>(
                                      onSelected: (value) async {
                                        if (value == "details") {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  BookDetailsPage(
                                                book: book,
                                                schoolId: widget.schoolId,
                                              ),
                                            ),
                                          );
                                          loadBooks();
                                        }

                                        else if (value == "edit") {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddBookPage(
          menus: widget.menus,
          isLoadingMenus: widget.isLoadingMenus,
          photoUrl: widget.photoUrl,
          userId: widget.userId,
          navigateToPage: widget.navigateToPage,
          refreshPhoto: widget.refreshPhoto,
          isEdit: true,
          editBook: book,
        ),
      ),
    );

    if (result == true) {
      loadBooks();
    }
  }
                                      },

                                      icon: const Icon(
                                        Icons.more_vert,
                                        color: textSecondary,
                                      ),
itemBuilder: (context) => [

  const PopupMenuItem(

    value: "details",

    child: Row(

      children: [

        Icon(
          Icons.visibility_outlined,
          size: 20,
          color: Colors.blue,
        ),

        SizedBox(width: 10),

        Text("View Details"),
      ],
    ),
  ),

  const PopupMenuItem(

    value: "edit",

    child: Row(

      children: [

        Icon(
          Icons.edit_outlined,
          size: 20,
          color: Colors.orange,
        ),

        SizedBox(width: 10),

        Text("Edit"),
      ],
    ),
  ),

  const PopupMenuItem(
    value: "delete",
    child: Row(
      children: [
        Icon(
          Icons.delete_outline,
          size: 20,
          color: Colors.red,
        ),

        SizedBox(width: 10),
        Text("Delete"),
      ],
    ),
  ),
],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  book['author'] ?? "Unknown Author",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: textSecondary,
                                  ),
                                ),

                                const SizedBox(height: 8),

Row(
  children: [

    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Available: ${((book['quantity'] ?? 0) - (book['borrowed'] ?? 0))}",
        style: TextStyle(
          color: Colors.green.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ),

    const SizedBox(width: 8),

    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Issued: ${book['borrowed'] ?? 0}",
        style: TextStyle(
          color: Colors.orange.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ),
  ],
),

                                const SizedBox(height: 4),

                                Text(
                                  "ISBN: ${book['isbn']}",
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 10),

Row(
  children: [

    const Spacer(),

    Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [

        Text(
          book['location'],
          style: const TextStyle(
            color: textSecondary,
            fontSize: 12,
          ),
        ),

        const SizedBox(height:4),

        Text(
          "Copies: ${book['quantity']}",
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: textPrimary,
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
