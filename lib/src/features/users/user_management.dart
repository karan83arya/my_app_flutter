import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/users/add_user.dart';
import 'package:my_app/src/features/users/edit_user.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';

const primaryColor = Color(0xFF0D47A1);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);


class UserManagementPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const UserManagementPage({
    super.key,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<dynamic> users = [];
  List<dynamic> filteredUsers = [];
  Map<String, dynamic> userStats = {};
  String selectedRole = "All";
  

  TextEditingController searchController = TextEditingController();

  Future<void> callNumber(String phone) async {
    final Uri url = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      print("Cannot launch dialer");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final data =
    await ApiService.getUsers();

      final stats =
    await ApiService.getUserStats();
      setState(() {
        users = data;
        filteredUsers = data;
        userStats = stats;
      });
    } catch (e) {
      print(e);
    }
  }

  void searchUser(String query) {
    query = query.toLowerCase();

    final results = users.where((user) {
      final name = "${user['firstName'] ?? ''} ${user['lastName'] ?? ''}".toLowerCase();
      final email = (user['emailId'] ?? "").toLowerCase();
      final phone = (user['mobile'] ?? "").toString();

      if (RegExp(r'^\d+$').hasMatch(query)) {
        return phone.contains(query);
      }

      if (query.contains('@')) {
        return email.contains(query);
      }

      return name.startsWith(query) ||
          email.startsWith(query) ||
          phone.startsWith(query) ||
          name.contains(query) ||
          email.contains(query) ||
          phone.contains(query);
    }).toList();

    setState(() {
      filteredUsers = results;
    });
  }

  void filterByRole(String role) {

  selectedRole = role;

  if (role == "All") {

    filteredUsers = users;

  } else {

    filteredUsers = users.where((user) {

      return (user['userType'] ?? "")
          .toString()
          .toLowerCase() ==
          role.toLowerCase();

    }).toList();
  }

  setState(() {});
}

Widget buildRoleChip(
  String label,
  String count,
  IconData icon,
  Color color,
) {

  final isSelected =
      selectedRole == label;

  return GestureDetector(

    onTap: () {
      filterByRole(label);
    },

    child: AnimatedContainer(

      duration:
          const Duration(milliseconds: 250),

      margin:
          const EdgeInsets.only(right: 12),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),

      decoration: BoxDecoration(

        color:
            isSelected ? color : Colors.white,

        borderRadius:
            BorderRadius.circular(16),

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
            color:
                isSelected
                    ? Colors.white
                    : color,
          ),

          const SizedBox(width: 8),

Text(

  "$count ($label)",

  style: TextStyle(

    color:
        isSelected
            ? Colors.white
            : Colors.black87,

    fontWeight: FontWeight.w600,
    fontSize: 13,
  ),
),
        ],
      ),
    ),
  );
}

  void deleteUser(int index) async {
    final userId = filteredUsers[index]['id'];

    try {
      await ApiService.deleteUser(userId);
      await fetchUsers();
    } catch (e) {
      print(e);
    }
  }

  void editUser(int index) async {
    final user = filteredUsers[index];

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditUserPage(
          user: user,
          menus: widget.menus,
          isLoadingMenus: widget.isLoadingMenus,
          photoUrl: widget.photoUrl,
          userId: widget.userId,
          navigateToPage: widget.navigateToPage,
          refreshPhoto: widget.refreshPhoto,
        ),
      ),
    );

    await fetchUsers(); // clean and readable
  }

Future<void> addUser() async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddUserPage(
        menus: widget.menus,
        isLoadingMenus: widget.isLoadingMenus,
        photoUrl: widget.photoUrl,
        userId: widget.userId,
        navigateToPage: widget.navigateToPage,
        refreshPhoto: widget.refreshPhoto,
      ),
    ),
  );
  if (result == true) {
    await fetchUsers();
  }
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

    floatingActionButton: CustomFloatingButton(
      label: "Add User",
      icon: Icons.person_add_alt_1,
      onPressed: addUser,
    ),

    child: Container(

      color: const Color(0xFFF5F7FB),

      child: Column(
        children: [

          // ================= HEADER =================

SupportHeader(
  topLabel: "Administration",
  title: "User Management",
  subtitle:"Manage system users, roles\n and permissions with ease.",
  imagePath:"assets/images/users.png",
  gradientColors: const [
    Color(0xFF5B2EFF),
    Color(0xFF9D6BFF),
  ],
),

          // ================= SEARCH =================
Padding(

  padding: const EdgeInsets.symmetric(
    horizontal: 16,
  ),

  child: Row(
  children: [

    Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
            ),
          ],
        ),

        child: TextField(
          controller: searchController,
          onChanged: searchUser,

          decoration: InputDecoration(
            hintText:
                "Search users by name, email or phone...",

            prefixIcon: const Icon(
              Icons.search,
            ),

            border: InputBorder.none,

            contentPadding:
                const EdgeInsets.symmetric(
              vertical: 18,
            ),
          ),
        ),
      ),
    ),
  ],
),
),
          const SizedBox(height: 8),

