import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/fees/fee_history_page.dart';
import 'package:my_app/src/features/fees/fee_discount.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class FeeManagementPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final int schoolId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const FeeManagementPage({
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
  State<FeeManagementPage> createState() => _FeeManagementPageState();
}

class _FeeManagementPageState extends State<FeeManagementPage> {
  bool isLoading = true;
  List<dynamic> feeList = [];
  String selectedStatus = "All";
  String selectedClass = "All";
  bool showOnlyOverdue = false;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {});
    });
    loadFees();
  }

Future<void> loadFees() async {

  setState(() {
    isLoading = true;
  });

  try {

final data =
    await ApiService.getAllStudentFees(

  schoolId: widget.schoolId,

);


    setState(() {

      feeList = data;

      isLoading = false;
    });

  } catch (e) {

    print(e);

    setState(() {
      isLoading = false;
    });
  }
}

  List<dynamic> get filteredList {
    List<dynamic> list = feeList;

    // SEARCH
    if (searchController.text.trim().isNotEmpty) {
      list = list.where((e) {
        final name = e['studentName']?.toString().toLowerCase() ?? '';
        final admission = e['admissionNo']?.toString().toLowerCase() ?? '';
        final search = searchController.text.toLowerCase();
        return name.contains(search) || admission.contains(search);
      }).toList();
    }

    // STATUS FILTER
    if (selectedStatus != "All") {
      list = list.where((e) {
        final paid = double.tryParse(e['paidAmount']?.toString() ?? '0') ?? 0;
        final due = double.tryParse(e['dueAmount']?.toString() ?? '0') ?? 0;

        bool isOverdue = false;
        try {
          final parsedDate = DateFormat("yyyy-MM-dd").parse(e['dueDate'].toString());
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final dueDate = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
          isOverdue = due > 0 && dueDate.isBefore(today);
        } catch (_) {}

        switch (selectedStatus) {
          case "Paid":
            return due <= 0;
          case "Unpaid":
            return paid <= 0 && due > 0;
          case "Partial":
            return paid > 0 && due > 0;
          case "Overdue":
            return isOverdue;
          case "Waived":
            return false;
          default:
            return true;
        }
      }).toList();
    }

    // OVERDUE QUICK FILTER
    if (showOnlyOverdue) {
      list = list.where((e) {
        final due = double.tryParse(e['dueAmount']?.toString() ?? '0') ?? 0;
        try {
          final parsedDate = DateFormat("yyyy-MM-dd").parse(e['dueDate'].toString());
          return due > 0 && parsedDate.isBefore(DateTime.now());
        } catch (_) {
          return false;
        }
      }).toList();
    }

    // CLASS FILTER
    if (selectedClass != "All") {
      list = list.where((e) {
        return e['className']?.toString() == selectedClass;
      }).toList();
    }

    return list;
  }

  Widget buildAmountCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFeeCard(Map<String, dynamic> fee) {
    final total = double.tryParse(fee['totalAmount']?.toString() ?? '0') ?? 0;
    final paid = double.tryParse(fee['paidAmount']?.toString() ?? '0') ?? 0;
    final due = double.tryParse(fee['dueAmount']?.toString() ?? '0') ?? 0;
    final isPaid = due <= 0;

    bool isOverdue = false;
    try {
      final parsedDate = DateFormat("yyyy-MM-dd").parse(fee['dueDate'].toString());
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dueDate = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
      final dueAmount = double.tryParse(fee['dueAmount']?.toString() ?? '0') ?? 0;
      isOverdue = dueAmount > 0 && dueDate.isBefore(today);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isOverdue ? const Color(0xFFFFF3F3) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border(
            left: BorderSide(
              color: isPaid
                  ? Colors.green
                  : isOverdue
                      ? const Color(0xFFFF3B30)
                      : Colors.orange,
              width: 4,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fee['studentName'],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fee['admissionNo'],
                        style: const TextStyle(color: textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? Colors.green.withOpacity(0.12)
                        : isOverdue
                            ? const Color(0xFFFF3B30).withOpacity(0.12)
                            : Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    isPaid ? "Paid" : isOverdue ? "Overdue" : "Unpaid",
                    style: TextStyle(
                      color: isPaid
                          ? Colors.green
                          : isOverdue
                              ? const Color(0xFFFF3B30)
                              : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
PopupMenuButton(

onSelected: (value) async {

  // OPEN PAYMENT LOGS PAGE
  if (value == "logs") {

    try {

      final paymentLogs =
          await ApiService.getFeePaymentLogs(

        studentId: fee['studentId'],
        schoolId: widget.schoolId,

      );

      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (_) => FeeHistoryPage(

            student: {

              "studentName": fee['studentName'],
              "admissionNo": fee['admissionNo'],
              "className": fee['className'],
              "rollNo": fee['rollNo'] ?? "-",
              "totalAmount": fee['totalAmount'],

            },

            logs: paymentLogs,

          ),
        ),
      );

    } catch (e) {

      print("PAYMENT LOG ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            "Failed to load payment logs",
          ),
        ),
      );
    }
  }

  // COLLECT FEE
  if (value == "pay") {

    print("Collect Fee");
  }

  // DISCOUNT
// DISCOUNT
// DISCOUNT
// ─────────────────────────────────────────────────────────────
// OPEN DISCOUNT PAGE
// ─────────────────────────────────────────────────────────────

if (value == "discount") {

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => ApplyDiscountPage(

        // STUDENT DETAILS
        studentName:
            fee['studentName'] ?? "",

        admissionNo:
            fee['admissionNo'] ?? "",

        className:
            fee['className'] ?? "",

        // AMOUNT DETAILS
        totalAmount:
            double.tryParse(
              fee['totalAmount']
                  .toString(),
            ) ??
            0,

        paidAmount:
            double.tryParse(
              fee['paidAmount']
                  .toString(),
            ) ??
            0,

        dueAmount:
            double.tryParse(
              fee['dueAmount']
                  .toString(),
            ) ??
            0,

        // APP LAYOUT DATA
        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl:
            widget.photoUrl,

        userId:
            widget.userId,

        navigateToPage:
            widget.navigateToPage,

        refreshPhoto:
            widget.refreshPhoto,
      ),
    ),
  );
}
},

  icon: const Icon(
    Icons.more_vert,
  ),

  itemBuilder: (context) {

    // IF FULLY PAID
    if (isPaid) {

      return [

        const PopupMenuItem(

          value: "logs",

          child: Row(

            children: [

              Icon(
                Icons.history,
                color: Colors.blue,
              ),

              SizedBox(width: 10),

              Text(
                "Payment Logs",
              ),
            ],
          ),
        ),
      ];
    }

    // IF UNPAID / OVERDUE
    return [

      const PopupMenuItem(

        value: "pay",

        child: Row(

          children: [

            Icon(
              Icons.currency_rupee,
              color: Colors.green,
            ),

            SizedBox(width: 10),

            Text(
              "Collect Fee",
            ),
          ],
        ),
      ),

      const PopupMenuItem(

        value: "logs",

        child: Row(

          children: [

            Icon(
              Icons.history,
              color: Colors.blue,
            ),

            SizedBox(width: 10),

            Text(
              "Payment Logs",
            ),
          ],
        ),
      ),

      const PopupMenuItem(

        value: "discount",

        child: Row(

          children: [

            Icon(
              Icons.percent,
              color: Colors.orange,
            ),

            SizedBox(width: 10),

            Text(
              "Add Discount",
            ),
          ],
        ),
      ),
    ];
  },
),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fee['feeHead'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        fee['className'],
                        style: const TextStyle(color: textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      fee['dueDate'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (isOverdue)
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Row(
                          children: [
                            Icon(Icons.warning_rounded, color: Colors.red, size: 14),
                            SizedBox(width: 4),
                            Text(
                              "Overdue",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: buildAmountCard(
                    "Total Amount",
                    "₹${total.toStringAsFixed(0)}",
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildAmountCard(
                    "Paid",
                    "₹${paid.toStringAsFixed(0)}",
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildAmountCard(
                    "Due Amount",
                    "₹${due.toStringAsFixed(0)}",
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overdueCount = feeList.where((e) {
      final due = double.tryParse(e['dueAmount']?.toString() ?? '0') ?? 0;
      try {
        final parsedDate = DateFormat("yyyy-MM-dd").parse(e['dueDate'].toString());
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final dueDate = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
        return due > 0 && dueDate.isBefore(today);
      } catch (_) {
        return false;
      }
    }).length;

    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: SupportHeader(
                  topLabel: "Fee Collection",
                  title: "Fee Management",
                  subtitle: "Track paid, pending and overdue student fees.",
                  imagePath: "assets/images/fee2.png",
                  gradientColors: const [
                    Color(0xFF5B2EFF),
                    Color(0xFF9D6BFF),
                  ],
                  imageHeight: 130,
                  imageWidth: 130,
                  imageRight: -25,
                  imageBottom: -10,
                ),
              ),

              // ── Sticky Search + Filter Bar ──────────────────────────────
              SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: const Color(0xFFF5F7FB),
                elevation: 0,
                toolbarHeight: 78,
                flexibleSpace: Container(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                  color: const Color(0xFFF5F7FB),
                  child: Row(
                    children: [
                      // Search field
                      Expanded(
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE7EAF3),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.025),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchController,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 17),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 14, right: 10),
                                child: Icon(
                                  Icons.search_rounded,
                                  color: Colors.grey.shade500,
                                  size: 24,
                                ),
                              ),
                              prefixIconConstraints:
                                  const BoxConstraints(minWidth: 50),
                              hintText: "Search students...",
                              hintStyle: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 16,
                              ),
                              suffixIcon: searchController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () => searchController.clear(),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: Colors.grey.shade400,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Filter button  ← THE FIX: clean IconButton, no stray commas
                      Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.20),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                              builder: (context) {
                                return StatefulBuilder(
                                  builder: (context, setModalState) {
                                    return Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            "Filter Fees",
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          DropdownButtonFormField<String>(
                                            initialValue: selectedClass,
                                            decoration: InputDecoration(
                                              labelText: "Select Class",
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                            items: const [
                                              DropdownMenuItem(
                                                  value: "All",
                                                  child: Text("All")),
                                              DropdownMenuItem(
                                                  value: "Nursery",
                                                  child: Text("Nursery")),
                                              DropdownMenuItem(
                                                  value: "Playgroup",
                                                  child: Text("Playgroup")),
                                            ],
                                            onChanged: (value) {
                                              setModalState(() {
                                                selectedClass = value!;
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 18),
                                          DropdownButtonFormField<String>(
                                            initialValue: selectedStatus,
                                            decoration: InputDecoration(
                                              labelText: "Select Status",
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                            items: const [
                                              DropdownMenuItem(
                                                  value: "All",
                                                  child: Text("All")),
                                              DropdownMenuItem(
                                                  value: "Paid",
                                                  child: Text("Paid")),
                                              DropdownMenuItem(
                                                  value: "Unpaid",
                                                  child: Text("Unpaid")),
                                              DropdownMenuItem(
                                                  value: "Partial",
                                                  child: Text("Partial")),
                                              DropdownMenuItem(
                                                  value: "Overdue",
                                                  child: Text("Overdue")),
                                              DropdownMenuItem(
                                                  value: "Waived",
                                                  child: Text("Waived")),
                                            ],
                                            onChanged: (value) {
                                              setModalState(() {
                                                selectedStatus = value!;
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 24),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: primaryColor,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  showOnlyOverdue =
                                                      selectedStatus == "Overdue";
                                                });
                                                Navigator.pop(context);
                                              },
                                              child: const Text(
                                                "Apply Filters",
                                                style: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ];
          },

          // ── Body ───────────────────────────────────────────────────────
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Column(
              children: [
                // Overdue banner
                if (overdueCount > 0)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showOnlyOverdue = true;
                        selectedStatus = "Overdue";
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEEEE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.red.withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_rounded, color: Colors.red),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        "$overdueCount overdue payment(s) require attention",
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: "\nTap to view overdue fees",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Fee list
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filteredList.isEmpty
                          ? const Center(child: Text("No Fees Found"))
                          : RefreshIndicator(
                              onRefresh: loadFees,
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: filteredList.length,
                                itemBuilder: (context, index) {
                                  return buildFeeCard(
                                    Map<String, dynamic>.from(
                                        filteredList[index]),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
