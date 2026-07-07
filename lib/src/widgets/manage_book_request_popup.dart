import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/features/library/lib_return_book.dart';



const primaryColor = Color(0xFF5B2EFF);

class ManageBookRequestPopup extends StatelessWidget {

  final dynamic book;

  final Function(String status)? onStatusUpdate;

  final VoidCallback? onCancelRequest;

  final bool isUserView;
  final List menus;
  final bool isLoadingMenus;

  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

const ManageBookRequestPopup({
  super.key,

  required this.book,

  required this.menus,
  required this.isLoadingMenus,

  required this.photoUrl,
  required this.userId,

  required this.navigateToPage,
  required this.refreshPhoto,

  this.onStatusUpdate,
  this.onCancelRequest,
  this.isUserView = false,
});

  String formatDate(
  String? rawDate,
) {

  if (rawDate == null ||
      rawDate.isEmpty) {

    return "-";
  }

  try {

    final date =
        DateTime.parse(rawDate);

    return DateFormat(
      "dd MMM yyyy",
    ).format(date);

  } catch (e) {

    return rawDate;
  }
}

Color getStatusColor(
  String status,
) {

  switch (
    status.toLowerCase()
  ) {

    case "pending":
      return Colors.orange;

    case "approved":
      return Colors.blue;

    case "granted":
      return Colors.green;

    case "returned":
      return Colors.purple;

    case "rejected":
      return Colors.red;

    default:
      return Colors.grey;
  }
}

Widget buildStatusChip(
  String status,
) {

  final color =
      getStatusColor(status);

  return Container(

    padding:
        const EdgeInsets.symmetric(

      horizontal: 12,
      vertical: 6,
    ),

    decoration: BoxDecoration(

      color:
          color.withOpacity(0.10),

      borderRadius:
          BorderRadius.circular(
        30,
      ),
    ),

    child: Text(

      status,

      style: TextStyle(

        color: color,

        fontWeight:
            FontWeight.w700,

        fontSize: 12,
      ),
    ),
  );
}

Widget buildInfoRow(
  String label,
  String value, {
  double labelWidth = 95,
}) {

  return Padding(

    padding: const EdgeInsets.only(
      bottom: 10,
    ),

    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ),

        Expanded(
          child: Text(
            value,
            maxLines: 1, 
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
            ),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {

    final requesterType =
        (book['requesterType'] ?? "")
            .toString()
            .toLowerCase();

    final status =
      (book['status'] ?? "")
          .toString()
          .toLowerCase();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),

      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
        ),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= HEADER =================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Book Request",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [
                      buildStatusChip(
                        book['status'] ?? "-",
                      ),
                    ],
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.close,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ================= BOOK INFO =================

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(
                      book['image'] ??
                          "https://via.placeholder.com/150",

                      width: 110,
                      height: 155,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return Container(
                          width: 110,
                          height: 155,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.menu_book,
                            size: 50,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book['title'] ??
                              "No Title",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(

                          book['author'] ??
                              "Unknown Author",
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 15),
                      
                        buildInfoRow(
                          "From",
                          formatDate(book['issueDate']),
                          labelWidth: 60,
                        ),

                        buildInfoRow(
                          "To",
                          formatDate(book['dueDate']),
                          labelWidth: 60,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    buildInfoRow(
                      "ISBN",
                      (book['isbn'] ?? "-").toString(),
                      labelWidth: 110,
                    ),
                        
                    buildInfoRow(
                      "Subject",
                      book['subjectName'] ?? "-",
                      labelWidth: 110,
                    ),

                    buildInfoRow(
                      "Book Class",
                      book['bookClassName'] ?? "-",
                      labelWidth: 110,
                    ),

                    buildInfoRow(
                      "Requested",
                      formatDate(book['createdAt']),
                      labelWidth: 110,
                    ),

                    buildInfoRow(
                      "Duration",
                      "${book['issuePeriodDays'] ?? 0} Days",
                      labelWidth: 110,
                    ),

                    buildInfoRow(
                      "Fine (per Day)",
                      (book['finePerDay'] ?? "-").toString(),
                      labelWidth: 110,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ================= REQUESTER DETAILS =================

              Container(

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(

                  borderRadius:
                      BorderRadius.circular(
                    24,
                  ),

                  border: Border.all(

                    color:
                        Colors.grey.shade200,
                  ),
                ),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    const Text(

                      "Requester Details",

                      style: TextStyle(

                        fontSize: 20,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildInfoRow(

                      "Name",

                      book['requesterName'] ??
                          "-",
                    ),

                    buildInfoRow(

                      "User Type",

                      book['requesterType'] ??
                          "-",
                    ),

buildInfoRow(
  "Mobile",
  book['requesterMobile'] ?? "-",
),

buildInfoRow(
  "Email",
  book['requesterEmail'] ?? "-",
),

                    if (requesterType ==
                        "student") ...[

                      buildInfoRow(

                        "Admission No",

                        book['admissionNo'] ??
                            "-",
                      ),

                      buildInfoRow(

                        "Class",

                        "${book['className'] ?? "-"} ${book['sectionName'] ?? ""}",
                      ),
                    ],

                    if (requesterType ==
                            "faculty" ||
                        requesterType ==
                            "teacher") ...[

                      buildInfoRow(

                        "Employment",

                        book['employmentType'] ??
                            "-",
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ================= BUTTON =================
// ================= USER VIEW =================

if (isUserView) ...[

  if (status == "pending") ...[

    SizedBox(

      width: double.infinity,
      height: 56,

      child: ElevatedButton(

        style:
            ElevatedButton.styleFrom(

          backgroundColor:
              Colors.orange,

          shape:
              RoundedRectangleBorder(

            borderRadius:
                BorderRadius.circular(
              18,
            ),
          ),
        ),

        onPressed: () {

          if (onCancelRequest != null) {

            onCancelRequest!();
          }

          Navigator.pop(context);
        },

        child: const Row(

          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(
              Icons.delete_outline,
              color: Colors.white,
            ),

            SizedBox(width: 10),

            Text(

              "Cancel Request",

              style: TextStyle(

                fontSize: 17,

                fontWeight:
                    FontWeight.bold,

                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  ],
]

// ================= LIBRARIAN VIEW =================

else ...[

  if (status != "rejected" &&
      status != "returned") ...[

    SizedBox(

      width: double.infinity,
      height: 58,

      child: ElevatedButton(

        style:
            ElevatedButton.styleFrom(

          backgroundColor:

              status == "pending"
                  ? Colors.blue

              : status == "approved"
                  ? Colors.green

              : Colors.purple,

          shape:
              RoundedRectangleBorder(

            borderRadius:
                BorderRadius.circular(
              18,
            ),
          ),
        ),

        onPressed: () {

          if (onStatusUpdate != null) {

            if (status == "pending") {

              onStatusUpdate!(
                "Approved",
              );

            } else if (
                status ==
                    "approved") {

              onStatusUpdate!(
                "Granted",
              );

            } else if (
    status ==
        "granted") {

  Navigator.pop(context);

  Navigator.push(
    context,
    MaterialPageRoute(

      builder: (_) => ReturnBookPage(

        book: book,

        menus: menus,
        isLoadingMenus: isLoadingMenus,

        photoUrl: photoUrl,
        userId: userId,

        navigateToPage: navigateToPage,
        refreshPhoto: refreshPhoto,
      ),
    ),
  );

  return;
}
          }

          Navigator.pop(context);
        },

        child: Row(

          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(

              status == "pending"

                  ? Icons.check_circle

              : status == "approved"

                  ? Icons.menu_book_rounded

                  : Icons.assignment_return,

              color: Colors.white,
            ),

            const SizedBox(width: 10),

            Text(

              status == "pending"

                  ? "Approve Request"

              : status == "approved"

                  ? "Grant Book"

                  : "Return Book",

              style: const TextStyle(

                fontSize: 17,

                fontWeight:
                    FontWeight.bold,

                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  ],
],
            ],
          ),
        ),
      ),
    );
  }
}
