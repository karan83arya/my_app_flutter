import 'package:flutter/material.dart';

import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/features/library/lib_request_newbook.dart';
import 'package:my_app/src/widgets/manage_book_request_popup.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class RequestBookPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int? schoolId;

  const RequestBookPage({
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
  State<RequestBookPage> createState() =>
      _RequestBookPageState();
}

class _RequestBookPageState
    extends State<RequestBookPage> {

  int selectedTab = 0;

  List<dynamic> requests = [];
  List<dynamic> filteredRequests = [];

  final List<String> tabs = [
    "All",
    "Pending",
    "Approved",
    "Granted",
    "Returned",
    "Rejected",
  ];

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  Future<void> loadRequests() async {

    try {

      final data =
          await ApiService.getBookRequests(
        widget.userId ?? 0,
      );

      setState(() {

        requests = data;
        filteredRequests = data;

      });

    } catch (e) {

      print("REQUEST LOAD ERROR: $e");
    }
  }

  void filterRequests(String status) {

    if (status == "All") {

      setState(() {

        filteredRequests = requests;

      });

      return;
    }

    final results = requests.where((item) {

      return item['status']
          .toString()
          .toLowerCase() ==
          status.toLowerCase();

    }).toList();

    setState(() {

      filteredRequests = results;

    });
  }

  Color getStatusColor(String status) {

    switch (status.toLowerCase()) {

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

  String formatDate(String? rawDate) {

  if (rawDate == null || rawDate.isEmpty) {
    return "-";
  }

  try {

    final date = DateTime.parse(rawDate);

    return DateFormat(
      'd MMMM yyyy',
    ).format(date);

  } catch (e) {

    return rawDate;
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
      vertical: 5,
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

  Widget buildFilterChip({
    required int index,
    required IconData icon,
    required String label,
  }) {

    final isSelected =
        selectedTab == index;

    final colors = [
      primaryColor,
      Colors.orange,
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.red,
    ];

    return GestureDetector(
      onTap: () {

        setState(() {

          selectedTab = index;

        });

        filterRequests(label);
      },

      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),

        decoration: BoxDecoration(
          color: isSelected
              ? colors[index]
              : Colors.white,

          borderRadius:
              BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(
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

  Widget buildRequestCard(dynamic item) {

    final status =
        item['status'] ?? "Pending";

    final statusColor =
        getStatusColor(status);

return GestureDetector(

  onTap: () {

    showDialog(

      context: context,

builder: (_) =>
    ManageBookRequestPopup(

  book: item,

  menus: widget.menus,
  isLoadingMenus: widget.isLoadingMenus,

  photoUrl: widget.photoUrl,
  userId: widget.userId,

  navigateToPage: widget.navigateToPage,
  refreshPhoto: widget.refreshPhoto,

  isUserView: true,

        onCancelRequest: () async {

          await ApiService
              .deleteBookRequest(
            item['id'],
          );

          await loadRequests();

          if (context.mounted) {

            ScaffoldMessenger.of(
                    context)
                .showSnackBar(

              const SnackBar(

                content: Text(
                  "Request Cancelled",
                ),
              ),
            );
          }
        },
      ),
    );
  },

  child: Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(28),

        border: Border(
          left: BorderSide(
            color: statusColor,
            width: 4,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(
              0.05,
            ),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Padding(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),

                  child: Image.network(
                    item['image'] ??
                        "https://via.placeholder.com/150",

                    width: 72,
                    height: 105,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(width: 14),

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
                            child: Text(
                              item['title'] ??
                                  "No Title",

                              maxLines: 2,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style:
                                  const TextStyle(
                                fontSize: 18,
                                fontWeight:FontWeight.bold,
                                color: textPrimary,
                                height: 1.2,
                              ),
                            ),
                          ),

                          const SizedBox(
                              width: 10),

                          buildStatusChip(
                            status,
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "${item['author'] ?? "Unknown"}",
                        style: const TextStyle(
                          color: textSecondary,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Requested On",
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 12,
                                  ),
                                ),

                                const SizedBox(height:4),

                                Text(
                                  formatDate(
                                    item['createdAt'],
                                  ),
                                  style: const TextStyle(
                                    color: textPrimary,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("Request ID",
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text("REQ-${item['id'].toString().padLeft(4, '0')}",
                                style: const TextStyle(
                                  color: textPrimary,
                                  fontSize: 12,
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

const SizedBox(height: 12),

Row(

  mainAxisAlignment:
      MainAxisAlignment.end,

  children: [

    OutlinedButton.icon(

      style:
          OutlinedButton.styleFrom(

        foregroundColor:
            primaryColor,

        side: const BorderSide(
          color: primaryColor,
        ),

        shape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(
            14,
          ),
        ),
      ),

      onPressed: () async {

        final logs =
            await ApiService
                .getBookIssueLogs(
          item['id'],
        );

        if (!context.mounted) {
          return;
        }

        showDialog(

          context: context,

          builder: (_) {

            return AlertDialog(

              title: const Text(
                "Request History",
              ),

              content: SizedBox(

                width: double.maxFinite,

                child: logs.isEmpty

                    ? const Center(
                        child: Text(
                          "No Logs Found",
                        ),
                      )

                    : ListView.builder(

                        shrinkWrap: true,

                        itemCount:
                            logs.length,

                        itemBuilder:
                            (_, i) {

                          final log =
                              logs[i];

                          return ListTile(

                            leading: Icon(
                              Icons.history,
                              color:
                                  getStatusColor(
                                log['status'],
                              ),
                            ),

                            title: Text(
                              log['status'],
                            ),

                            subtitle: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                Text(
                                  formatDate(
                                    log[
                                        'createdAt'],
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
  ],
),

          ],
        ),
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

      floatingActionButton:
          CustomFloatingButton(
        label: "Request Book",
        icon: Icons.add,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestNewBookPage(
                menus: widget.menus,
                isLoadingMenus:
                    widget.isLoadingMenus,
                photoUrl: widget.photoUrl,
                userId: widget.userId,
                schoolId: widget.schoolId,
                navigateToPage:
                    widget.navigateToPage,
                refreshPhoto:
                    widget.refreshPhoto,
              ),
            ),
          );
        },
      ),

      child: Container(
        color: const Color(
          0xFFF5F7FB,
        ),

        child: Column(
          children: [
            SupportHeader(
              topLabel: "Library",
              title: "Book Requests",
              subtitle:"Track all your requested books and monitor their status.",
              imagePath:"assets/images/lib2.png",
              gradientColors: const [
                Color(0xFF5B2EFF),
                Color(0xFF9D6BFF),
              ],
            ),

            const SizedBox(height: 0),

            SizedBox(
              height: 45,

              child: ListView(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                ),

                scrollDirection:
                    Axis.horizontal,

                children: [

                  buildFilterChip(
                    index: 0,
                    icon: Icons.grid_view_rounded,
                    label: "All",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 1,
                    icon: Icons.access_time,
                    label: "Pending",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 2,
                    icon: Icons.check_circle_outline,
                    label: "Approved",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 3,
                    icon: Icons.check_circle_outline,
                    label: "Granted",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 4,
                    icon: Icons.check_circle_outline,
                    label: "Returned",
                  ),

                  const SizedBox(width: 10),
                  buildFilterChip(
                    index: 5,
                    icon: Icons.cancel_outlined,
                    label: "Rejected",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: filteredRequests
                      .isEmpty
                  ? const Center(
                      child: Text(
                        "No Requests Found",
                      ),
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 16,
                      ),

                      itemCount:
                          filteredRequests
                              .length,

                      itemBuilder:
                          (context, index) {

                        return buildRequestCard(
                          filteredRequests[
                              index],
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
