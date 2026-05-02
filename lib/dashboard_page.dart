import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'profile_page.dart';
import 'user_management.dart';
import 'api_service.dart';
import 'tickets.dart';
import 'user_tickets.dart';
import 'admission_enquiries.dart';
import 'dashboard_student.dart';
import 'dashboard_default.dart';
import 'dashboard_supadmin.dart';

const primaryColor = Color(0xFF0D47A1);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);

String? fullName;

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? photoUrl;
  int? userId;
  int? userType;
  bool imageLoaded = false;

  List menus = [];
  bool isLoadingMenus = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    userId = ModalRoute.of(context)?.settings.arguments as int?;
    if (userId != null && !imageLoaded) {
      imageLoaded = true;
      fetchUser();
    }
  }

void fetchUser() async {
  try {
    final user = await ApiService.getUserById(userId!);  // already returns full URL
    setState(() {
      photoUrl = user['profileImage'];
      
      fullName = "${user['firstName']} ${user['lastName']}";
        // ✅ already full URL from main2.py
    });

        final groupId = int.parse(user['userType']); // comes as string
        userType = groupId;

    final menuData = await ApiService.getMenus(groupId);

    print("MENUS DATA: $menuData");

    setState(() {
      menus = menuData;
      isLoadingMenus = false;
    });

  } catch (e) {
    print("Error: $e");
  }
}

  // Always bust the cache with a new timestamp
void _refreshPhoto() async {
  try {
    final user = await ApiService.getUserById(userId!);
    setState(() {
      photoUrl = user['profileImage'];  // ✅ full URL already
    });
  } catch (e) {
    print("Error: $e");
  }
}

void navigateToPage(String? route) {
  if (route == null || route.isEmpty) return;

  switch (route) {
    case "admission_enquiries":
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AdmissionEnquiries(),
        ),
      );
      break;

    case "user_management":   // 👈 ADD THIS
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserManagementPage(),
        ),
      );
      break;

    case "tickets":   // 👈 ADD THIS
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TicketsPage(),
        ),
      );
      break;

    case "user_tickets":   // 👈 THIS IS YOUR NEW ONE
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserTicketsPage(userId: userId ?? 0),
        ),
      );
      break;

    default:
      print("No page mapped for $route");
  }
}

Widget _buildAvatar() {
  return CircleAvatar(
    backgroundColor: primaryColor,
    child: ClipOval(
      child: photoUrl != null
          ? Image.network(
              photoUrl!,  // ✅ already full URL, no need to build it
              fit: BoxFit.cover,
              width: 40,
              height: 40,
              key: ValueKey(photoUrl),
              headers: const {
                "Accept": "image/jpeg, image/png, image/*",
              },
              errorBuilder: (_, error, __) {
                print("Dashboard image error: $error");
                return const Icon(Icons.person, color: Colors.white);
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Icon(Icons.person, color: Colors.white);
              },
            )
          : const Icon(Icons.person, color: Colors.white),  // ✅ show icon if no photo
    ),
  );
}

