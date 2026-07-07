import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class BookRequestPopup extends StatefulWidget {

  final dynamic book;

  final Function(
    DateTime issueDate,
    DateTime dueDate,
  ) onConfirm;

  const BookRequestPopup({
    super.key,
    required this.book,
    required this.onConfirm,
  });

  @override
  State<BookRequestPopup> createState() =>
      _BookRequestPopupState();
}

class _BookRequestPopupState
    extends State<BookRequestPopup> {

  DateTime? issueDate;
  DateTime? dueDate;

  String formatDate(DateTime? date) {

    if (date == null) {
      return "Select Date";
    }

    return DateFormat(
      'd MMM yyyy',
    ).format(date);
  }

  Future<void> pickDate({
    required bool isIssue,
  }) async {

    final picked =
        await showDatePicker(
      context: context,

      initialDate:
          DateTime.now(),

      firstDate:
          DateTime.now(),

      lastDate:
          DateTime(2100),
    );

    if (picked != null) {

      setState(() {

        if (isIssue) {

          issueDate = picked;

        } else {

          dueDate = picked;
        }
      });
    }
  }

  Widget buildDateField({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {

    return GestureDetector(

      onTap: onTap,

      child: Container(

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(18),

          border: Border.all(
            color:
                Colors.grey.shade300,
          ),
        ),

        child: Row(
          children: [

            Container(

              padding:
                  const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color:
                    primaryColor.withOpacity(
                  0.08,
                ),

                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),

              child: const Icon(
                Icons.calendar_month,
                color: primaryColor,
                size: 20,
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

                    style:
                        const TextStyle(
                      fontSize: 12,
                      color:
                          textSecondary,
                    ),
                  ),

                  const SizedBox(
                      height: 4),

                  Text(
                    value,

                    style:
                        const TextStyle(
                      fontSize: 15,
                      fontWeight:
                          FontWeight.w600,
                      color:
                          textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final book = widget.book;

    return Dialog(

      backgroundColor:
          Colors.transparent,

      insetPadding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),

      child: Container(

        width: double.infinity,

        padding: const EdgeInsets.all(24),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(32),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(
                0.08,
              ),

              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: SingleChildScrollView(

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // ======================
              // HEADER
              // ======================

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [

                  const Text(
                    "Book Request",

                    style: TextStyle(
                      fontSize: 26,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          textPrimary,
                    ),
                  ),

                  GestureDetector(

                    onTap: () {
                      Navigator.pop(
                        context,
                      );
                    },

                    child: Container(

                      padding: const EdgeInsets.all(10),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.close,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // ======================
              // IMAGE + TITLE
              // ======================

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),

                    child: Image.network(
                      book['image'] ?? "",

                      width: 120,
                      height: 165,

                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(
                        top: 8,
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Text(
                            book['title'] ??
                                "No Title",

                            maxLines: 2,
                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style:
                                const TextStyle(
                              fontSize: 22,
                              height: 1.3,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  textPrimary,
                            ),
                          ),

                          const SizedBox(
                              height: 10),

                          Text(
                            book['author'] ??
                                "Unknown Author",

                            style:
                                const TextStyle(
                              color:
                                  primaryColor,
                              fontSize: 15,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ======================
              // DETAILS CARD
              // ======================

              Container(

                padding:
                    const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color:
                      Colors.grey.shade50,

                  borderRadius:
                      BorderRadius.circular(
                    22,
                  ),

                  border: Border.all(
                    color:
                        Colors.grey.shade200,
                  ),
                ),

                child: Column(
                  children: [

                    buildInfo(
                      "ISBN",
                      book['isbn']
                          .toString(),
                    ),

                    buildInfo(
                      "Class",
                      book['className']
                          .toString(),
                    ),

                    buildInfo(
                      "Subject",
                      book['subjectName']
                          .toString(),
                    ),

                    buildInfo(
                      "Available Copies",
                      book['quantity']
                          .toString(),
                    ),

                    buildInfo(
                      "Fine (per Day)",
                      book['finePerDay']
                          .toString(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ======================
              // DATE SECTION
              // ======================

              const Text(
                "Select Issue Period",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                  color:
                      textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              buildDateField(
                title: "Issue Date",

                value: formatDate(
                  issueDate,
                ),

                onTap: () {

                  pickDate(
                    isIssue: true,
                  );
                },
              ),

              const SizedBox(height: 14),

              buildDateField(
                title: "Due Date",

                value: formatDate(
                  dueDate,
                ),

                onTap: () {

                  pickDate(
                    isIssue: false,
                  );
                },
              ),

              const SizedBox(height: 28),

              // ======================
              // BUTTON
              // ======================

              SizedBox(
                width: double.infinity,
                height: 56,

                child: ElevatedButton(

                  style:
                      ElevatedButton.styleFrom(
                    elevation: 0,

                    backgroundColor:
                        primaryColor,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),
                    ),
                  ),

                  onPressed: () {

                    if (issueDate ==
                            null ||
                        dueDate ==
                            null) {

                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(

                        const SnackBar(
                          content: Text(
                            "Please select both dates",
                          ),
                        ),
                      );

                      return;
                    }

                    widget.onConfirm(
                      issueDate!,
                      dueDate!,
                    );

                    Navigator.pop(
                      context,
                    );
                  },

                  child: const Text(
                    "Confirm Request",

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.w600,
                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInfo(
    String label,
    String value,
  ) {

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          SizedBox(
            width: 130,

            child: Text(
              label,

              style:
                  const TextStyle(
                color:
                    textSecondary,
                fontWeight:
                    FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w600,
                fontSize: 14,
                color:
                    textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}