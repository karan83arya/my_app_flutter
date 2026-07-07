import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/core/api/api_service.dart';

const primaryColor = Color(0xFF2563EB);

const backgroundColor = Color(0xFFF5F7FB);

const textPrimary = Color(0xFF1F2937);

const textSecondary = Color(0xFF6B7280);

class StudentLibraryDashboardPage
    extends StatefulWidget {

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final int? schoolId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;



  const StudentLibraryDashboardPage({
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
  State<StudentLibraryDashboardPage>
      createState() =>
          _StudentLibraryDashboardPageState();
}

class _StudentLibraryDashboardPageState
    extends State<StudentLibraryDashboardPage> {

  bool showOverdueMessage = true;

bool isLoading = true;

String studentName = "Student";

Map<String, dynamic> analytics = {};

List borrowedBooks = [];

List overdueBooks = [];

  final List<Map<String, dynamic>>
      quickActions = [
    {
      "title": "Search Books",
      "icon": Icons.search_rounded,
      "color": Colors.blue,
    },
    {
      "title": "My Loans",
      "icon": Icons.menu_book,
      "color": Colors.green,
    },
    {
      "title": "My Requests",
      "icon": Icons.mark_chat_read_outlined,
      "color": Colors.cyan,
    },
    {
      "title": "My History",
      "icon": Icons.history,
      "color": Colors.orange,
    },
  ];

@override
void initState() {

  super.initState();

  loadDashboard();
}

Future<void> loadDashboard() async {

  try {

    final response =
        await ApiService
            .getStudentLibraryDashboard(

      widget.schoolId ?? 0,
      widget.userId ?? 0,
    );

    final analyticsData =
        response['analytics'] ?? {};

    setState(() {

      studentName =
          analyticsData[
                  'studentName']
              ?? 'Student';

      analytics = analyticsData;

      borrowedBooks =
          response[
                  'borrowedBooks']
              ?? [];

      overdueBooks =
          response[
                  'overdueBooks']
              ?? [];

      showOverdueMessage =
          overdueBooks.isNotEmpty;

      isLoading = false;
    });

  } catch (e) {

    print(e);

    setState(() {

      isLoading = false;
    });
  }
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

      child: Scaffold(
        backgroundColor:
            backgroundColor,

        body: SafeArea(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  "Hello, $studentName! 👋",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight:
                        FontWeight.w800,
                    color: textPrimary,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Welcome back to your library",
                  style: TextStyle(
                    fontSize: 16,
                    color: textSecondary,
                    fontWeight:
                        FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 28),

                buildSummarySection(),

                if (showOverdueMessage)
                  const SizedBox(height: 22),

                if (showOverdueMessage)
                  buildOverdueMessage(),

                const SizedBox(height: 26),

                buildQuickActions(),

                const SizedBox(height: 28),

                buildSectionHeader(
                  "Currently Borrowed",
                ),

                const SizedBox(height: 16),

                ...borrowedBooks.map(
                  (item) =>
                      buildBorrowedBookCard(
                    item,
                  ),
                ),

                const SizedBox(height: 28),

                buildSectionHeader(
                  "Overdue Books",
                ),

                const SizedBox(height: 16),

                ...overdueBooks.map(
                  (item) =>
                      buildOverdueBookCard(
                    item,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

Widget buildSummarySection() {

  return Container(

    padding: const EdgeInsets.all(20),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(28),

      boxShadow: [

        BoxShadow(

          color:
              Colors.black.withOpacity(0.03),

          blurRadius: 12,

          offset: const Offset(0, 4),
        ),
      ],
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        const Text(

          "My Library Analytics",

          style: TextStyle(

            fontSize: 20,

            fontWeight:
                FontWeight.w800,

            color: textPrimary,
          ),
        ),

        const SizedBox(height: 24),

        GridView.count(

          shrinkWrap: true,

          physics:
              const NeverScrollableScrollPhysics(),

          crossAxisCount: 2,

          crossAxisSpacing: 12,

          mainAxisSpacing: 12,

          childAspectRatio: 1.75,

          children: [

            buildOverviewCard({
              "title": "Borrowed",
              "value":
                  "${analytics['borrowedBooks'] ?? 0}",
              "icon": Icons.menu_book,
              "color": Colors.deepPurple,
            }),

            buildOverviewCard({
              "title": "Requested",
              "value":
                  "${analytics['requestedBooks'] ?? 0}",
              "icon": Icons.bookmark,
              "color": Colors.blue,
            }),

            buildOverviewCard({
              "title": "Overdue",
              "value":
                  "${analytics['overdueBooks'] ?? 0}",
              "icon": Icons.warning_rounded,
              "color": Colors.red,
            }),

            buildOverviewCard({
              "title": "Fine Due",
              "value":
                  "₹${analytics['totalFine'] ?? 0}",
              "icon": Icons.currency_rupee,
              "color": Colors.green,
            }),
          ],
        ),
      ],
    ),
  );
}

  Widget buildLegendItem(
    String title,
    Color color,
    String value,
  ) {

    return Row(

      children: [

        Container(

          width: 10,
          height: 10,

          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(

          child: Text(

            title,

            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Text(

          value,

          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget buildOverviewCard(
    Map<String, dynamic> item,
  ) {

    return Container(

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(

        color: Colors.grey.shade50,

        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Row(

        children: [

          Container(

            width: 44,
            height: 44,

            decoration: BoxDecoration(

              color:
                  item['color']
                      .withOpacity(0.12),

              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),

            child: Icon(

              item['icon'],

              color: item['color'],
            ),
          ),

          const SizedBox(width: 12),

          Expanded(

            child: Column(

              mainAxisAlignment:
                  MainAxisAlignment.center,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  item['value'],

                  style: TextStyle(

                    fontSize: 20,

                    fontWeight:
                        FontWeight.bold,

                    color: item['color'],
                  ),
                ),

                const SizedBox(height: 4),

                Text(

                  item['title'],

                  style: const TextStyle(

                    fontSize: 12,

                    fontWeight:
                        FontWeight.w600,

                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOverdueMessage() {

    return Container(
      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color:
            const Color(0xFFFFF1F2),

        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),

      child: const Row(
        children: [

          Icon(
            Icons.warning_rounded,
            color: Colors.red,
            size: 28,
          ),

          SizedBox(width: 12),

          Expanded(
            child: Text(
              "You have overdue books. Please return them immediately.",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildQuickActions() {

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        const Text(
          "Quick Actions",
          style: TextStyle(
            fontSize: 22,
            fontWeight:
                FontWeight.w800,
            color: textPrimary,
          ),
        ),

        const SizedBox(height: 18),

        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,

          children: quickActions.map(
            (item) {

              return Column(
                children: [

                  Container(
                    width: 70,
                    height: 70,

                    decoration:
                        BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.03),
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: Icon(
                      item['icon'],
                      color: item['color'],
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: 80,

                    child: Text(
                      item['title'],
                      textAlign:
                          TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  Widget buildSectionHeader(
    String title,
  ) {

    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,

      children: [

        Text(
          title,

          style: const TextStyle(
            fontSize: 24,
            fontWeight:
                FontWeight.w800,
            color: textPrimary,
          ),
        ),

        TextButton(
          onPressed: () {},

          child: const Text(
            "View All",
          ),
        ),
      ],
    );
  }

  Widget buildBorrowedBookCard(
    Map<String, dynamic> item,
  ) {

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),
      ),

      child: Row(
        children: [

          ClipRRect(
            borderRadius:
                BorderRadius.circular(16),

            child: Image.network(

  item['image'] ?? "",

  width: 72,
  height: 98,

  fit: BoxFit.cover,

  errorBuilder:
      (_, __, ___) {

    return Container(

      width: 72,
      height: 98,

      color: Colors.grey.shade200,

      child: const Icon(
        Icons.menu_book,
        size: 30,
      ),
    );
  },
),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  item['title'],
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  item['author'],
                ),

                const SizedBox(height: 10),

                Text(
                  "Due: ${item['dueDate'] ?? ''}",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOverdueBookCard(
    Map<String, dynamic> item,
  ) {

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        border: Border.all(
          color: Colors.red.shade100,
        ),
      ),

      child: Row(
        children: [

          ClipRRect(
            borderRadius:
                BorderRadius.circular(16),

            child: Image.network(
              item['image'],
              width: 72,
              height: 98,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

Text(

  item['title'] ?? "",

  maxLines: 1,

  overflow: TextOverflow.ellipsis,

  style: const TextStyle(
    fontWeight: FontWeight.bold,
  ),
),

                const SizedBox(height: 6),

Text(

  item['author'] ?? "",

  maxLines: 1,

  overflow: TextOverflow.ellipsis,
),

                const SizedBox(height: 10),

                Text(
                  "${item['overdueDays']} days overdue",
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),

          Text(
            "₹${item['fineAmount']}",
            style: const TextStyle(
              color: Colors.red,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

}