SizedBox(

  height: 45,

  child: ListView(

    scrollDirection: Axis.horizontal,

    padding: const EdgeInsets.symmetric(
      horizontal: 16,
    ),

    children: [

      buildRoleChip(
        "All",
        "${userStats['totalUsers'] ?? 0}",
        Icons.people_alt_outlined,
        const Color(0xFF5B2EFF),
      ),

      buildRoleChip(
        "Admin",
        "${userStats['adminCount'] ?? 0}",
        Icons.admin_panel_settings_outlined,
        Colors.deepPurple,
      ),

      buildRoleChip(
        "Faculty",
        "${userStats['facultyCount'] ?? 0}",
        Icons.school_outlined,
        Colors.green,
      ),

      buildRoleChip(
        "Student",
        "${userStats['studentCount'] ?? 0}",
        Icons.person_outline,
        Colors.orange,
      ),
    ],
  ),
),

const SizedBox(height: 12),

          // ================= USER LIST =================

          Expanded(

            child: filteredUsers.isEmpty

                ? Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [

                        Icon(
                          Icons.people_alt_outlined,
                          size: 70,
                          color: Colors.grey.shade400,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "No users found",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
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

                    itemCount: filteredUsers.length,

                    itemBuilder: (context, index) {

                      final user =
                          filteredUsers[index];

                      final imageUrl =
                          user['profileImage'];

                      final firstName =
                          user['firstName'] ?? "";

                      final lastName =
                          user['lastName'] ?? "";

                      final fullName =
                          "$firstName $lastName";

                      return Container(

                        margin:
                            const EdgeInsets.only(
                          bottom: 14,
                        ),

decoration: BoxDecoration(
  color: Colors.white,
  border: Border(
    left: BorderSide(
      color: AvatarUtils.getTextColor(fullName,),
      width: 4,
    ),
  ),
  borderRadius: BorderRadius.circular(24),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.04,),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ],
),

                        child: Padding(

                          padding:
                              const EdgeInsets.all(16),

                          child: Row(

                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              // ============ AVATAR ============

                              imageUrl != null &&
                                      imageUrl
                                          .toString()
                                          .isNotEmpty

                                  ? CircleAvatar(
                                      radius: 28,
                                      backgroundImage:
                                          NetworkImage(
                                        imageUrl,
                                      ),
                                    )

                                  : CircleAvatar(

                                      radius: 28,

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
                                          color: AvatarUtils
                                              .getTextColor(
                                            fullName,
                                          ),
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),

                              const SizedBox(width: 9),

                              // ============ DETAILS ============

                              Expanded(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Row(
                                      children: [

Expanded(
  child: Text(
    fullName,

    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.bold,
      color: textPrimary,
    ),
  ),
),

PopupMenuButton<String>(

  icon: const Icon(
    Icons.more_vert,
    color: textSecondary,
  ),

  onSelected: (value) {

    if (value == "edit") {
      editUser(index);
    }

    if (value == "delete") {
      deleteUser(index);
    }
  },

itemBuilder: (context) => [

  const PopupMenuItem(

    value: "edit",

    child: Row(
      children: [

        Icon(
          Icons.edit_outlined,
          size: 18,
          color: Colors.blue,
        ),

        SizedBox(width: 10),

        Text("Edit"),
      ],
    ),
  ),

  const PopupMenuItem(

    value: "delete",

    child: Row(
      children: [

        Icon(
          Icons.delete_outline,
          size: 18,
          color: Colors.red,
        ),

        SizedBox(width: 10),

        Text("Delete")
      ],
    ),
  ),
],
),
                                      ],
                                    ),

                                    const SizedBox(height: 6),

                                    Row(
                                      children: [

                                        const Icon(
                                          Icons.email_outlined,
                                          size: 16,
                                          color:
                                              textSecondary,
                                        ),

                                        const SizedBox(width: 6),

                                        Expanded(
                                          child: Text(
                                            user['emailId'] ??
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

                                    const SizedBox(height: 6),

                                    GestureDetector(
                                      onTap: () {
                                        final phone =
                                            user['mobile'] ??
                                                '';
                                        if (phone
                                            .isNotEmpty) {
                                          callNumber(
                                              phone);
                                        }
                                      },

                                      child: Row(
  children: [

    const Icon(
      Icons.phone_outlined,
      size: 16,
      color: textSecondary,
    ),

    const SizedBox(width: 6),

    Text(
      user['mobile'] ?? '',

      style: const TextStyle(
        color: textSecondary,
      ),
    ),

    const SizedBox(width: 10),

    Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      decoration: BoxDecoration(

        color:
            primaryColor.withOpacity(0.1),

        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Text(

        user['userType'] ?? "User",

        style: const TextStyle(
          color: primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  ],
),
                                    ),

                                  ],
                                ),
                              ),
                            ],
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
