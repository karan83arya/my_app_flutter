import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_app/src/features/dashboard/dashboard_page.dart';
import 'package:my_app/src/features/profile/profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const primaryColor = Color(0xFF0D47A1);

class AppLayout extends StatelessWidget {
  final Widget child;
  final Widget? floatingActionButton;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const AppLayout({
    super.key,
    required this.child,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
    this.floatingActionButton,
  });

  Widget buildAvatar() {
    return CircleAvatar(
      backgroundColor: primaryColor,
      child: ClipOval(
        child: photoUrl != null
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                width: 40,
                height: 40,
              )
            : const Icon(
                Icons.person,
                color: Colors.white,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingActionButton,
      drawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.82,
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF3ECFF),
                Color(0xFFE7D9FF),
                Color(0xFFF8F4FF),
              ],
            ),
          ),
          child: Stack(
            children: [
              // TOP DESIGN
              Positioned(
                top: -90,
                left: -70,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFB388FF).withOpacity(0.20),
                  ),
                ),
              ),

              // EXTRA TOP DESIGN
              Positioned(
                top: 10,
                right: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),

              // BOTTOM DESIGN
              Positioned(
                bottom: -120,
                right: -90,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF7C4DFF).withOpacity(0.15),
                  ),
                ),
              ),

              isLoadingMenus
                  ? const Center(child: CircularProgressIndicator())
                  : SafeArea(
                      child: Column(
                        children: [
                          // HEADER
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 20, 10),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
onTap: () {

  Navigator.pop(context);

  Navigator.pushNamedAndRemoveUntil(
    context,
    '/dashboard',
    (route) => false,
  );
},
                                  child: Image.asset(
                                    "assets/images/img.png",
                                    height: 150,
                                  ),
                                ),

                                // CLOSE BUTTON
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.75),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Color(0xFF7B61FF),
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // MENUS
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 20),
                              itemCount: menus.length,
                              itemBuilder: (context, index) {
                                final menu = menus[index];

                                final List<Color> menuColors = [
                                  Color(0xFF7B61FF),
                                  Color(0xFF00B894),
                                  Color(0xFFFF8C42),
                                  Color(0xFF3A86FF),
                                  Color(0xFFFF4D9D),
                                  Color(0xFF00C2D1),
                                  Color(0xFFFFB703),
                                  Color(0xFF8B5CF6),
                                  Color(0xFFFF5A5F),
                                  Color(0xFF4361EE),
                                ];

                                final menuColor =
                                    menuColors[index % menuColors.length];

                                final hasChildren =
                                    menu['children'] != null &&
                                        menu['children'].isNotEmpty;

                                // MENU WITH CHILDREN
                                if (hasChildren) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 1,
                                    ),
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        dividerColor:
                                            Colors.transparent,
                                      ),
                                      child: ExpansionTile(
                                        minTileHeight: 50,
                                        expandedCrossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        tilePadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 0,
                                        ),
                                        childrenPadding:
                                            const EdgeInsets.only(
                                          left: 12,
                                          right: 12,
                                          bottom: 12,
                                        ),
                                        trailing: const SizedBox(),

                                        leading: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: Center(
                                            child: SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: menu['iconSvg'] != null
                                                  ? SvgPicture.network(
                                                      menu['iconSvg'],
                                                      width: 18,
                                                      height: 18,
                                                      fit:
                                                          BoxFit.contain,
                                                      colorFilter:
                                                          ColorFilter.mode(
                                                        menuColor,
                                                        BlendMode
                                                            .srcIn,
                                                      ),
                                                    )
                                                  : Icon(
                                                      Icons.menu,
                                                      size: 18,
                                                      color:
                                                          menuColor,
                                                    ),
                                            ),
                                          ),
                                        ),

                                        title: Text(
                                          menu['name'],
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight:
                                                FontWeight.w500,
                                            height: 1.1,
                                            color:
                                                Color(0xFF222222),
                                          ),
                                        ),

                                        children: menu['children']
                                            .map<Widget>((sub) {
                                          return Padding(
                                            padding: const EdgeInsets
                                                .only(top: 8),
                                            child: ListTile(
                                              minLeadingWidth: 0,
                                              horizontalTitleGap: 10,
                                              minVerticalPadding: 0,
                                              contentPadding:
                                                  const EdgeInsets
                                                      .symmetric(
                                                horizontal: 18,
                                                vertical: 0,
                                              ),
                                              leading: Container(
                                                width: 6,
                                                height: 6,
                                                decoration:
                                                    BoxDecoration(
                                                  color: menuColor,
                                                  shape:
                                                      BoxShape.circle,
                                                ),
                                              ),
                                              title: Text(
                                                sub['name'],
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow
                                                        .ellipsis,
                                                style:
                                                    const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.w500,
                                                  color: Color(
                                                      0xFF222222),
                                                ),
                                              ),
                                              onTap: () {
                                                Navigator.pop(
                                                    context);
                                                navigateToPage(
                                                    sub['mobileUrl']);
                                              },
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  );
                                }

                                // SINGLE MENU
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 1,
                                  ),
                                  child: ListTile(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    tileColor: Colors.white.withOpacity(0.90),
                                    minLeadingWidth: 0,
                                    horizontalTitleGap: 14,
                                    minVerticalPadding: 4,
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 0,
                                    ),

                                    leading: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: Center(
                                        child: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: menu['iconSvg'] !=
                                                  null
                                              ? SvgPicture.network(
                                                  menu['iconSvg'],
                                                  width: 18,
                                                  height: 18,
                                                  fit: BoxFit.contain,
                                                  colorFilter:
                                                      ColorFilter
                                                          .mode(
                                                    menuColor,
                                                    BlendMode.srcIn,
                                                  ),
                                                )
                                              : Icon(
                                                  Icons.menu,
                                                  size: 18,
                                                  color: menuColor,
                                                ),
                                        ),
                                      ),
                                    ),

                                    title: Text(
                                      menu['name'],
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight:
                                            FontWeight.w500,
                                        height: 1.1,
                                        color:
                                            Color(0xFF222222),
                                      ),
                                    ),

                                    onTap: () {
                                      Navigator.pop(context);
                                      navigateToPage(
                                          menu['mobileUrl']);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),

                          // FOOTER PROFILE
                          Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.35),
                              borderRadius:
                                  BorderRadius.circular(24),

                              border: Border.all(
                                color:
                                    Colors.white.withOpacity(0.5),
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFB388FF)
                                      .withOpacity(0.18),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                buildAvatar(),

                                const SizedBox(width: 14),

                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Admin User",
                                        style: TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),

                                      SizedBox(height: 4),

                                      Text(
                                        "Smart Education ERP",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withOpacity(0.65),
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: IconButton(
onPressed: () async {
  SharedPreferences prefs =
      await SharedPreferences.getInstance();

  await prefs.clear();

  Navigator.pushReplacementNamed(
    context,
    '/',
  );
},
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      color: Color(0xFF7B61FF),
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
      ),

      appBar: AppBar(
        leadingWidth: 42,
        titleSpacing: -6,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(
          color: primaryColor,
        ),

        title: Row(
          children: [
            Image.asset(
              "assets/images/img.png",
              height: 69,
            ),
          ],
        ),

        actions: [
          PopupMenuButton<String>(
            icon: buildAvatar(),
            onSelected: (value) async {
              if (value == "profile") {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProfilePage(userId: userId!),
                  ),
                );

                refreshPhoto();
} else if (value == "logout") {

  SharedPreferences prefs =
      await SharedPreferences.getInstance();

  await prefs.clear();

  Navigator.pushReplacementNamed(
    context,
    '/',
  );
}
            },

            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "profile",
                child: Row(
                  children: [
                    Icon(
                      Icons.person,
                      color: primaryColor,
                    ),
                    SizedBox(width: 10),
                    Text("Profile"),
                  ],
                ),
              ),

              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: Colors.red,
                    ),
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

      body: child,
    );
  }
}
