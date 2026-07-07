import 'package:flutter/material.dart';

import 'package:my_app/src/widgets/support_header.dart';

import 'package:my_app/src/core/api/api_service.dart';

import 'package:my_app/src/widgets/app_layout.dart';

import 'package:intl/intl.dart';

import 'package:my_app/src/features/library/lib_return_book.dart';

import 'package:my_app/src/widgets/penalty_details_popup.dart';

const primaryColor =
    Color(0xFF5B2EFF);

const textPrimary =
    Color(0xFF1F2937);

const textSecondary =
    Color(0xFF6B7280);

class BookPenaltyPage
    extends StatefulWidget {

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final int? schoolId;

  final Function(String?)
      navigateToPage;

  final VoidCallback
      refreshPhoto;

  const BookPenaltyPage({

    super.key,

    required this.menus,

    required this.isLoadingMenus,

    required this.photoUrl,

    required this.userId,

    required this.schoolId,

    required this.navigateToPage,

    required this.refreshPhoto,
  });

  @override
  State<BookPenaltyPage>
      createState() =>
          _BookPenaltyPageState();
}

class _BookPenaltyPageState
    extends State<BookPenaltyPage> {

  int selectedTab = 0;

  List<dynamic> fines = [];

  List<dynamic> filteredFines =
      [];

  final List<String> tabs = [

    "All",

    "Pending",

    "Partial",

    "Paid",
  ];

  @override
  void initState() {
    super.initState();

    loadFines();
  }

  Future<void> loadFines()
  async {

    try {

      final data =
          await ApiService.getFineTransactions(
        widget.schoolId ?? 0,
      );

      setState(() {

        fines = data;

        filteredFines = data;

      });

    } catch (e) {

      print(
        "FINE LOAD ERROR: $e",
      );
    }
  }

  void filterFines(
    String status,
  ) {

    if (status == "All") {

      setState(() {

        filteredFines = fines;

      });

      return;
    }

    final results =
        fines.where((item) {

      return item[
                  'paymentStatus']
              .toString()
              .toLowerCase() ==
          status.toLowerCase();

    }).toList();

    setState(() {

      filteredFines = results;

    });
  }

  Color getStatusColor(
    String status,
  ) {

    switch (
        status.toLowerCase()) {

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

  String formatDate(
    String? rawDate,
  ) {

    if (rawDate == null ||
        rawDate.isEmpty) {

      return "-";
    }

    try {

      final date =
          DateTime.parse(
        rawDate,
      );

      return DateFormat(
        'd MMM yyyy',
      ).format(date);

    } catch (e) {

      return rawDate;
    }
  }

  Widget buildStatusChip(
    String status,
  ) {

    final color =
        getStatusColor(
      status,
    );

    return Container(

      padding:
          const EdgeInsets
              .symmetric(

        horizontal: 12,
        vertical: 5,
      ),

      decoration:
          BoxDecoration(

        color:
            color.withOpacity(
          0.12,
        ),

        borderRadius:
            BorderRadius
                .circular(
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

  Widget buildFilterChip({

    required int index,

    required IconData icon,

    required String label,
  }) {

    final isSelected =
        selectedTab == index;

    final colors = [

      primaryColor,

      Colors.red,

      Colors.orange,

      Colors.green,
    ];

    return GestureDetector(

      onTap: () {

        setState(() {

          selectedTab = index;

        });

        filterFines(label);
      },

      child: Container(

        padding:
            const EdgeInsets
                .symmetric(

          horizontal: 18,
          vertical: 9,
        ),

        decoration:
            BoxDecoration(

          color: isSelected
              ? colors[index]
              : Colors.white,

          borderRadius:
              BorderRadius
                  .circular(
            20,
          ),

          boxShadow: [

            BoxShadow(

              color: Colors.black
                  .withOpacity(
                0.04,
              ),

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
                  : colors[index],
            ),

            const SizedBox(width: 8),

            Text(

              label,

              style: TextStyle(

                color: isSelected
                    ? Colors.white
                    : textPrimary,

                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFineCard(
    dynamic item,
  ) {

    final status =
        item[
                'paymentStatus'] ??
            "Pending";

    final statusColor =
        getStatusColor(
      status,
    );

    return GestureDetector(

onTap: () {

 showDialog(
  context: context,

  builder: (_) => PenaltyDetailsPopup(
    fine: item,
  ),
);
},

  child: Container(

      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      decoration:
          BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius
                .circular(
          28,
        ),

        border: Border(

          left: BorderSide(

            color: statusColor,

            width: 4,
          ),
        ),

        boxShadow: [

          BoxShadow(

            color: Colors.black
                .withOpacity(
              0.05,
            ),

            blurRadius: 14,

            offset:
                const Offset(
              0,
              6,
            ),
          ),
        ],
      ),

      child: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            Row(

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                ClipRRect(

                  borderRadius:
                      BorderRadius
                          .circular(
                    16,
                  ),

                  child: Image.network(

                    item['bookImage'] ??
                        "https://via.placeholder.com/150",

                    width: 72,

                    height: 105,

                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(
                  width: 14,
                ),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      Row(

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Expanded(

                            child: Column(

  crossAxisAlignment:
      CrossAxisAlignment.start,

  children: [

    Text(

      item['bookTitle'] ??
          "Unknown Book",

      maxLines: 2,

      overflow:
          TextOverflow
              .ellipsis,

      style:
          const TextStyle(

        fontSize: 18,

        fontWeight:
            FontWeight.bold,

        color:
            textPrimary,

        height: 1.2,
      ),
    ),

    const SizedBox(
      height: 4,
    ),

    Row(

      children: [

        Text(
            "Issued By:",
            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style:
                const TextStyle(

              fontSize: 13,

              fontWeight:
                  FontWeight.w600,

              color:
                  Color.fromARGB(255, 109, 109, 109),
            ),
          ),

        const SizedBox(
          width: 5,
        ),

        Expanded(

          child: Text(

            item['issuedBy'] ??
                "Unknown User",

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style:
                const TextStyle(

              fontSize: 13,

              fontWeight:
                  FontWeight.w600,

              color:
                  Color.fromARGB(255, 132, 98, 254),
            ),
          ),
        ),
      ],
    ),
  ],
),
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          buildStatusChip(
                            status,
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(

                        children: [

                          Expanded(

                            child:
                                buildAmountBox(

                              "Actual",

                              "₹${item['actualFine']}",
                            ),
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Expanded(

                            child:
                                buildAmountBox(

                              "Paid",

                              "₹${item['paidAmount']}",
                            ),
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Expanded(

                            child:
                                buildAmountBox(

                              "Due",

                              "₹${item['dueAmount']}",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      Row(

                        children: [

                          Expanded(

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                const Text(

                                  "Payment Type",

                                  style:
                                      TextStyle(

                                    color:
                                        textSecondary,

                                    fontSize:
                                        12,
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(

                                  item['paymentType'] ??
                                      "-",

                                  style:
                                      const TextStyle(

                                    fontWeight:
                                        FontWeight
                                            .w600,

                                    color:
                                        textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .end,

                            children: [

                              const Text(

                                "Fine ID",

                                style:
                                    TextStyle(

                                  color:
                                      textSecondary,

                                  fontSize:
                                      12,
                                ),
                              ),

                              const SizedBox(
                                height: 4,
                              ),

                              Text(

                                "FINE-${item['id'].toString().padLeft(4, '0')}",

                                style:
                                    const TextStyle(

                                  color:
                                      textPrimary,

                                  fontSize:
                                      12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(

                        children: [

                          Icon(

                            Icons.calendar_today,

                            size: 15,

                            color:
                                Colors.grey.shade600,
                          ),

                          const SizedBox(
                            width: 6,
                          ),

                          Text(

                            formatDate(
                              item[
                                  'createdAt'],
                            ),

                            style:
                                const TextStyle(

                              color:
                                  textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 16,
            ),

Row(

  children: [

    Expanded(

      child:
          OutlinedButton.icon(

        style:
            OutlinedButton
                .styleFrom(

          foregroundColor:
              primaryColor,

          side:
              const BorderSide(

            color:
                primaryColor,
          ),

          padding:
              const EdgeInsets.symmetric(
            vertical: 14,
          ),

          shape:
              RoundedRectangleBorder(

            borderRadius:
                BorderRadius.circular(
              16,
            ),
          ),
        ),

        onPressed:
            () async {

          final logs =
              await ApiService
                  .getFineLogs(
            item['id'],
          );

          if (!context.mounted) {
            return;
          }

          showDialog(

            context: context,

            builder: (_) {

              return AlertDialog(

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    24,
                  ),
                ),

                title:
                    const Text(
                  "Fine Logs",
                ),

                content:
                    SizedBox(

                  width:
                      double.maxFinite,

                  child:
                      logs.isEmpty

                          ? const Center(

                              child:
                                  Text(
                                "No Logs Found",
                              ),
                            )

                          : ListView.builder(

                              shrinkWrap:
                                  true,

                              itemCount:
                                  logs.length,

                              itemBuilder:
                                  (_, i) {

                                final log =
                                    logs[i];

                                return Container(

                                  margin:
                                      const EdgeInsets.only(
                                    bottom:
                                        12,
                                  ),

                                  padding:
                                      const EdgeInsets.all(
                                    14,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        Colors.grey.shade100,

                                    borderRadius:
                                        BorderRadius.circular(
                                      18,
                                    ),
                                  ),

                                  child:
                                      Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        "${log['oldStatus']} → ${log['newStatus']}",

                                        style:
                                            const TextStyle(

                                          fontWeight:
                                              FontWeight.bold,

                                          fontSize:
                                              15,
                                        ),
                                      ),

                                      const SizedBox(
                                        height:
                                            10,
                                      ),

                                      Text(
                                        "Action : ${log['actionType']}",
                                      ),

                                      Text(
                                        "Paid : ₹${log['paidAmount']}",
                                      ),

                                      Text(
                                        "Remaining : ₹${log['remainingAmount']}",
                                      ),

                                      Text(
                                        "Date : ${formatDate(log['createdAt'])}",
                                      ),

                                      if (log['remarks'] != null &&
                                          log['remarks']
                                              .toString()
                                              .isNotEmpty)

                                        Padding(

                                          padding:
                                              const EdgeInsets.only(
                                            top:
                                                6,
                                          ),

                                          child:
                                              Text(

                                            "Remarks : ${log['remarks']}",
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
              );
            },
          );
        },

        icon: const Icon(
          Icons.history,
          size: 18,
        ),

        label: const Text(
          "Logs",
        ),
      ),
    ),
const SizedBox(
  width: 12,
),

Expanded(

  child:

      status.toLowerCase() == "paid"

          ? Container(

              padding:
                  const EdgeInsets.symmetric(
                vertical: 8,
              ),

              decoration: BoxDecoration(

                color:
                    Colors.green.withOpacity(
                  0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              alignment: Alignment.center,

              child: const Text(

                "Payment Completed",

                style: TextStyle(

                  color: Colors.green,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            )

          : ElevatedButton.icon(

              style:
                  ElevatedButton.styleFrom(

                backgroundColor:
                    primaryColor,

                foregroundColor:
                    Colors.white,

                elevation: 0,

                padding:
                    const EdgeInsets.symmetric(
                  vertical: 14,
                ),

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
              ),

              onPressed: () async {

                await Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (_) =>
                        ReturnBookPage(

                      book: {
                        "title": item['bookTitle'],
                        "author": item['author'],
                        "image": item['bookImage'],
                        "issueDate": item['issueDate'],
                        "dueDate": item['dueDate'],
                        "requesterName": item['issuedBy'],
                        "mobile": item['mobile'],
                        "emailid": item['emailId'],
                        "finePerDay": item['finePerDay'],
                        "isbn": item['isbn'],
                        "subject": item['subject'],
                        "bookclass": item['bookclass'],
                        "usertype": item['usertype'],
                      },
                      isFinePaymentOnly: true,
                      fineTransaction: item,
                      menus: widget.menus,
                      isLoadingMenus: widget.isLoadingMenus,
                      photoUrl: widget.photoUrl,
                      userId: widget.userId,
                      navigateToPage: widget.navigateToPage,
                      refreshPhoto: widget.refreshPhoto,
                    ),
                  ),
                );
                loadFines();
              },

              icon: const Icon(
                Icons.currency_rupee,
                size: 18,
              ),

              label: const Text("Pay"),
            ),
),

  ],
),
          ],
        ),
      ),
  ),
    );
  }

  Widget buildAmountBox(
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textSecondary,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: textPrimary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,

      child: Container(
        color: const Color(0xFFF5F7FB,),
        child: SafeArea(
          child: Column(
            children: [
SupportHeader(
  topLabel: "Library",
  title: "Book Penalties",
  subtitle: "Track all your library fines, payments and due amounts.",
  imagePath: "assets/images/lib2.png",

  gradientColors: const [
    Color(0xFF5B2EFF),
    Color(0xFF8B5CF6),
  ],
),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    buildFilterChip(
                      index: 0,
                      icon: Icons.apps,
                      label: "All",
                    ),
                    const SizedBox(width: 10),

                    buildFilterChip(
                      index: 1,
                      icon: Icons.pending,
                      label: "Pending",
                    ),

                    const SizedBox(width: 10),

                    buildFilterChip(
                      index: 2,
                      icon: Icons.timelapse,
                      label: "Partial",
                    ),

                    const SizedBox(width: 10),

                    buildFilterChip(
                      index: 3,
                      icon: Icons.check_circle,
                      label: "Paid",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
            
              Expanded(
                child: filteredFines.isEmpty
                        ? const Center(
                            child: Text(
                              "No Penalties Found",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredFines.length,
                            itemBuilder: (_, i) {
                              return buildFineCard(
                                filteredFines[i],
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
