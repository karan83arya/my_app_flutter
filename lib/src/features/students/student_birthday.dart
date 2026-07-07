import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:my_app/src/core/api/api_service.dart';

import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';

class TodaysBirthdaysPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int schoolId;

  const TodaysBirthdaysPage({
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
  State<TodaysBirthdaysPage> createState() => _TodaysBirthdaysPageState();
}

class _TodaysBirthdaysPageState extends State<TodaysBirthdaysPage> {
  bool isLoading = true;
  List birthdays = [];
  int activeIndex = 0;
  String searchQuery = '';

  final CarouselSliderController carouselController = CarouselSliderController();
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadBirthdays();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadBirthdays() async {
    try {
      final data = await ApiService.getTodayBirthdays(widget.schoolId);
      setState(() {
        birthdays = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  List get filteredBirthdays {
    if (searchQuery.isEmpty) return birthdays;
    return birthdays.where((student) {
      final name =
          "${student['firstName'] ?? ''} ${student['lastName'] ?? ''}".toLowerCase();
      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  // ─── Birthday Card ────────────────────────────────────────────────────────

  Widget _birthdayCarouselCard(dynamic student) {
    final String fullName =
        "${student['firstName'] ?? ''} ${student['lastName'] ?? ''}".trim();
    final String? profileImage = student['profileImage']?.toString();
    final bool hasImage = profileImage != null && profileImage.isNotEmpty;

    final Color avatarBg = AvatarUtils.getAvatarColor(fullName);
    final Color avatarText = AvatarUtils.getTextColor(fullName);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD8B4FE), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7F5CFF).withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Heart icon top right
            Align(
              alignment: Alignment.topRight,
              child: Icon(Icons.favorite, color: Colors.pinkAccent.shade100, size: 20),
            ),
            const SizedBox(height: 4),

            // Avatar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB084FA), Color(0xFF7F5CFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7F5CFF).withOpacity(0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: hasImage ? Colors.transparent : avatarBg,
                    backgroundImage:
                        hasImage ? NetworkImage(profileImage) : null,
                    child: hasImage
                        ? null
                        : Text(
                            AvatarUtils.getInitial(fullName),
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: avatarText,
                            ),
                          ),
                  ),
                ),
                // Small confetti badge
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Text("🎉", style: TextStyle(fontSize: 14)),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Name
            Text(
              fullName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E1B4B),
                letterSpacing: 0.2,
              ),
            ),

            const SizedBox(height: 8),

            // Class chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EBFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school, size: 13, color: Color(0xFF7F5CFF)),
                  const SizedBox(width: 5),
                  Text(
                    student['className'] ?? '',
                    style: const TextStyle(
                      color: Color(0xFF6A4CFF),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Happy Birthday badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB47CFE), Color(0xFF7F5CFF)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7F5CFF).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("🎂", style: TextStyle(fontSize: 14)),
                  SizedBox(width: 6),
                  Text(
                    "Happy Birthday!",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Info rows
            _infoRow(
              Icons.calendar_today_outlined,
              "Date of Birth",
              student['dateOfBirth']?.toString() ?? '-',
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.cake_outlined,
              "Age",
              "${student['age'] ?? '-'} Years",
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.school_outlined,
              "Class",
              student['className'] ?? '-',
            ),

            const SizedBox(height: 18),

            // Send birthday wishes button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.card_giftcard, size: 18),
                label: const Text(
                  "Send Birthday Wishes",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7F5CFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF7F5CFF).withOpacity(0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _infoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDE9FE), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF7F5CFF), size: 18),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1E1B4B),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Row ────────────────────────────────────────────────────────────

  Widget _statsRow() {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final now = DateTime.now();
    final dateLabel = "${now.day} ${months[now.month - 1]} ${now.year}";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          _statItem(Icons.calendar_month_outlined, dateLabel, "Today"),
          _statDivider(),
          _statItem(Icons.groups_outlined, birthdays.length.toString(), "Students"),
          _statDivider(),
          _statItem(Icons.celebration_outlined, birthdays.length.toString(), "Birthdays"),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF7F5CFF), size: 22),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF1E1B4B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(width: 1, height: 40, color: const Color(0xFFE5E7EB));
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: const Column(
        children: [
          Text("🎂", style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text(
            "No birthdays today",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1B4B),
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Check back tomorrow!",
            style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  // ─── Search Bar ───────────────────────────────────────────────────────────

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: (val) => setState(() => searchQuery = val),
                decoration: InputDecoration(
                  hintText: "Search student...",
                  hintStyle: const TextStyle(
                    color: Color(0xFFBBB6C8),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF9CA3AF),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.tune,
              color: Color(0xFF7F5CFF),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,
      child: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF7F5CFF),
              ),
            )
         : Container(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/images/cardbg.png'),
        fit: BoxFit.cover,
      ),
    ),
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
                  // ── Support Header ─────────────────────────────────────
                  SupportHeader(
                    topLabel: "Students",
                    title: "Birthday Stars 🎉",
                    subtitle:
                        "Let's celebrate the special day of our amazing students!",
                    imagePath: "assets/images/cake.png",
                    gradientColors: const [
                      Color(0xFF8B5CF6),
                      Color(0xFF6D28D9),
                    ],
                    imageHeight: 330,
                    imageRight: -180,
                    imageBottom: -70,
                  ),

                  const SizedBox(height: 4),

                  // ── Stats Row ──────────────────────────────────────────
                  _statsRow(),

                  const SizedBox(height: 20),

                  // ── Birthday Content ───────────────────────────────────
                  if (filteredBirthdays.isEmpty)
                    _emptyState()
                  else
                    Column(
                      children: [
                        // Carousel
                        SizedBox(
                          height: 520,
                          child: CarouselSlider.builder(
                            carouselController: carouselController,
                            itemCount: filteredBirthdays.length,
                            options: CarouselOptions(
                              height: 520,
                              enlargeCenterPage: true,
                              viewportFraction: 0.78,
                              enableInfiniteScroll:
                                  filteredBirthdays.length > 1,
                              onPageChanged: (index, reason) {
                                setState(() => activeIndex = index);
                              },
                            ),
                            itemBuilder: (context, index, realIndex) {
                              return _birthdayCarouselCard(
                                filteredBirthdays[index],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Page indicator
                        AnimatedSmoothIndicator(
                          activeIndex: activeIndex,
                          count: filteredBirthdays.length,
                          effect: WormEffect(
                            dotHeight: 9,
                            dotWidth: 9,
                            activeDotColor: const Color(0xFF7F5CFF),
                            dotColor: Colors.grey.shade300,
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                ],
              ),
            ),
         ),
    );
  }
}