Widget _buildDashboardBody() {
  if (userType == null) {
    return const Center(child: CircularProgressIndicator());
  }

  switch (userType) {
    case 1: // 👑 SUPER ADMIN
      return const SuperAdminDashboardContent();

    case 4:
      return const StudentDashboardContent();

    default:
      return const DefaultDashboardContent();
  }
}

  @override
  Widget build(BuildContext context) {
    final userId = ModalRoute.of(context)?.settings.arguments as int?;

    return Scaffold(
drawer: Drawer(
  child: isLoadingMenus
      ? const Center(child: CircularProgressIndicator())
      : Column(
          children: [
            // 🔷 HEADER
Container(
  width: double.infinity,
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
  decoration: const BoxDecoration(
    color: Colors.white,
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 4,
      )
    ],
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset(
        "assets/images/logoM.png",
        height: 80, // 👈 bigger
      ),
      const SizedBox(width: 12),
    ],
  ),
),

            // 🔻 MENU SECTION
            Expanded(
              child: Container(
                color: Colors.grey.shade50, // 👈 FIXED BACKGROUND
                child: buildMenuList(),
              ),
            ),
          ],
        ),
),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        iconTheme: const IconThemeData(color: primaryColor),
        title: Row(
          children: [
            Image.asset("assets/images/logoM.png", height: 35),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: _buildAvatar(),
            onSelected: (value) async {
              if (value == "profile") {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(userId: userId!),
                  ),
                );
                // Refresh photo after returning from profile
                _refreshPhoto();
              } else if (value == "logout") {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "profile",
                child: Row(
                  children: [
                    Icon(Icons.person, color: primaryColor),
                    SizedBox(width: 10),
                    Text("Profile"),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _buildDashboardBody(),
    );
  }

  Widget buildMenuList() {
  return ListView(
    children: menus.map<Widget>((menu) {
      if (menu['children'] != null && menu['children'].isNotEmpty) {
        return ExpansionTile(
          leading: menu['iconSvg'] != null && menu['iconSvg'].toString().isNotEmpty
              ? SvgPicture.network(
  menu['iconSvg'],
  width: 22,
  height: 22,
  placeholderBuilder: (context) => const Icon(Icons.menu),
) 
              : const Icon(Icons.menu),

          title: Text(menu['name']),
          children: menu['children'].map<Widget>((sub) {
            return ListTile(
              leading: sub['iconSvg'] != null && sub['iconSvg'].toString().isNotEmpty
                  ? SvgPicture.network(
                      sub['iconSvg'],
                      width: 18,
                      height: 18,
                      placeholderBuilder: (context) => const Icon(Icons.menu),
                    )
                  : const Icon(Icons.arrow_right),

              title: Text(sub['name']),
              onTap: () {
                navigateToPage(sub['mobileUrl']);
              },
            );
          }).toList(),
        );
      } else {
return ListTile(
  leading: menu['iconSvg'] != null && menu['iconSvg'].toString().isNotEmpty
      ? SvgPicture.network(
          menu['iconSvg'],
          width: 22,
          height: 22,
          placeholderBuilder: (context) => const Icon(Icons.menu),
        )
      : const Icon(Icons.menu),

  title: Text(menu['name']),
          onTap: () {
            print("Clicked ${menu['name']}");
          },
        );
      }
    }).toList(),
  );
}
}

//////////////////// STATS GRID ////////////////////

class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (width > 900) {
      crossAxisCount = 4;
    } else if (width > 600) {
      crossAxisCount = 3;
    }

    final data = [
      {"title": "Students", "count": "113", "icon": Icons.school, "color": Colors.pink},
      {"title": "Teachers", "count": "20", "icon": Icons.person, "color": Colors.green},
      {"title": "Streams", "count": "3", "icon": Icons.layers, "color": Colors.orange},
      {"title": "Subjects", "count": "40", "icon": Icons.book, "color": Colors.purple},
    ];

    return Padding(
      padding: EdgeInsets.all(width * 0.03),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: data.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: width < 600 ? 1.3 : 1.6,
        ),
        itemBuilder: (context, index) {
          return HoverCard(item: data[index]);
        },
      ),
    );
  }
}

//////////////////// HOVER CARD ////////////////////

class HoverCard extends StatefulWidget {
  final Map<String, dynamic> item;
  const HoverCard({super.key, required this.item});

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.item['color'] as Color;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isHovered ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: isHovered ? color.withOpacity(0.3) : Colors.black12,
              blurRadius: isHovered ? 12 : 4,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isHovered ? color : color.withOpacity(0.15),
                child: Icon(
                  widget.item['icon'],
                  color: isHovered ? Colors.white : color,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item['count'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    widget.item['title'],
                    style: const TextStyle(color: textSecondary),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

//////////////////// CHART ////////////////////

class ChartSection extends StatefulWidget {
  const ChartSection({super.key});

  @override
  State<ChartSection> createState() => _ChartSectionState();
}

class _ChartSectionState extends State<ChartSection> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Student Gender",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            response == null ||
                            response.touchedSection == null) {
                          touchedIndex = -1;
                        } else {
                          touchedIndex =
                              response.touchedSection!.touchedSectionIndex;
                        }
                      });
                    },
                  ),
                  sections: List.generate(2, (index) {
                    final isTouched = index == touchedIndex;
                    final value = index == 0 ? 74.0 : 26.0;
                    final color = index == 0 ? primaryColor : Colors.pinkAccent;

                    return PieChartSectionData(
                      value: value,
                      color: color,
                      radius: isTouched ? 70 : 60,
                      title: isTouched ? "${value.toInt()}%" : "",
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////// EVENTS ////////////////////

class EventsList extends StatelessWidget {
  const EventsList({super.key});

  @override
  Widget build(BuildContext context) {
    final events = [
      {"title": "Field Trip", "date": "2025-06-08"},
      {"title": "Science Fair", "date": "2025-06-10"},
      {"title": "Art Exhibition", "date": "2025-07-12"},
    ];

    return Card(
      margin: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: events.map((event) {
          return ListTile(
            hoverColor: primaryColor.withOpacity(0.1),
            leading: const CircleAvatar(
              backgroundColor: primaryColor,
              child: Icon(Icons.event, color: Colors.white),
            ),
            title: Text(
              event['title']!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            subtitle: Text(
              event['date']!,
              style: const TextStyle(color: textSecondary),
            ),
          );
        }).toList(),
      ),
    );
  }
}

//////////////////// DRAWER ///////////////////////

Widget drawer(BuildContext context, int? userId) {
  return Drawer(
    child: ListView(
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset("assets/images/logoM.png", height: 90),
              const SizedBox(height: 1),
            ],
          ),
        ),
        
      ],
    ),
  );
}