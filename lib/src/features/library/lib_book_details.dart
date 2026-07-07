import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';

class BookDetailsPage extends StatefulWidget {

  final dynamic book;
  final int? schoolId;

  const BookDetailsPage({
    super.key,
    required this.book,
    required this.schoolId,
  });

  @override
  State<BookDetailsPage> createState() =>
      _BookDetailsPageState();
}

class _BookDetailsPageState
    extends State<BookDetailsPage> {

  List<dynamic> issuedUsers = [];

  bool isLoading = true;

  @override
  void initState() {

    super.initState();

    loadIssuedUsers();
  }

  Future<void> loadIssuedUsers() async {

    try {

      final allRequests =
          await ApiService
              .getAllBookRequests(widget.schoolId!,);

      final filtered =
          allRequests.where((req) {

        return req['bookId'] ==
                widget.book['id']

            &&

            req['status'] ==
                "Granted";

      }).toList();

      setState(() {

        issuedUsers = filtered;

        isLoading = false;
      });

    } catch (e) {

      print(e);

      setState(() {

        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final quantity =
        widget.book['quantity'] ?? 0;

    final borrowed =
        widget.book['borrowed'] ?? 0;

    final available =
        quantity - borrowed;

    return Scaffold(

      backgroundColor:
          const Color(0xfff5f7fb),

      appBar: AppBar(

        elevation: 0,

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,

        title: const Text(
          "Book Details",
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // =========================
            // TOP CARD
            // =========================

            Container(

              padding:
                  const EdgeInsets.all(18),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(28),

                boxShadow: [

                  BoxShadow(
                    color: Colors.black
                        .withOpacity(0.04),
                    blurRadius: 12,
                  ),
                ],
              ),

              child: Column(

                children: [

                  ClipRRect(

                    borderRadius:
                        BorderRadius.circular(20),

                    child: Image.network(

                      widget.book['image'] ?? '',

                      height: 220,

                      width: 170,

                      fit: BoxFit.cover,

                      errorBuilder:
                          (_, __, ___) {

                        return Container(

                          height: 220,
                          width: 170,

                          color:
                              Colors.grey.shade200,

                          child: const Icon(
                            Icons.menu_book_rounded,
                            size: 70,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    widget.book['title'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(

                      fontSize: 24,

                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(

                    widget.book['author']
                        ?? 'Unknown Author',

                    style: TextStyle(

                      color: Colors.grey.shade700,

                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(

                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [

                      statChip(
                        "Available",
                        available.toString(),
                        Colors.green,
                      ),

                      const SizedBox(width: 10),

                      statChip(
                        "Issued",
                        borrowed.toString(),
                        Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // =========================
            // BOOK INFO
            // =========================

            sectionTitle(
              "Book Information",
            ),

            const SizedBox(height: 12),

            infoTile(
              Icons.qr_code_2,
              "ISBN",
              widget.book['isbn'],
            ),

            infoTile(
              Icons.class_,
              "Class",
              widget.book['className'],
            ),

            infoTile(
              Icons.menu_book,
              "Subject",
              widget.book['subjectName'],
            ),

            infoTile(
              Icons.location_on_outlined,
              "Location",
              widget.book['location'],
            ),

            infoTile(
              Icons.inventory_2_outlined,
              "Fine",
              widget.book['finePerDay'],
            ),

            infoTile(
              Icons.library_books_outlined,
              "Total Copies",
              quantity.toString(),
            ),

            const SizedBox(height: 26),

            // =========================
            // ISSUED USERS
            // =========================

            sectionTitle(
              "Issued Students",
            ),

            const SizedBox(height: 14),

            if (isLoading)

            const Center(
              child:
                  CircularProgressIndicator(),
            ),

            if (!isLoading &&
                issuedUsers.isEmpty)

            emptyState(),

            if (!isLoading)

            ...issuedUsers.map((user) {

              return issuedUserCard(user);

            }),
          ],
        ),
      ),
    );
  }

  Widget statChip(
    String title,
    String value,
    Color color,
  ) {

    return Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.10),

        borderRadius:
            BorderRadius.circular(30),
      ),

      child: Column(

        children: [

          Text(

            value,

            style: TextStyle(

              color: color,

              fontWeight: FontWeight.bold,

              fontSize: 18,
            ),
          ),

          const SizedBox(height: 2),

          Text(

            title,

            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(
    String title,
  ) {

    return Text(

      title,

      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget infoTile(
    IconData icon,
    String title,
    dynamic value,
  ) {

    return Container(

      margin:
          const EdgeInsets.only(bottom: 12),

      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(18),

        boxShadow: [

          BoxShadow(
            color:
                Colors.black.withOpacity(0.03),
            blurRadius: 8,
          ),
        ],
      ),

      child: Row(

        children: [

          Container(

            padding:
                const EdgeInsets.all(10),

            decoration: BoxDecoration(

              color:
                  Colors.blue.shade50,

              borderRadius:
                  BorderRadius.circular(14),
            ),

            child: Icon(
              icon,
              color: Colors.blue,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value?.toString() ?? "-",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

Widget issuedUserCard(
  dynamic user,
) {

  final requesterType =
      (user['requesterType'] ?? "")
          .toString()
          .toLowerCase();

  return Container(

    margin:
        const EdgeInsets.only(
      bottom: 14,
    ),

    padding:
        const EdgeInsets.all(18),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(22),

      boxShadow: [

        BoxShadow(
          color:
              Colors.black.withOpacity(0.04),
          blurRadius: 10,
        ),
      ],
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        // ================= HEADER =================

        Row(

          children: [

            CircleAvatar(

              radius: 26,

              backgroundColor:
                  Colors.blue.shade100,

              child: Text(

                (user['requesterName'] ?? 'U')
                    .toString()
                    .substring(0, 1),

                style: const TextStyle(

                  fontWeight:
                      FontWeight.bold,

                  fontSize: 18,
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(

                    user['requesterName']
                            ?.toString() ??
                        "-",

                    style: const TextStyle(

                      fontWeight:
                          FontWeight.bold,

                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Container(

                    padding:
                        const EdgeInsets.symmetric(

                      horizontal: 10,
                      vertical: 4,
                    ),

                    decoration: BoxDecoration(

                      color: Colors.blue
                          .withOpacity(0.08),

                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),

                    child: Text(

                      requesterType
                          .toUpperCase(),

                      style: const TextStyle(

                        fontWeight:
                            FontWeight.w600,

                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ================= COMMON INFO =================

        Row(

          children: [

            Expanded(
              child: smallInfo(
                "Mobile",
                user['requesterMobile'],
              ),
            ),

            Expanded(
              child: smallInfo(
                "Email",
                user['requesterEmail'],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Row(

          children: [

            Expanded(
              child: smallInfo(
                "Issue Date",
                user['issueDate'],
              ),
            ),

            Expanded(
              child: smallInfo(
                "Due Date",
                user['dueDate'],
              ),
            ),
          ],
        ),

        // ================= STUDENT =================

        if (requesterType == "student") ...[

          const SizedBox(height: 16),

          Row(

            children: [

              Expanded(
                child: smallInfo(
                  "Admission No",
                  user['admissionNo'],
                ),
              ),

              Expanded(
                child: smallInfo(
                  "Roll No",
                  user['rollNo'],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(

            children: [

              Expanded(
                child: smallInfo(
                  "Class",
                  user['className'],
                ),
              ),

              Expanded(
                child: smallInfo(
                  "Section",
                  user['sectionName'],
                ),
              ),
            ],
          ),
        ],

        // ================= TEACHER / FACULTY =================

        if (requesterType == "teacher" ||
            requesterType == "faculty") ...[

          const SizedBox(height: 16),

          Row(

            children: [

              Expanded(
                child: smallInfo(
                  "Employment",
                  user['employmentType'],
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

  Widget smallInfo(
    String title,
    dynamic value,
  ) {

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Text(

          title,

          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 4),

        Text(

          value?.toString() ?? "-",

          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget emptyState() {

    return Container(

      padding:
          const EdgeInsets.all(26),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),
      ),

      child: Center(

        child: Column(

          children: [

            Icon(
              Icons.menu_book_outlined,
              size: 50,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 10),

            Text(

              "No active issued students",

              style: TextStyle(
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
