import 'package:flutter/material.dart';

import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF5B2EFF);

const bgColor = Color(0xFFF5F7FB);

const textPrimary = Color(0xFF111827);

const textSecondary = Color(0xFF6B7280);

class ApplyDiscountPage extends StatefulWidget {

  final String studentName;

  final String admissionNo;

  final String className;

  final double totalAmount;

  final double paidAmount;

  final double dueAmount;

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const ApplyDiscountPage({

    super.key,

    required this.studentName,

    required this.admissionNo,

    required this.className,

    required this.totalAmount,

    required this.paidAmount,

    required this.dueAmount,

    required this.menus,

    required this.isLoadingMenus,

    required this.photoUrl,

    required this.userId,

    required this.navigateToPage,

    required this.refreshPhoto,
  });

  @override
  State<ApplyDiscountPage> createState() =>
      _ApplyDiscountPageState();
}

class _ApplyDiscountPageState
    extends State<ApplyDiscountPage> {

  String selectedType = "fixed";

  final TextEditingController amountController =
      TextEditingController();

  final TextEditingController reasonController =
      TextEditingController();

  double existingDiscount = 0;

  double get enteredDiscount {

    if (selectedType == "waiver") {

      return widget.dueAmount;
    }

    return double.tryParse(
          amountController.text,
        ) ??
        0;
  }

  double get calculatedDiscount {

    if (selectedType == "percentage") {

      return (widget.dueAmount * enteredDiscount) /
          100;
    }

    return enteredDiscount;
  }

  double get newDue {

    double due =
        widget.dueAmount - calculatedDiscount;

    if (due < 0) {

      return 0;
    }

    return due;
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

      child: Scaffold(

        backgroundColor: bgColor,

        body: SafeArea(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(16),

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // TITLE
                Row(

                  children: [

                    Container(

                      height: 46,

                      width: 46,

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(16),

                        boxShadow: [

                          BoxShadow(

                            color:
                                Colors.black.withOpacity(
                              0.04,
                            ),

                            blurRadius: 10,

                            offset: const Offset(
                              0,
                              4,
                            ),
                          ),
                        ],
                      ),

                      child: const Center(

                        child: Icon(

                          Icons.percent_rounded,

                          color: primaryColor,

                          size: 26,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Expanded(

                      child: Text(

                        "Apply Discount / Waiver",

                        style: TextStyle(

                          fontSize: 20,

                          fontWeight: FontWeight.bold,

                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // STUDENT CARD
                Container(

                  width: double.infinity,

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(24),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(
                          0.04,
                        ),

                        blurRadius: 10,

                        offset: const Offset(
                          0,
                          4,
                        ),
                      ),
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(

                        widget.studentName,

                        style: const TextStyle(

                          fontSize: 22,

                          fontWeight: FontWeight.bold,

                          color: textPrimary,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(

                        widget.admissionNo,

                        style: const TextStyle(

                          fontSize: 14,

                          color: textSecondary,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(

                        widget.className,

                        style: const TextStyle(

                          fontSize: 14,

                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // SUMMARY CARD
                Container(

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(24),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(
                          0.04,
                        ),

                        blurRadius: 12,

                        offset: const Offset(
                          0,
                          4,
                        ),
                      ),
                    ],
                  ),

                  child: Column(

                    children: [

                      Row(

                        children: [

                          Expanded(

                            child: buildSummaryItem(

                              "Total Fee",

                              "₹${widget.totalAmount.toStringAsFixed(0)}",

                              Colors.black,
                            ),
                          ),

                          Expanded(

                            child: buildSummaryItem(

                              "Paid",

                              "₹${widget.paidAmount.toStringAsFixed(0)}",

                              Colors.green,
                            ),
                          ),

                          Expanded(

                            child: buildSummaryItem(

                              "Current Due",

                              "₹${widget.dueAmount.toStringAsFixed(0)}",

                              Colors.red,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Container(

                        padding:
                            const EdgeInsets.symmetric(

                          horizontal: 18,

                          vertical: 10,
                        ),

                        decoration: BoxDecoration(

                          color: const Color(
                            0xFFFFC107,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),

                        child: Text(

                          "Existing Discount: ₹${existingDiscount.toStringAsFixed(0)}",

                          style: const TextStyle(

                            fontWeight:
                                FontWeight.bold,

                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // FORM CARD
                Container(

                  width: double.infinity,

                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(26),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(
                          0.04,
                        ),

                        blurRadius: 12,

                        offset: const Offset(
                          0,
                          4,
                        ),
                      ),
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      const Text(

                        "Discount Type",

                        style: TextStyle(

                          fontSize: 20,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      buildRadioOption(

                        title:
                            "Fixed Amount (₹)",

                        value: "fixed",
                      ),

                      buildRadioOption(

                        title:
                            "Percentage (%)",

                        value: "percentage",
                      ),

                      buildRadioOption(

                        title:
                            "Full Waiver",

                        value: "waiver",
                      ),

                      const SizedBox(height: 24),

                      if (selectedType !=
                          "waiver") ...[

                        const Text(

                          "Discount Amount *",

                          style: TextStyle(

                            fontSize: 17,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(

                          controller:
                              amountController,

                          keyboardType:
                              TextInputType.number,

                          onChanged: (_) {

                            setState(() {});
                          },

                          decoration: InputDecoration(

                            hintText:
                                selectedType ==
                                        "percentage"
                                    ? "Enter percentage"
                                    : "Enter amount",

                            filled: true,

                            fillColor:
                                Colors.white,

                            contentPadding:
                                const EdgeInsets.symmetric(

                              horizontal: 18,

                              vertical: 18,
                            ),

                            border:
                                OutlineInputBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),

                              borderSide:
                                  BorderSide(

                                color: Colors
                                    .grey
                                    .shade300,
                              ),
                            ),

                            enabledBorder:
                                OutlineInputBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),

                              borderSide:
                                  BorderSide(

                                color: Colors
                                    .grey
                                    .shade300,
                              ),
                            ),

                            focusedBorder:
                                OutlineInputBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),

                              borderSide:
                                  const BorderSide(

                                color:
                                    primaryColor,

                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],

                      // DISCOUNT PREVIEW
                      Container(

                        width: double.infinity,

                        padding:
                            const EdgeInsets.symmetric(

                          horizontal: 16,

                          vertical: 16,
                        ),

                        decoration: BoxDecoration(

                          color: const Color(
                            0xFFF5F1FF,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),

                        child: Row(

                          children: [

                            const Icon(

                              Icons.discount,

                              color: primaryColor,
                            ),

                            const SizedBox(width: 10),

                            Expanded(

                              child: Text(

                                "Discount: ₹${calculatedDiscount.toStringAsFixed(0)}",

                                style:
                                    const TextStyle(

                                  fontWeight:
                                      FontWeight.w600,

                                  color:
                                      primaryColor,

                                  fontSize: 15,
                                ),
                              ),
                            ),

                            Text(

                              "New Due: ₹${newDue.toStringAsFixed(0)}",

                              style:
                                  const TextStyle(

                                color: Colors.orange,

                                fontWeight:
                                    FontWeight.bold,

                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      const Text(

                        "Reason *",

                        style: TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(

                        controller:
                            reasonController,

                        maxLines: 5,

                        decoration: InputDecoration(

                          hintText:
                              "e.g. Merit scholarship, Sibling discount, Financial hardship...",

                          filled: true,

                          fillColor:
                              Colors.white,

                          contentPadding:
                              const EdgeInsets.all(
                            18,
                          ),

                          border:
                              OutlineInputBorder(

                            borderRadius:
                                BorderRadius.circular(
                              18,
                            ),

                            borderSide:
                                BorderSide(

                              color: Colors
                                  .grey
                                  .shade300,
                            ),
                          ),

                          enabledBorder:
                              OutlineInputBorder(

                            borderRadius:
                                BorderRadius.circular(
                              18,
                            ),

                            borderSide:
                                BorderSide(

                              color: Colors
                                  .grey
                                  .shade300,
                            ),
                          ),

                          focusedBorder:
                              OutlineInputBorder(

                            borderRadius:
                                BorderRadius.circular(
                              18,
                            ),

                            borderSide:
                                const BorderSide(

                              color:
                                  primaryColor,

                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(

                        width: double.infinity,

                        height: 58,

                        child: ElevatedButton(

                          onPressed: () {

                            print(
                              "Apply Discount",
                            );
                          },

                          style:
                              ElevatedButton.styleFrom(

                            backgroundColor:
                                const Color(
                              0xFFFFC107,
                            ),

                            elevation: 0,

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                          ),

                          child: const Row(

                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,

                            children: [

                              Icon(

                                Icons.percent,

                                color: Colors.black,

                                size: 26,
                              ),

                              SizedBox(width: 10),

                              Text(

                                "Apply Discount",

                                style: TextStyle(

                                  color: Colors.black,

                                  fontSize: 18,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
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

  Widget buildSummaryItem(

    String title,

    String value,

    Color color,
  ) {

    return Column(

      children: [

        Text(

          title,

          style: const TextStyle(

            color: textSecondary,

            fontSize: 13,
          ),
        ),

        const SizedBox(height: 10),

        Text(

          value,

          textAlign: TextAlign.center,

          style: TextStyle(

            color: color,

            fontSize: 18,

            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget buildRadioOption({

    required String title,

    required String value,
  }) {

    return InkWell(

      onTap: () {

        setState(() {

          selectedType = value;
        });
      },

      child: Row(

        children: [

          Radio<String>(

            value: value,

            groupValue: selectedType,

            activeColor: primaryColor,

            onChanged: (val) {

              setState(() {

                selectedType = val!;
              });
            },
          ),

          Expanded(

            child: Text(

              title,

              style: const TextStyle(

                fontSize: 15,

                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
