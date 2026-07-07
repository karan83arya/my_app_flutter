import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const primaryColor = Color(0xFF5B2EFF);
const bgColor = Color(0xFFF6F8FC);
const textPrimary = Color(0xFF1E293B);
const textSecondary = Color(0xFF64748B);

class FeeHistoryPage extends StatelessWidget {
  final Map<String, dynamic> student;
  final List<dynamic> logs;

  const FeeHistoryPage({
    super.key,
    required this.student,
    required this.logs,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    double totalPaid = 0;

    for (var log in logs) {
      totalPaid +=
          double.tryParse(log['amount']?.toString() ?? '0') ??
              0;
    }

    final totalAmount =
        double.tryParse(
              student['totalAmount']?.toString() ?? '0',
            ) ??
            0;

    final dueAmount = totalAmount - totalPaid;

    return Scaffold(
      backgroundColor: bgColor,

      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                14,
                18,
                0,
              ),

              child: Row(
                children: [

                  _iconButton(
                    icon:
                        Icons.arrow_back_ios_new_rounded,

                    onTap: () =>
                        Navigator.pop(context),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(
                          "Payment History",

                          style: TextStyle(
                            fontSize:
                                width < 360 ? 22 : 26,

                            fontWeight:
                                FontWeight.w500,

                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
  14,
  18,
  14,
  24,
),

                children: [

                  // TOP CARD
                  Container(
                    padding: const EdgeInsets.all(22),

                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(30),

                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF5B2EFF),
                          Color(0xFF8B5CFF),
                        ],
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: primaryColor
                              .withOpacity(0.25),

                          blurRadius: 20,

                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),

                                decoration: BoxDecoration(
                                  color: Colors.white
                                      .withOpacity(0.18),

                                  borderRadius:
                                      BorderRadius.circular(
                                          30),
                                ),

                                child: const Text(
                                  "Fee Collection",

                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                        FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              Text(
                                student['studentName'] ??
                                    "Student Name",

                                maxLines: 1,

                                overflow:
                                    TextOverflow.ellipsis,

                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize:
                                      width < 360
                                          ? 22
                                          : 28,

                                  fontWeight:
                                      FontWeight.w800,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                student['admissionNo'] ??
                                    "ADM-0001",

                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 18),

                              Row(
                                children: [

                                  _topInfo(
                                    "Class",
                                    student['className'] ??
                                        "-",
                                  ),

                                  const SizedBox(width: 20),

                                  _topInfo(
                                    "Roll No",
                                    student['rollNo'] ??
                                        "-",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        if (width > 340)
                          Container(
                            width: 84,
                            height: 84,

                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.12),

                              borderRadius:
                                  BorderRadius.circular(
                                      24),
                            ),

                            child: const Icon(
                              Icons.account_balance_wallet,
                              color: Colors.white,
                              size: 42,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // SEARCH
                  Row(
                    children: [

                      Expanded(
                        child: Container(
                          height: 48,

                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(
                                    20),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.04),

                                blurRadius: 12,

                                offset:
                                    const Offset(0, 4),
                              ),
                            ],
                          ),

                          child: const Row(
                            children: [

                              Icon(
                                Icons.search_rounded,
                                color: textSecondary,
                              ),

                              SizedBox(width: 12),

                              Expanded(
                                child: TextField(
                                  decoration:
                                      InputDecoration(
                                    hintText:
                                        "Search receipt no...",
                                    border:
                                        InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // SUMMARY
                  GridView.count(
                    shrinkWrap: true,

                    physics:
                        const NeverScrollableScrollPhysics(),

                    crossAxisCount:
                        width < 500 ? 2 : 4,

                    childAspectRatio:
    width < 360 ? 1.28 : 1.38,

                    crossAxisSpacing: 12,

                    mainAxisSpacing: 12,

                    children: [

                      _summaryCard(
                        title: "Total Amount",

                        value:
                            "₹${totalAmount.toStringAsFixed(0)}",

                        color:
                            const Color(0xFFFF7A00),

                        bg:
                            const Color(0xFFFFF4EC),

                        icon:
                            Icons.account_balance_wallet,
                      ),

                      _summaryCard(
                        title: "Paid Amount",

                        value:
                            "₹${totalPaid.toStringAsFixed(0)}",

                        color:
                            const Color(0xFF16A34A),

                        bg:
                            const Color(0xFFF0FDF4),

                        icon:
                            Icons.check_circle_rounded,
                      ),

                      _summaryCard(
                        title: "Due Amount",

                        value:
                            "₹${dueAmount.toStringAsFixed(0)}",

                        color:
                            const Color(0xFFEF4444),

                        bg:
                            const Color(0xFFFEF2F2),

                        icon:
                            Icons.warning_rounded,
                      ),

                      _summaryCard(
                        title: "Transactions",

                        value: logs.length.toString(),

                        color:
                            const Color(0xFF2563EB),

                        bg:
                            const Color(0xFFEFF6FF),

                        icon:
                            Icons.receipt_long_rounded,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // HEADER
                  Row(
                    children: [

                      const Text(
                        "Payment Records",

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),

                      const Spacer(),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),

                        decoration: BoxDecoration(
                          color:
                              primaryColor.withOpacity(
                                  0.08),

                          borderRadius:
                              BorderRadius.circular(
                                  30),
                        ),

                        child: Text(
                          "${logs.length} Records",

                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight:
                                FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // LIST
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(28),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.04),

                          blurRadius: 14,

                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),

                    child: Column(
                      children: List.generate(
                        logs.length,

                        (index) => _paymentTile(
                          logs[index],
                          index == logs.length - 1,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _paymentTile(
    Map<String, dynamic> log,
    bool isLast,
  ) {
    final amount =
        double.tryParse(log['amount']?.toString() ?? '0') ??
            0;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
      ),

      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast
                ? Colors.transparent
                : Colors.grey.shade200,
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // ICON
          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color:
                  primaryColor.withOpacity(0.08),

              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: const Icon(
              Icons.school_rounded,
              color: primaryColor,
            ),
          ),

          const SizedBox(width: 14),

          // CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Text(
                            log['feeHead'] ??
                                "Tuition Fee",

                            maxLines: 1,

                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style: const TextStyle(
                              color: textPrimary,
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            log['receiptNo'] ?? '-',

                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight:
                                  FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Text(
                      "₹${amount.toStringAsFixed(0)}",

                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight:
                            FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: [

                    _miniInfo(
                      Icons.calendar_today_rounded,
                      _formatDate(log['date']),
                    ),

                    _miniInfo(
                      Icons.payments_rounded,
                      log['paymentMode'] ??
                          "Cash",
                    ),
                  ],
                ),

                if ((log['remarks'] ?? '')
                    .toString()
                    .isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.only(
                      top: 12,
                    ),

                    child: Text(
                      log['remarks'],

                      style: const TextStyle(
                        color: textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _miniInfo(
    IconData icon,
    String text,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration: BoxDecoration(
        color: bgColor,

        borderRadius:
            BorderRadius.circular(14),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(
            icon,
            size: 15,
            color: primaryColor,
          ),

          const SizedBox(width: 7),

          Text(
            text,

            style: const TextStyle(
              color: textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _summaryCard({
    required String title,
    required String value,
    required Color color,
    required Color bg,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.04),

            blurRadius: 14,

            offset: const Offset(0, 5),
          ),
        ],
      ),

child: Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    Row(
      children: [

        Container(
          width: 32,
          height: 32,

          decoration: BoxDecoration(
            color: bg,

            borderRadius:
                BorderRadius.circular(14),
          ),

          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,

            maxLines: 2,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              color: textSecondary,
              fontSize: 12,
              fontWeight:
                  FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 18),
    FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,

      child: Text(
        value,

        style: TextStyle(
          color: color,
          fontWeight:
              FontWeight.w800,

          fontSize:
              value.length > 6
                  ? 18
                  : 22,
        ),
      ),
    ),
  ],
),
    );
  }

  static Widget _iconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 48,
      height: 48,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.04),

            blurRadius: 10,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: IconButton(
        onPressed: onTap,

        icon: Icon(
          icon,
          size: 22,
          color: textPrimary,
        ),
      ),
    );
  }

  static Widget _topInfo(
    String title,
    String value,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Text(
          title,

          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,

          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  static String _formatDate(String? date) {
    try {
      return DateFormat("dd MMM yyyy")
          .format(DateTime.parse(date ?? ''));
    } catch (_) {
      return "-";
    }
  }
}