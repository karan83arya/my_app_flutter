import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/features/fees/fee_structure_form.dart';
import 'package:my_app/src/features/fees/fee_assignment.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF1F2937);
const textSecondary = Color(0xFF6B7280);

class FeeStructurePage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  final int schoolId;

  const FeeStructurePage({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
    required this.schoolId, // ✅ required
  });

  @override
  State<FeeStructurePage> createState() => _FeeStructurePageState();
}

class _FeeStructurePageState extends State<FeeStructurePage> {
  List<dynamic> feeStructures = [];
  bool isLoading = true;

  int get totalStructures => feeStructures.length;
  int get activeStructures =>
      feeStructures.where((e) => (e['status'] ?? 1) == 0).length;
  int get inactiveStructures =>
      feeStructures.where((e) => (e['status'] ?? 1) != 0).length;
  double get totalAmount {
    double total = 0;
    for (final item in feeStructures) {
      total += double.tryParse(item['amount']?.toString() ?? '0') ?? 0;
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    loadFeeStructures();
  }

  Future<void> loadFeeStructures() async {
    setState(() => isLoading = true);
    try {
      // ✅ THE FIX: use widget.schoolId, NOT hardcoded 1
      // Your DB has school_id = 14, but you were passing 1 → zero results
      print('🔍 Fetching fee structures for schoolId: ${widget.schoolId}');
      final data = await ApiService.getFeeStructures(widget.schoolId);
      print('✅ Got ${data.length} fee structures');
      setState(() {
        feeStructures = data;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Fee structures error: $e');
      setState(() => isLoading = false);
    }
  }

  // ─── Status Helpers ───────────────────────────────────────────────────────

  String _statusLabel(dynamic rawStatus) =>
      (rawStatus ?? 1) == 0 ? "Active" : "Inactive";

  Color _statusColor(dynamic rawStatus) =>
      (rawStatus ?? 1) == 0 ? Colors.green : Colors.red;

  Widget buildStatusChip(dynamic rawStatus) {
    final label = _statusLabel(rawStatus);
    final color = _statusColor(rawStatus);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  // ─── Summary Section ──────────────────────────────────────────────────────

  Widget buildSummarySection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: buildSummaryItem(
              Icons.description_outlined,
              totalStructures.toString(),
              "Total",
              Colors.blue,
            ),
          ),
          _vDivider(),
          Expanded(
            child: buildSummaryItem(
              Icons.check_circle_outline,
              activeStructures.toString(),
              "Active",
              Colors.green,
            ),
          ),
          _vDivider(),
          Expanded(
            child: buildSummaryItem(
              Icons.cancel_outlined,
              inactiveStructures.toString(),
              "Inactive",
              Colors.red,
            ),
          ),
          _vDivider(),
          Expanded(
            child: buildSummaryItem(
              Icons.currency_rupee,
              "₹${totalAmount.toStringAsFixed(0)}",
              "Amount",
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() =>
      Container(width: 1, height: 60, color: Colors.grey.shade200);

  Widget buildSummaryItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 17),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  // ─── Info Item ────────────────────────────────────────────────────────────

  Widget buildInfoItem(IconData icon, String label, String value) {
    return SizedBox(
      width: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: textSecondary),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Fee Card ─────────────────────────────────────────────────────────────

  Widget buildFeeCard(Map<String, dynamic> fee, int index) {
    final accentColor = index.isEven ? Colors.blue : Colors.purple;

    final String feeHead = fee['feeHead']?.toString() ?? 'Unknown';
    final String className = fee['className']?.toString() ?? 'All Classes';
    final String amount = fee['amount']?.toString() ?? '0';
    final String frequency = fee['frequency']?.toString() ?? '-';
    final String financialYear = fee['financialYear']?.toString() ?? '-';
    final String dueDate = fee['dueDate']?.toString() ?? '-';
    final bool isMandatory = (fee['isMandatory'] ?? 0) == 1;
    final dynamic rawStatus = fee['status'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border(
          left: BorderSide(color: accentColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                        feeHead,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        className,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
GestureDetector(

  onTap: () async {

    try {

      final newStatus =
          (rawStatus ?? 1) == 0
              ? 1
              : 0;

      await ApiService
          .updateFeeStructureStatus(

        feeStructureId:
            fee['id'],

        status:
            newStatus,

        updatedBy:
            widget.userId ?? 0,
      );

setState(() {

  feeStructures[index]['status'] =
      newStatus;

});

    } catch (e) {

      print(e);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(

          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  },

  child:
      buildStatusChip(rawStatus),
),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: textSecondary),
                  onSelected: (val) {

  if (val == "assign") {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) => AssignFeePage(

          schoolId:
              widget.schoolId,

          menus:
              widget.menus,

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
itemBuilder: (context) => [

  const PopupMenuItem(

    value: "edit",

    child: Row(

      children: [

        Icon(
          Icons.edit,
          color: Colors.blue,
          size: 20,
        ),

        SizedBox(width: 10),

        Text("Edit"),
      ],
    ),
  ),

  const PopupMenuItem(

    value: "assign",

    child: Row(

      children: [

        Icon(
          Icons.person_add_alt_1,
          color: Colors.green,
          size: 20,
        ),

        SizedBox(width: 10),

        Text("Assign Students"),
      ],
    ),
  ),

  const PopupMenuItem(

    value: "delete",

    child: Row(

      children: [

        Icon(
          Icons.delete,
          color: Colors.red,
          size: 20,
        ),

        SizedBox(width: 10),

        Text("Delete"),
      ],
    ),
  ),
],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 14,
              children: [
                buildInfoItem(
                    Icons.calendar_month, "Financial Year", financialYear),
                buildInfoItem(Icons.currency_rupee, "Amount", "₹$amount"),
                buildInfoItem(Icons.repeat, "Frequency", frequency),
                buildInfoItem(Icons.event, "Due Date", dueDate),
                buildInfoItem(
                  Icons.verified_user,
                  "Mandatory",
                  isMandatory ? "Yes" : "Optional",
                ),
                if ((fee['description']?.toString() ?? '').isNotEmpty)
                  buildInfoItem(
                    Icons.info_outline,
                    "Description",
                    fee['description'].toString(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("💸", style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text(
              "No fee structures found",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Add a fee structure to get started.",
              style: TextStyle(fontSize: 14, color: textSecondary),
            ),
            const SizedBox(height: 20),
            // ✅ Debug hint: show which schoolId is being queried
            Text(
              "School ID: ${widget.schoolId}",
              style: const TextStyle(fontSize: 12, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(

    floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

    floatingActionButton: CustomFloatingButton(
      label: "Add Fee Structure",
      icon: Icons.add,
onPressed: () {

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => AddFeeStructurePage(

        schoolId: widget.schoolId,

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
},
    ),

    body: AppLayout(

      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,
      child: Container(
        color: const Color(0xFFF5F7FB),
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: SupportHeader(
                topLabel: "Fee Management",
                title: "Fee Structures",
                subtitle:
                    "Manage and organize all \nfee structures for students.",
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
            SliverAppBar(
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: const Color(0xFFF5F7FB),
              elevation: 0,
              expandedHeight: 130,
              collapsedHeight: 130,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: buildSummarySection(),
                ),
              ),
            ),
          ],
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: primaryColor),
                )
              : feeStructures.isEmpty
                  ? _emptyState()
                  : RefreshIndicator(
                      color: primaryColor,
                      onRefresh: loadFeeStructures,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                        itemCount: feeStructures.length,
                        itemBuilder: (context, index) => buildFeeCard(
                          Map<String, dynamic>.from(feeStructures[index]),
                          index,
                        ),
                      ),
                    ),
        ),
      ),
    ),
    );
  }
}
