import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api_service.dart';
import 'add_user.dart';
import 'edit_user.dart';

const primaryColor = Color(0xFF0D47A1);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);


class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<dynamic> users = [];
  List<dynamic> filteredUsers = [];
  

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
      final data = await ApiService.getUsers();
      setState(() {
        users = data;
        filteredUsers = data;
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
        builder: (context) => EditUserPage(user: user),
      ),
    );

    await fetchUsers(); // clean and readable
  }

  Future<void> addUser() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddUserPage(),
      ),
    );

    if (result == true) {
      await fetchUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "User Management",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: searchUser,
              decoration: InputDecoration(
                hintText: "Search",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: addUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                ),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  "Add User",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = filteredUsers[index];
                  final imageUrl = user['profileImage']; // ✅ USE THIS

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      
                      //=============Avatar=======================

leading: CircleAvatar(
  backgroundColor: primaryColor,
  child: ClipOval(
    child: imageUrl != null && imageUrl.toString().isNotEmpty
        ? Image.network(
            imageUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            key: ValueKey(imageUrl),
            headers: const {
              "Accept": "image/jpeg, image/png, image/*",
            },
            errorBuilder: (_, __, ___) {
              final firstName = (user['firstName'] ?? "").trim();
              final letter = firstName.isNotEmpty
                  ? firstName[0].toUpperCase()
                  : "?";

              return Center(
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              );
            },
          )
        : Center(
            child: Text(
              (user['firstName'] ?? "").isNotEmpty
                  ? user['firstName'][0].toUpperCase()
                  : "?",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
  ),
),
                      title: Text(
                        "${user['firstName'] ?? ''} ${user['lastName'] ?? ''}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),

                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['userType'] ?? 'Unknown',
                            style: const TextStyle(color: primaryColor),
                          ),

                          Text(
                            user['emailId'] ?? '',
                            style: const TextStyle(color: textSecondary),
                          ),

                          GestureDetector(
                            onTap: () {
                              final phone = user['mobile'] ?? '';
                              if (phone.isNotEmpty) {
                                callNumber(phone);
                              }
                            },
                            child: Text(
                              user['mobile'] ?? '',
                              style: const TextStyle(
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: primaryColor),
                            onPressed: () => editUser(index),
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteUser(index),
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