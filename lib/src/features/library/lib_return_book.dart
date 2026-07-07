import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF5B2EFF);

const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class ReturnBookPage extends StatefulWidget {

  final dynamic book;

  final bool isFinePaymentOnly;

  final dynamic fineTransaction;

  final List menus;
  final bool isLoadingMenus;

  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  

  const ReturnBookPage({

    super.key,

    required this.book,

    this.isFinePaymentOnly = false,

    this.fineTransaction,

    required this.menus,
    required this.isLoadingMenus,

    required this.photoUrl,
    required this.userId,

    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<ReturnBookPage> createState() =>
      _ReturnBookPageState();
}

class _ReturnBookPageState
    extends State<ReturnBookPage> {

  final TextEditingController reasonController =
      TextEditingController();

  final TextEditingController amountController =
      TextEditingController();
bool isAmountEditable = true;

double maxPayableAmount = 0;
  final TextEditingController remarkController =
      TextEditingController();

  String disposition = "Complete Pay";

  bool payNow = true;

  double finePerDay = 0;

  int overdueDays = 0;

  double totalFine = 0;

  double finalFine = 0;
  double partialPaidAmount = 0;
  bool isSubmitting = false;

@override
void initState() {

  super.initState();

  finePerDay = double.tryParse(

        widget.book['finePerDay']
            ?.toString() ?? "0",

      ) ??
      0;

  calculateFine();

  if (
    widget.isFinePaymentOnly
) {

  totalFine =
      double.tryParse(

            widget
                .fineTransaction[
                    'dueAmount']
                .toString(),

          ) ??
          0;

  finalFine = totalFine;

  partialPaidAmount =
      totalFine;

  amountController.text =
      totalFine
          .toStringAsFixed(2);

  return;
}
}

  void calculateFine() {

    final dueDateRaw =
        widget.book['dueDate'];

    if (dueDateRaw == null) {

      overdueDays = 0;

      totalFine = 0;

      finalFine = 0;

      return;
    }

    final dueDate =
        DateTime.parse(
      dueDateRaw.toString(),
    );

    final today =
        DateTime.now();

    final normalizedToday =
        DateTime(

      today.year,
      today.month,
      today.day,
    );

    final normalizedDueDate =
        DateTime(

      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    overdueDays =
        normalizedToday
            .difference(
              normalizedDueDate,
            )
            .inDays;

    if (overdueDays < 0) {

      overdueDays = 0;
    }

    totalFine =
        overdueDays * finePerDay;

    finalFine = totalFine;

    amountController.text =
        finalFine.toStringAsFixed(
      2,
    );
  }

  String formatDate(
    String? rawDate,
  ) {

    if (rawDate == null ||
        rawDate.isEmpty) {

      return "-";
    }

    try {

      return DateFormat(
        'd MMM yyyy',
      ).format(
        DateTime.parse(rawDate),
      );

    } catch (e) {

      return rawDate;
    }
  }

  Widget infoRow({

    required String label,
    required String value,

    Color? valueColor,
    FontWeight? fontWeight,

    double labelWidth = 120,

  }) {

    return Padding(

      padding:
          const EdgeInsets.only(
        bottom: 14,
      ),

      child: Row(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          SizedBox(

            width: labelWidth,

            child: Text(

              label,
softWrap: true,
overflow: TextOverflow.ellipsis,
maxLines: 2,
              style: const TextStyle(

                color: textSecondary,
                fontSize: 15,
              ),
            ),
          ),

          Expanded(

            child: Text(

              value,
softWrap: true,
overflow: TextOverflow.ellipsis,
maxLines: 2,
              style: TextStyle(

                color:
                    valueColor ??
                        textPrimary,

                fontWeight:
                    fontWeight ??
                        FontWeight.w600,

                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionCard({

    required Widget child,

  }) {

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          28,
        ),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withOpacity(
              0.04,
            ),

            blurRadius: 12,
          ),
        ],
      ),

      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {

    return AppLayout(

      menus: widget.menus,

      isLoadingMenus:
          widget.isLoadingMenus,

      photoUrl:
          widget.photoUrl,

      userId:
          widget.userId,

      refreshPhoto:
          widget.refreshPhoto,

      navigateToPage:
          widget.navigateToPage,

      child: Container(

        color:
            const Color(0xFFF5F7FB),

        child: SafeArea(

          child: Column(

                  children: [

                    Expanded(

                      child:
                          SingleChildScrollView(

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),

                        child: Column(

                          children: [

                            /// BOOK DETAILS

                            sectionCard(

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  const Row(

                                    children: [

                                      Icon(
                                        Icons.menu_book_rounded,
                                        color:
                                            primaryColor,
                                      ),

                                      SizedBox(width: 10),

                                      Text(

                                        "Book Details",

                                        style: TextStyle(

                                          fontSize: 22,

                                          fontWeight:
                                              FontWeight.bold,

                                          color:
                                              primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                    height: 20,
                                  ),

                                  Row(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      ClipRRect(

                                        borderRadius:
                                            BorderRadius.circular(
                                          18,
                                        ),

                                        child: widget.book['image'] != null &&
        widget.book['image']
            .toString()
            .isNotEmpty

    ? Image.network(

        widget.book['image'],

        width: 95,
        height: 140,

        fit: BoxFit.cover,

        errorBuilder:
            (_, __, ___) {

          return Container(

            width: 95,
            height: 140,

            color:
                Colors.grey.shade200,

            child: const Icon(
              Icons.menu_book,
              size: 40,
            ),
          );
        },
      )

    : Container(

        width: 95,
        height: 140,

        decoration: BoxDecoration(

  color:
      Colors.grey.shade200,

  borderRadius:
      BorderRadius.circular(18),
),

        child: const Icon(
          Icons.menu_book,
          size: 40,
        ),
      ),
                                      ),

                                      const SizedBox(
                                        width: 16,
                                      ),

                                      Expanded(

                                        child: Column(

                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [

                                            Text(

  widget.book['title'] ??
      "-",

  maxLines: 2,

  overflow:
      TextOverflow.ellipsis,

  style:
      const TextStyle(

                                                fontSize: 24,

                                                fontWeight:
                                                    FontWeight.bold,

                                                color:
                                                    textPrimary,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: 8,
                                            ),

                                            Text(

                                              widget.book['author'] ??
                                                  "-",

                                              maxLines: 1,

                                              overflow: TextOverflow.ellipsis,

                                              style:
                                                  const TextStyle(

                                                color:
                                                    primaryColor,

                                                fontSize: 18,

                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: 18,
                                            ),

                                            infoRow(
                                              labelWidth: 90,
                                              label: "ISBN",
                                              value:
                                                  widget.book['isbn'] ??
                                                      "-",
                                            ),

                                            infoRow(
                                              labelWidth: 90,
                                              label: "Subject",
                                              value:
                                                  (widget.book['subject']
                                                            ?.toString() ??
                                                      "")
                                                        .isNotEmpty

                                                    ? widget.book['subject']
                                                        .toString()

                                                    : "-"
                                            ),

                                            infoRow(
                                              labelWidth: 90,
                                              label: "Class",
                                              value:
                                                  (widget.book['bookclass']
                                                      ?.toString() ??
                                                  "")
                                                  .isNotEmpty

                                              ? widget.book['bookclass']
                                                  .toString()

                                              : "-"
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            /// REQUESTER DETAILS

                            sectionCard(

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  const Row(

                                    children: [

                                      Icon(
                                        Icons.person,
                                        color:
                                            primaryColor,
                                      ),

                                      SizedBox(width: 10),

                                      Text(

                                        "Requester Details",

                                        style: TextStyle(

                                          fontSize: 22,

                                          fontWeight:
                                              FontWeight.bold,

                                          color:
                                              primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                    height: 20,
                                  ),

                                  infoRow(
                                    label: "Name",
                                    value:
                                        widget.book['requesterName'] ??
                                            "-",
                                  ),

                                  infoRow(
                                    label: "User Type",
                                    value:
                                        widget.book['usertype'] ??
                                            "-",
                                  ),

                                  infoRow(
                                    label: "Mobile",
                                    value:
                                        widget.book['mobile'] ??
                                            "-",
                                  ),

                                  infoRow(
                                    label: "Email",
                                    value:
                                        widget.book['emailid'] ??
                                            "-",
                                  ),
                                ],
                              ),
                            ),

                            /// RETURN DETAILS

                            sectionCard(

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  const Row(

                                    children: [

                                      Icon(
                                        Icons.calendar_month,
                                        color:
                                            primaryColor,
                                      ),

                                      SizedBox(width: 10),

                                      Text(

                                        "Return Information",

                                        style: TextStyle(

                                          fontSize: 22,

                                          fontWeight:
                                              FontWeight.bold,

                                          color:
                                              primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                    height: 20,
                                  ),

                                  infoRow(
                                    label: "Issued On",

                                    value: formatDate(
                                      widget.book['issueDate'],
                                    ),
                                  ),

                                  infoRow(
                                    label: "Due Date",

                                    value: formatDate(
                                      widget.book['dueDate'],
                                    ),
                                  ),

                                  infoRow(
                                    label:
                                        "Actual Return",

                                    value:
                                        DateFormat(
                                      'd MMM yyyy',
                                    ).format(
                                      DateTime.now(),
                                    ),
                                  ),

                                  infoRow(

                                    label:
                                        "Days Overdue",

                                    value:
                                        overdueDays.toString(),

                                    valueColor:
                                        overdueDays > 0

                                            ? Colors.red

                                            : Colors.green,
                                  ),
                                ],
                              ),
                            ),

                            if (overdueDays > 0)

                              sectionCard(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                  children: [

                                    const Row(

                                      children: [

                                        Icon(
                                          Icons.currency_rupee,
                                          color: Colors.red,
                                        ),

                                        SizedBox(width: 10),

                                        Text(

                                          "Fine Handling",

                                          style: TextStyle(

                                            fontSize: 22,

                                            fontWeight:
                                                FontWeight.bold,

                                            color:
                                                Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(
                                      height: 22,
                                    ),

                                    infoRow(

                                      label:
                                          "Fine Per Day",

                                      value:
                                          "₹ ${finePerDay.toStringAsFixed(2)}",
                                    ),

                                    infoRow(

                                      label:
                                          "Total Fine",

                                      value:
                                          "₹ ${totalFine.toStringAsFixed(2)}",

                                      valueColor:
                                          Colors.red,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),

const SizedBox(
  height: 18,
),

const Text(

  "Fine Disposition",

  style: TextStyle(

    fontWeight:
        FontWeight.w700,

    color:
        textPrimary,
  ),
),

const SizedBox(
  height: 10,
),

DropdownButtonFormField(

  initialValue:
      disposition,

  decoration:
      InputDecoration(

    filled: true,

    fillColor:
        Colors.grey.shade100,

    border:
        OutlineInputBorder(

      borderRadius:
          BorderRadius.circular(
        18,
      ),

      borderSide:
          BorderSide.none,
    ),
  ),

  items: [

    "Complete Pay",
    "Compromise Pay",
    "Exempted Pay",
    "Partial Pay",

  ].map((e) {

    return DropdownMenuItem(

      value: e,

      child: Text(e),
    );
  }).toList(),

  onChanged: (v) {

    setState(() {

      disposition =
          v.toString();

final remainingAmount =

    widget.isFinePaymentOnly

        ? double.tryParse(

              widget
                  .fineTransaction[
                      'dueAmount']
                  .toString(),

            ) ??
            0

        : totalFine;

maxPayableAmount =
    remainingAmount;


/// COMPLETE PAY

if (disposition ==
    "Complete Pay") {

  isAmountEditable =
      false;

  finalFine =
      remainingAmount;

  amountController.text =

      remainingAmount
          .toStringAsFixed(2);
}

/// EXEMPTED PAY

else if (disposition ==
    "Exempted Pay") {

  isAmountEditable =
      false;

  finalFine = 0;

  partialPaidAmount = 0;

  amountController.text =
      "0";
}

/// COMPROMISE PAY

else if (disposition ==
    "Compromise Pay") {

  isAmountEditable =
      true;

  final compromiseAmount =

      remainingAmount / 2;

  finalFine =
      compromiseAmount;

  amountController.text =

      compromiseAmount
          .toStringAsFixed(2);
}

/// PARTIAL PAY

else {

  isAmountEditable =
      true;

  partialPaidAmount =
      remainingAmount;

  amountController.text =

      remainingAmount
          .toStringAsFixed(2);
}
    });
  },
),

const SizedBox(
  height: 18,
),

if (

    disposition ==
        "Compromise Pay" ||

    disposition ==
        "Exempted Pay"

)

Column(

  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    const Text(

      "Reason",

      style: TextStyle(

        fontWeight:
            FontWeight.w700,
      ),
    ),

    const SizedBox(
      height: 10,
    ),

    TextField(

      controller:
          reasonController,

      maxLines: 3,

      decoration:
          InputDecoration(

        hintText:
            "Enter reason...",

        filled: true,

        fillColor:
            Colors.grey.shade100,

        border:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    ),
  ],
),

const SizedBox(
  height: 5,
),

if (

    disposition ==
        "Compromise Pay" ||

    disposition ==
        "Partial Pay" ||

    disposition ==
        "Exempted Pay"

)

Column(

  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    const Text(

      "Payable Amount",

      style: TextStyle(

        fontWeight:
            FontWeight.w700,
      ),
    ),

    const SizedBox(
      height: 10,
    ),

    TextField(

      controller:
          amountController,

      keyboardType:
          TextInputType.number,

enabled:
    isAmountEditable,

onChanged: (
  value,
) {

  final enteredAmount =

      double.tryParse(
            value,
          ) ??
          0;

  if (enteredAmount >
      maxPayableAmount) {

    amountController.text =

        maxPayableAmount
            .toStringAsFixed(2);

    amountController.selection =
        TextSelection.fromPosition(

      TextPosition(

        offset:
            amountController
                .text
                .length,
      ),
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(

        content: Text(

          "Cannot pay more than ₹${maxPayableAmount.toStringAsFixed(2)}",
        ),
      ),
    );

    return;
  }

  setState(() {

    if (disposition ==
        "Partial Pay") {

      partialPaidAmount =
          enteredAmount;

    } else {

      finalFine =
          enteredAmount;
    }
  });
},

      decoration:
          InputDecoration(

        prefixText:
            "₹ ",

        filled: true,

        fillColor:
            Colors.grey.shade100,

        border:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    ),
  ],
),

const SizedBox(
  height: 5,
),

Column(

  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    const Text(
      "Remark",
      style: TextStyle(
        fontWeight:
            FontWeight.w700,
      ),
    ),

    const SizedBox(
      height: 10,
    ),

    TextField(

      controller:
          remarkController,

      maxLines: 3,

      decoration:
          InputDecoration(

        hintText:
            "Enter additional remark...",

        filled: true,

        fillColor:
            Colors.grey.shade100,

        border:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    ),
  ],
),
const SizedBox(
  height: 18,
),

CheckboxListTile(

  value:
      widget.isFinePaymentOnly
          ? true
          : payNow,

  activeColor:
      primaryColor,

  contentPadding:
      EdgeInsets.zero,

  title: const Text(

    "Pay Now",

    style: TextStyle(
      fontWeight:
          FontWeight.w600,
    ),
  ),

  subtitle: Text(

    widget.isFinePaymentOnly

        ? "Fine payment is required for this action"

        : payNow

            ? "Fine will be collected immediately"

            : "Fine payment will remain pending",

    style: const TextStyle(
      color: textSecondary,
    ),
  ),

  onChanged:

      widget.isFinePaymentOnly

          ? null

          : (v) {

              setState(() {

                payNow =
                    v ?? false;
              });
            },
),

Container(

  width: double.infinity,

  padding:
      const EdgeInsets.all(16),

  decoration: BoxDecoration(

    color:
        Colors.grey.shade100,

    borderRadius:
        BorderRadius.circular(18),
  ),

  child: Column(

    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      const Text(

        "Current Payable Amount",

        style: TextStyle(

          color:
              textSecondary,
        ),
      ),

      const SizedBox(
        height: 6,
      ),

      Text(

        disposition ==
        "Partial Pay"

    ? "₹ ${partialPaidAmount.toStringAsFixed(2)}"

    : "₹ ${finalFine.toStringAsFixed(2)}",

        style: const TextStyle(

          fontSize: 28,

          fontWeight:
              FontWeight.bold,

          color:
              primaryColor,
        ),
      ),
    ],
  ),
),

                                  ],
                                ),
                              ),

                            const SizedBox(
                              height: 10,
                            ),

                            SizedBox(

                              width: double.infinity,
                              height: 60,

                              child: ElevatedButton(

                                style:
                                    ElevatedButton.styleFrom(

                                  backgroundColor:
                                      primaryColor,

                                  shape:
                                      RoundedRectangleBorder(

                                    borderRadius:
                                        BorderRadius.circular(
                                      20,
                                    ),
                                  ),
                                ),

                                onPressed:

isSubmitting

? null

: () async {

                                  try {
                                    setState(() {
                                      isSubmitting = true;
                                    });

double payableFine =
    finalFine;

double paidAmount = 0;

double dueAmount = 0;

String paymentStatus =
    "Pending";

/// COMPLETE PAY

if (disposition ==
    "Complete Pay") {

  payableFine =
      totalFine;

  paidAmount =

      payNow
          ? totalFine
          : 0;

  dueAmount =
      payNow
          ? 0
          : totalFine;

  paymentStatus =

      payNow
          ? "Paid"
          : "Pending";
}

/// COMPROMISE PAY

else if (disposition ==
    "Compromise Pay") {

  payableFine =
      finalFine;

  paidAmount =

      payNow
          ? finalFine
          : 0;

  /// ALWAYS CLOSE FINE

  dueAmount = 0;

  paymentStatus =
      "Paid";
}

/// EXEMPTED PAY

else if (disposition ==
    "Exempted Pay") {

  payableFine = 0;

  paidAmount = 0;

  /// ALWAYS CLOSE FINE

  dueAmount = 0;

  paymentStatus =
      "Paid";
}

/// PARTIAL PAY

else if (disposition ==
    "Partial Pay") {

  payableFine =
      totalFine;

  paidAmount =

      payNow
          ? partialPaidAmount
          : 0;

  dueAmount =
      totalFine -
          paidAmount;

  paymentStatus =

      dueAmount <= 0

          ? "Paid"

          : "Partial";
}

bool success = false;

if (
    widget.isFinePaymentOnly
) {

  success =
      await ApiService.payFine(

    fineTransactionId:

        int.tryParse(

          widget
              .fineTransaction['id']
              .toString(),

        ) ??
        0,

    paidAmount:

        disposition ==
                "Partial Pay"

            ? partialPaidAmount

            : finalFine,

    paymentType:
        disposition,

    remarks:
        remarkController.text
            .trim(),

    updatedBy:
        widget.userId ?? 0,
  );

} else {

  success =
      await ApiService
          .returnBook(

    issueId:

        int.tryParse(

              widget.book['id']
                  .toString(),

            ) ??
            0,

    updatedBy:
        widget.userId ?? 0,

    userId:

        int.tryParse(

              widget.book['userId']
                  .toString(),

            ) ??
            0,

    actualFine:
        totalFine,

    payableFine:
        payableFine,

    paidAmount:
        paidAmount,

    dueAmount:
        dueAmount,

    paymentType:
        disposition,

    paymentStatus:
        paymentStatus,

    reason:
        reasonController.text
            .trim(),

    remarks:
        remarkController.text
            .trim(),
  );
}
                                    if (success) {

                                      if (mounted) {

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(

                                          SnackBar(

                                            content: Text(
                                              widget.isFinePaymentOnly
                                                ? "Fine Payment Submitted"
                                                : "Book Returned Successfully"
                                            ),
                                          ),
                                        );
setState(() {

  isSubmitting = false;
});
                                        Navigator.pop(
                                          context,
                                          true,
                                        );
                                      }
                                    }

                                  } catch (e) {
setState(() {

  isSubmitting = false;
});
                                    print(e);

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(

                                      SnackBar(
                                        content: Text(
                                          e.toString(),
                                        ),
                                      ),
                                    );
                                  }
                                },

                                child:

isSubmitting

? const SizedBox(

    width: 24,
    height: 24,

    child:
        CircularProgressIndicator(

      color: Colors.white,
      strokeWidth: 3,
    ),
  )

: Row(

                                  mainAxisAlignment:
                                      MainAxisAlignment.center,

                                  children: [

                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                    ),

                                    SizedBox(width: 12),

                                    Text(

                                      widget.isFinePaymentOnly
                                        ? "Submit Payment"
                                        : "Confirm Return",
                                      style: TextStyle(

                                        fontSize: 18,

                                        fontWeight:
                                            FontWeight.bold,

                                        color:
                                            Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 30,
                            ),
                          ],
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
