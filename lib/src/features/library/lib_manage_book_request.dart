import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/manage_book_request_popup.dart';
import 'package:my_app/src/features/library/lib_return_book.dart';


const primaryColor = Color(0xFF5B2EFF);

const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class ManageBookRequestsPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;

  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;
  final String? initialStatus;
  final int? schoolId;

  const ManageBookRequestsPage({

    super.key,

    required this.menus,
    required this.isLoadingMenus,

    required this.photoUrl,
    required this.userId,

    required this.navigateToPage,
    required this.refreshPhoto,
    required this.schoolId,
    this.initialStatus,
  });

  @override
  State<ManageBookRequestsPage> createState() =>
      _ManageBookRequestsPageState();
}

class _ManageBookRequestsPageState
    extends State<ManageBookRequestsPage> {

  int selectedTab = 0;

  List<dynamic> requests = [];
  List<dynamic> filteredRequests = [];

  final searchController =
      TextEditingController();

final List<String> tabs = [

  "All",
  "Pending",
  "Approved",
  "Granted",
  "Rejected",
  "Returned",
];

@override
void initState() {

  super.initState();

  if (widget.initialStatus != null) {

    selectedTab =
        tabs.indexOf(widget.initialStatus!);

    if (selectedTab == -1) {

      selectedTab = 0;
    }
  }

  loadRequests();
}

Future<void> loadRequests() async {

  try {

    final data =
        await ApiService.getAllBookRequests(
  widget.schoolId!,
);

    setState(() {

      requests = data;

      filteredRequests = data;
    });

    if (widget.initialStatus != null) {

      filterRequests(widget.initialStatus!);
    }

  } catch (e) {

    print(
      "LOAD REQUEST ERROR: $e",
    );
  }
}

  void filterRequests(
    String status,
  ) {

    List<dynamic> result = requests;

    if (status != "All") {

      result = result.where((item) {

        return item['status']
            .toString()
            .toLowerCase() ==
            status.toLowerCase();

      }).toList();
    }

    final search =
        searchController.text
            .trim()
            .toLowerCase();

    if (search.isNotEmpty) {

      result = result.where((item) {

        final splitData =
            (item['title'] ?? "")
                .split("|||");

        final title =
            splitData.isNotEmpty
                ? splitData[0]
                : "";

        final student =
            splitData.length > 1
                ? splitData[1]
                : "";

        return title
                .toLowerCase()
                .contains(search) ||
            student
                .toLowerCase()
                .contains(search) ||
            item['id']
                .toString()
                .contains(search);

      }).toList();
    }

    setState(() {

      filteredRequests = result;

    });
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
        getStatusColor(status);

    return Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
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
      Colors.red,
      Colors.purple,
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
              BorderRadius.circular(
            20,
          ),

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

            const SizedBox(
              width: 8,
            ),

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

  Future<void> updateStatus({

    required int requestId,
    required String status,

  }) async {

    try {

      await ApiService
          .updateBookRequestStatus(

        requestId: requestId,
        status: status,
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          content: Text(
            "Request $status",
          ),
        ),
      );

      loadRequests();

    } catch (e) {

      print(e);
    }
  }

  Widget buildActionButtons(
    dynamic item,
  ) {

    final status =
        item['status']
            .toString()
            .toLowerCase();

    if (status == "pending") {

      return Row(

        children: [

          Expanded(

            child: OutlinedButton(

              style:
                  OutlinedButton.styleFrom(

                side: const BorderSide(
                  color: Colors.blue,
                ),

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
              ),

              onPressed: () {

                updateStatus(

                  requestId:
                      item['id'],

                  status:
                      "Approved",
                );
              },

              child: const Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Icon(
                    Icons.check,
                    color: Colors.blue,
                  ),

                  SizedBox(width: 8),

                  Text(

                    "Approve",

                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(

            child: OutlinedButton(

              style:
                  OutlinedButton.styleFrom(

                side: const BorderSide(
                  color: Colors.red,
                ),

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
              ),

              onPressed: () {

                updateStatus(

                  requestId:
                      item['id'],

                  status:
                      "Rejected",
                );
              },

              child: const Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Icon(
                    Icons.close,
                    color: Colors.red,
                  ),

                  SizedBox(width: 8),

                  Text(

                    "Reject",

                    style: TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (status == "approved") {

      return SizedBox(

        width: double.infinity,
        height: 44,

        child: OutlinedButton(

          style:
              OutlinedButton.styleFrom(

            side: const BorderSide(
              color: Colors.green,
            ),

            shape:
                RoundedRectangleBorder(

              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
          ),

          onPressed: () {

            updateStatus(

              requestId:
                  item['id'],

              status: "Granted",
            );
          },

          child: const Row(

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [

              Icon(
                Icons.menu_book_rounded,
                color: Colors.green,
              ),

              SizedBox(width: 8),

              Text(

                "Issue Book",

                style: TextStyle(

                  color: Colors.green,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

if (status == "granted") {

  return SizedBox(

    width: double.infinity,
    height: 44,

    child: OutlinedButton(

      style: OutlinedButton.styleFrom(

        side: const BorderSide(
          color: Colors.purple,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      onPressed: () async {

        await Navigator.push(

          context,

          MaterialPageRoute(
            builder: (_) => ReturnBookPage(
              book: {

  "id": item['id'],

  "title": item['title'],
  "author": item['author'],
  "image": item['image'],

  "isbn": item['isbn'],

  "issueDate": item['issueDate'],
  "dueDate": item['dueDate'],

  "finePerDay": item['finePerDay'],

  "requesterName":
      item['requesterName'],

  "mobile":
      item['requesterMobile'],

  "emailid":
      item['requesterEmail'],

  "usertype":
      item['requesterType'],

  "subject":
      item['subjectName'],

  "bookclass":
      item['bookClassName'],
},
              menus: widget.menus,
              isLoadingMenus: widget.isLoadingMenus,
              photoUrl: widget.photoUrl,
              userId: widget.userId,
              navigateToPage: widget.navigateToPage,
              refreshPhoto: widget.refreshPhoto,
            ),
          ),
        );

        loadRequests();
      },

      child: const Row(

        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Icon(
            Icons.assignment_return,
            color: Colors.purple,
          ),

          SizedBox(width: 8),

          Text(
            "Return Book",

            style: TextStyle(
              color: Colors.purple,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

    return const SizedBox.shrink();
  }

  Widget buildRequestCard(
    dynamic item,
  ) {

    final status =
        item['status'] ??
            "Pending";

    final statusColor =
        getStatusColor(status);

    final title =
        item['title'] ?? "No Title";

    final userName =
        item['requesterName'] ??
        "Unknown User";

return GestureDetector(

  onTap: () {

  showDialog(

    context: context,

builder: (_) => ManageBookRequestPopup(

  book: item,

  menus: widget.menus,
  isLoadingMenus: widget.isLoadingMenus,

  photoUrl: widget.photoUrl,
  userId: widget.userId,

  navigateToPage: widget.navigateToPage,
  refreshPhoto: widget.refreshPhoto,

  onStatusUpdate: (
  newStatus,
) {

  updateStatus(

    requestId: item['id'],

    status: newStatus,
  );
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
            BorderRadius.circular(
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

            color:
                Colors.black.withOpacity(
              0.05,
            ),

            blurRadius: 14,

            offset:
                const Offset(0, 6),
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
                  CrossAxisAlignment
                      .start,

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

                            child: Text(

                              title,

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
                        height: 8,
                      ),

                      Text(

                        item['author'] ??
                            "Unknown",

                        style:
                            const TextStyle(

                          color:
                              textSecondary,

                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Row(

                        children: [

                          const Icon(

                            Icons.person_outline,

                            size: 18,

                            color:
                                textSecondary,
                          ),

                          const SizedBox(
                            width: 6,
                          ),

                          Expanded(

                            child: Text(

                              userName,

                              style:
                                  const TextStyle(

                                color:
                                    textPrimary,

                                fontSize: 15,

                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Row(

                        children: [

                          const Icon(

                            Icons.calendar_today_outlined,

                            size: 16,

                            color:
                                textSecondary,
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Text(

                            formatDate(
                              item['createdAt'],
                            ),

                            style:
                                const TextStyle(
                              color:
                                  textPrimary,
                            ),
                          ),

                          const Spacer(),

                          Container(

                            padding:
                                const EdgeInsets.symmetric(

                              horizontal: 12,
                              vertical: 6,
                            ),

                            decoration: BoxDecoration(

                              color:
                                  primaryColor.withOpacity(
                                0.08,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                20,
                              ),
                            ),

                            child: Text(

                              "REQ-${item['id'].toString().padLeft(4, '0')}",

                              style:
                                  const TextStyle(

                                color:
                                    primaryColor,

                                fontWeight:
                                    FontWeight.w700,

                                fontSize: 12,
                              ),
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
              height: 18,
            ),

            buildActionButtons(
              item,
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
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,

      child: Container(
        color: const Color(0xFFF5F7FB),
        child: Column(
          children: [
            SupportHeader(
              topLabel: "Library",
              title: "Manage Requests",
              subtitle: "Manage and review all book requests from students.",
              imagePath:"assets/images/lib2.png",
              gradientColors: const [
                Color(0xFF5B2EFF),
                Color(0xFF9D6BFF),
              ],
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                scrollDirection: Axis.horizontal,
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
                    icon: Icons.menu_book_rounded,
                    label: "Granted",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 4,
                    icon: Icons.cancel_outlined,
                    label: "Rejected",
                  ),

                  const SizedBox(width: 10),

                  buildFilterChip(
                    index: 5,
                    icon: Icons.assignment_return,
                    label: "Returned",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 56,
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
                        onChanged: (_) {
                          filterRequests(tabs[selectedTab]);
                        },

                        decoration: const InputDecoration(
                          hintText: "Search by student, book or request ID...",
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.search),
                          contentPadding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: const Icon(Icons.filter_alt_outlined),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: filteredRequests.isEmpty
                      ? const Center(
                          child: Text(
                            "No Requests Found",
                          ),
                        )

                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),

                          itemCount: filteredRequests.length,
                          itemBuilder: (context,index,) {
                            return buildRequestCard(
                              filteredRequests[index],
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
