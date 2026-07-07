import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';
import 'package:my_app/src/widgets/common_details_popup.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);

class TeacherListPage extends StatefulWidget {
  final int schoolId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const TeacherListPage({
    super.key,
    required this.schoolId,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<TeacherListPage> createState() =>
      _TeacherListPageState();
}

class _TeacherListPageState
    extends State<TeacherListPage> {
  List<dynamic> teachers = [];
  List<dynamic> filteredTeachers = [];

  bool isLoading = true;

  String selectedFilter = 'All';

  final TextEditingController
      searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTeachers();
  }

  // =====================================================
  // FETCH TEACHERS
  // =====================================================

  Future<void> fetchTeachers() async {
    try {
      final data =
          await ApiService.getTeachersBySchool(
        widget.schoolId,
      );

      setState(() {
        teachers = data;
        filteredTeachers = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);

      setState(() {
        isLoading = false;
      });
    }
  }

  // =====================================================
  // SEARCH
  // =====================================================

  void searchTeachers(String query) {
    query = query.toLowerCase();

    final results =
        teachers.where((teacher) {
      final name =
          '${teacher['firstName'] ?? ''} ${teacher['lastName'] ?? ''}'
              .toLowerCase();

      final email =
          (teacher['email'] ?? '')
              .toLowerCase();

      final phone =
          (teacher['mobile'] ?? '')
              .toString();

      return name.contains(query) ||
          email.contains(query) ||
          phone.contains(query);
    }).toList();

    setState(() {
      filteredTeachers = results;
    });
  }

  // =====================================================
  // FILTER
  // =====================================================

  void filterTeachers(String status) {
    selectedFilter = status;

    if (status == 'All') {
      filteredTeachers = teachers;
    } else {
      filteredTeachers = teachers.where((t) {
        return (t['approvalStatus'] ?? '')
                .toString()
                .toLowerCase() ==
            status.toLowerCase();
      }).toList();
    }

    setState(() {});
  }

  // =====================================================
  // CALL NUMBER
  // =====================================================

  Future<void> callNumber(String phone) async {
    final Uri url = Uri(
      scheme: 'tel',
      path: phone,
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  // =====================================================
  // STATUS COLOR
  // =====================================================

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;

      case 'pending':
        return Colors.orange;

      case 'rejected':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // =====================================================
  // FILTER CHIP
  // =====================================================

  Widget buildFilterChip(
    String label,
    int count,
    IconData icon,
    Color color,
  ) {
    final isSelected =
        selectedFilter == label;

    return GestureDetector(
      onTap: () {
        filterTeachers(label);
      },
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 250),

        margin:
            const EdgeInsets.only(right: 12),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),

        decoration: BoxDecoration(
          color:
              isSelected ? color : Colors.white,

          borderRadius:
              BorderRadius.circular(18),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(0.04),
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
                  : color,
            ),

            const SizedBox(width: 8),

            Text(
              '$count ($label)',
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // BUILD CHIP
  // =====================================================

  Widget buildChip(
    String text,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final approvedCount =
        teachers.where((t) {
      return (t['approvalStatus'] ?? '')
              .toString()
              .toLowerCase() ==
          'approved';
    }).length;

    final pendingCount =
        teachers.where((t) {
      return (t['approvalStatus'] ?? '')
              .toString()
              .toLowerCase() ==
          'pending';
    }).length;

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
        label: 'Add Teacher',
        icon: Icons.person_add_alt_1,
        onPressed: () {},
      ),

      child: Container(
        color: const Color(0xFFF5F7FB),

        child: Column(
          children: [
            // =========================================
            // HEADER
            // =========================================

            SupportHeader(
              topLabel: 'Faculty Management',
              title: 'Faculty Directory',
              subtitle:
                  'Manage faculty members and teaching profiles.',
              imagePath:
                  'assets/images/teachers.png',
              gradientColors: const [
                Color(0xFF5B2EFF),
                Color(0xFF9D6BFF),
              ],
            ),

            // =========================================
            // SEARCH
            // =========================================

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.04),
                      blurRadius: 10,
                    ),
                  ],
                ),

                child: TextField(
                  controller: searchController,
                  onChanged: searchTeachers,

                  decoration:
                      const InputDecoration(
                    hintText:
                        'Search teachers by name, email or phone...',

                    prefixIcon:
                        Icon(Icons.search),

                    border: InputBorder.none,

                    contentPadding:
                        EdgeInsets.symmetric(
                      vertical: 18,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // =========================================
            // FILTERS
            // =========================================

            SizedBox(
              height: 45,

              child: ListView(
                scrollDirection: Axis.horizontal,

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                children: [
                  buildFilterChip(
                    'All',
                    teachers.length,
                    Icons.groups_outlined,
                    primaryColor,
                  ),

                  buildFilterChip(
                    'Approved',
                    approvedCount,
                    Icons.check_circle_outline,
                    Colors.green,
                  ),

                  buildFilterChip(
                    'Pending',
                    pendingCount,
                    Icons.pending_outlined,
                    Colors.orange,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // =========================================
            // LIST
            // =========================================

            Expanded(
              child: isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )

                  : filteredTeachers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,

                            children: [
                              Icon(
                                Icons.school_outlined,
                                size: 70,
                                color: Colors
                                    .grey.shade400,
                              ),

                              const SizedBox(
                                height: 12,
                              ),

                              Text(
                                'No teachers found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors
                                      .grey.shade600,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )

                      : ListView.builder(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),

                          itemCount:
                              filteredTeachers.length,

                          itemBuilder:
                              (context, index) {
                            final teacher =
                                filteredTeachers[index];

                            final fullName =
                                '${teacher['firstName'] ?? ''} ${teacher['lastName'] ?? ''}';

                            final imageUrl =
                                teacher[
                                    'profileImage'];

                            final status =
                                teacher[
                                        'approvalStatus'] ??
                                    'Pending';

                            final statusColor =
                                getStatusColor(
                              status,
                            );

                            final specialization =
                                (teacher['specializationNames']
                                                as List?)
                                            ?.isNotEmpty ==
                                        true
                                    ? teacher[
                                            'specializationNames'][0]
                                        .toString()
                                    : 'Department';

                            return GestureDetector(

onTap: () {

  showDialog(

    context: context,

    builder: (_) {

      return CommonDetailsPopup(

        title: fullName,

        subtitle:
            teacher['employementType'] ??
            "Faculty",

        imageUrl:
            teacher['profileImage'],

        details: [

          DetailItem(
            icon: Icons.email_outlined,
            label: "Email",
            value:
                teacher['email'] ?? "",
          ),

          DetailItem(
            icon: Icons.phone_outlined,
            label: "Phone",
            value:
                teacher['mobile'] ?? "",
          ),

          DetailItem(
            icon: Icons.school_outlined,
            label: "Qualification",
            value:
                teacher['qualificationName'] ?? "",
          ),

DetailItem(
  icon: Icons.menu_book_outlined,
  label: "Preferred Teaching Level",
  value:
      teacher['preferredTeachingLevel']
          ?? "",
),


          DetailItem(
            icon: Icons.work_outline,
            label: "Approval Status",
            value:
                teacher['approvalStatus'] ?? "",
          ),

          DetailItem(
            icon:
                Icons.calendar_month_outlined,

            label: "Service Started",

            value:
                teacher['serviceStartFrom']
                    ?? "",
          ),

          DetailItem(
            icon:
                Icons.menu_book_outlined,

            label: "Specialization",

            value:
                (teacher['specializationNames']
                            as List?)
                        ?.join(", ") ??
                    "",
          ),
        ],
      );
    },
  );
},

  child: Container(
                              margin:
                                  const EdgeInsets.only(
                                bottom: 16,
                              ),

                              decoration: BoxDecoration(
                                color: Colors.white,

                                border: Border(
                                  left: BorderSide(
                                    color: statusColor,
                                    width: 4,
                                  ),
                                ),

                                borderRadius:
                                    BorderRadius.circular(
                                  24,
                                ),

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withOpacity(
                                      0.04,
                                    ),
                                    blurRadius: 12,
                                    offset:
                                        const Offset(
                                      0,
                                      4,
                                    ),
                                  ),
                                ],
                              ),

                              child: Padding(
                                padding:
                                    const EdgeInsets.all(
                                  16,
                                ),

                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [
                                    // ====================
                                    // IMAGE
                                    // ====================

                                    imageUrl != null &&
                                            imageUrl
                                                .toString()
                                                .isNotEmpty

                                        ? CircleAvatar(
                                            radius: 34,
                                            backgroundImage:
                                                NetworkImage(
                                              imageUrl,
                                            ),
                                          )

                                        : CircleAvatar(
                                            radius: 34,

                                            backgroundColor:
                                                AvatarUtils
                                                    .getAvatarColor(
                                              fullName,
                                            ),

                                            child: Text(
                                              AvatarUtils
                                                  .getInitial(
                                                fullName,
                                              ),

                                              style: TextStyle(
                                                color:
                                                    AvatarUtils
                                                        .getTextColor(
                                                  fullName,
                                                ),
                                                fontWeight:
                                                    FontWeight
                                                        .bold,
                                                fontSize: 24,
                                              ),
                                            ),
                                          ),

                                    const SizedBox(
                                      width: 14,
                                    ),

                                    // ====================
                                    // DETAILS
                                    // ====================

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,

                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,

                                                  children: [
                                                    Text(
                                                      fullName,

                                                      style:
                                                          const TextStyle(
                                                        fontSize:
                                                            18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            textPrimary,
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height: 2,
                                                    ),

                                                    Text(
                                                      '$specialization Department',

                                                      style:
                                                          const TextStyle(
                                                        color:
                                                            textSecondary,
                                                        fontSize:
                                                            15,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              buildChip(
                                                status,
                                                statusColor,
                                              ),
                                            ],
                                          ),

                                          const SizedBox(
                                            height: 10,
                                          ),

                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.email_outlined,
                                                size: 16,
                                                color:
                                                    textSecondary,
                                              ),

                                              const SizedBox(
                                                width: 8,
                                              ),

                                              Expanded(
                                                child: Text(
                                                  teacher['email'] ??
                                                      '',
                                                  style:
                                                      const TextStyle(
                                                    color:
                                                        textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                          const SizedBox(
                                            height: 8,
                                          ),

                                          GestureDetector(
                                            onTap: () {
                                              final phone =
                                                  teacher['mobile'] ??
                                                      '';

                                              if (phone
                                                  .isNotEmpty) {
                                                callNumber(
                                                  phone,
                                                );
                                              }
                                            },

                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.phone_outlined,
                                                  size: 16,
                                                  color:
                                                      textSecondary,
                                                ),

                                                const SizedBox(
                                                  width: 8,
                                                ),

                                                Text(
                                                  teacher['mobile'] ??
                                                      '',
                                                  style:
                                                      const TextStyle(
                                                    color:
                                                        textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(
                                            height: 12,
                                          ),

                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,

                                            children: [
                                              buildChip(
                                                teacher['employementType'] ??
                                                    'Faculty',
                                                primaryColor,
                                              ),
buildChip(
  teacher['preferredTeachingLevel'] ??
      'Teaching Level',
  Colors.deepPurple,
),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            ),                       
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

