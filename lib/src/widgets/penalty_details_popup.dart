import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const primaryColor = Color(0xFF5B2EFF);

class PenaltyDetailsPopup extends StatelessWidget {

  final dynamic fine;

  const PenaltyDetailsPopup({
    super.key,
    required this.fine,
  });

  String formatDate(String? rawDate) {

    if (rawDate == null || rawDate.isEmpty) {
      return "-";
    }

    try {

      return DateFormat(
        'd MMM yyyy',
      ).format(DateTime.parse(rawDate));

    } catch (e) {

      return rawDate;
    }
  }

  Color getStatusColor(String status) {

    switch (status.toLowerCase()) {

      case "paid":
        return Colors.green;

      case "partial":
        return Colors.orange;

      case "pending":
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {

    final status =
        fine['paymentStatus'] ?? "Pending";

    return Dialog(

      insetPadding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),

      child: SingleChildScrollView(

        child: Padding(

          padding: const EdgeInsets.all(22),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              /// HEADER

              Row(

                children: [

                  const Expanded(

                    child: Text(

                      "Penalty Details",

                      style: TextStyle(

                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Container(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),

                    decoration: BoxDecoration(

                      color: getStatusColor(status)
                          .withOpacity(0.15),

                      borderRadius:
                          BorderRadius.circular(30),
                    ),

                    child: Text(

                      status,

                      style: TextStyle(

                        color:
                            getStatusColor(status),

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  GestureDetector(

                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(

                      padding: const EdgeInsets.all(8),

                      decoration: BoxDecoration(

                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              /// BOOK DETAILS

              Row(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  ClipRRect(

                    borderRadius:
                        BorderRadius.circular(18),

                    child: Image.network(

                      fine['bookImage'] ??
                          "https://via.placeholder.com/150",

                      width: 110,
                      height: 160,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(

                          fine['bookTitle'] ?? "-",
                          maxLines: 3,

                          style: const TextStyle(

                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

Text(

  fine['author'] ?? "Unknown Author",

  maxLines: 1,

  overflow: TextOverflow.ellipsis,

  style: TextStyle(

    fontSize: 15,

    color: Colors.grey.shade700,

    fontWeight: FontWeight.w500,
  ),
),

                        const SizedBox(height: 18),

                        infoRow(
                          "Issue Date",
                          formatDate(fine['issueDate']),
                          labelWidth: 90,
                        ),

                        infoRow(
                          "Due Date",
                          formatDate(fine['dueDate']),
                          labelWidth: 90,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              /// PAYMENT DETAILS

              sectionTitle("Payment Details"),

              const SizedBox(height: 14),

              infoRow(
                "Actual Fine",
                "₹${fine['actualFine']}",
                labelWidth: 160,
              ),

              infoRow(
                "Paid Amount",
                "₹${fine['paidAmount']}",
                labelWidth: 160,
              ),

              infoRow(
                "Remaining Due",
                "₹${fine['dueAmount']}",
                labelWidth: 160,
              ),

              infoRow(
                "Payment Type",
                fine['paymentType'] ?? "-",
                labelWidth: 160,
              ),

              const SizedBox(height: 20),

              /// USER DETAILS

              sectionTitle("Requester Details"),

              const SizedBox(height: 14),

              Container(

                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(

                  borderRadius:
                      BorderRadius.circular(22),

                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),

                child: Column(

                  children: [

                    infoRow(
                      "Name",
                      fine['issuedBy'] ?? "-",
                    ),

                    infoRow(
                      "Mobile",
                      fine['mobile'] ?? "-",
                    ),

                    infoRow(
                      "Email",
                      fine['emailId'] ?? "-",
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

  Widget sectionTitle(String title) {

    return Text(

      title,

      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget infoRow(
    String label,
    String value,{
    double labelWidth = 95,
}) {

    return Padding(

      padding:
          const EdgeInsets.only(bottom: 14),

      child: Row(

        children: [

          SizedBox(

            width: labelWidth,

            child: Text(

              label,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ),

          Expanded(

            child: Text(

              value,
              maxLines: 1,
              style: const TextStyle(

                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}