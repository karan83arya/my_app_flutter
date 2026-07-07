import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'dart:async';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/library/lib_add_book.dart';
import 'package:my_app/src/features/library/lib_bookmanagement.dart';
import 'package:my_app/src/features/library/lib_manage_book_request.dart';
import 'package:my_app/src/features/library/lib_book_penalty.dart';

const primaryColor = Color(0xFF5B2EFF);

const backgroundColor = Color(0xFFF5F7FB);

const textPrimary = Color(0xFF1F2937);

const textSecondary = Color(0xFF6B7280);

class LibraryDashboardPage extends StatefulWidget {
  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;
  final int? schoolId;

  const LibraryDashboardPage({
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
  State<LibraryDashboardPage> createState() =>
      _LibraryDashboardPageState();
}

class _LibraryDashboardPageState
    extends State<LibraryDashboardPage> {

Map<String, dynamic> analytics = {};
Map<String, dynamic> fineAnalytics = {

  "totalFine": 0.0,
  "collectedFine": 0.0,
  "pendingFine": 0.0,
  "waivedFine": 0.0,

  "completePayCount": 0,
  "partialPayCount": 0,
  "compromisePayCount": 0,
  "exemptedPayCount": 0,
};

bool analyticsLoading = true;
Timer? analyticsTimer;

List<dynamic> recentRequests = [];
List<dynamic> overdueBooks = [];

@override
void initState() {

  super.initState();

  loadAnalytics();

  loadRecentRequests();
  loadOverdueBooks();

  loadFineAnalytics();

  analyticsTimer = Timer.periodic(

    const Duration(seconds: 5),

    (timer) {

      loadAnalytics();

      loadRecentRequests();
      loadFineAnalytics();
    },
  );
}

Future<void> loadAnalytics() async {

  try {

    final data =
        await ApiService.getLibraryAnalytics(
      widget.schoolId!,
    );


    setState(() {

      analytics = data;

      analyticsLoading = false;
    });

  } catch (e) {

    print(e);
  }
}

Future<void> loadFineAnalytics() async {

  try {

    final data =
        await ApiService
            .getLibraryFineAnalytics(
      widget.schoolId!,
    );


    setState(() {

      fineAnalytics = data;
    });

  } catch (e) {

    print(e);
  }
}

@override
void dispose() {

  analyticsTimer?.cancel();

  super.dispose();
}

Future<void> loadRecentRequests() async {

  try {

    final data =
        await ApiService.getRecentLibraryRequests(
      widget.schoolId!,
    );


    setState(() {

      recentRequests = data;
    });

  } catch (e) {

    print(e);
  }
}

Future<void> loadOverdueBooks() async {

  try {

    final data =
        await ApiService.getOverdueBooks(
      widget.schoolId!,
    );


    setState(() {

      overdueBooks = data;
    });

  } catch (e) {

    print(e);
  }
}

  final List<Map<String, dynamic>> quickActions = [
    {
      "title": "Add Book",
      "icon": Icons.add,
      "color": Colors.green,
    },
    {
      "title": "Book List",
      "icon": Icons.menu_book,
      "color": Colors.deepPurple,
      "badge": "2",
    },
    {
      "title": "Requests",
      "icon": Icons.inventory_2_outlined,
      "color": Colors.cyan,
    },
    {
      "title": "Returns",
      "icon": Icons.keyboard_return,
      "color": Colors.orange,
    },
    {
      "title": "Overdue",
      "icon": Icons.warning_rounded,
      "color": Colors.red,
      "badge": "2",
    },
    {
      "title": "Fines",
      "icon": Icons.currency_rupee,
      "color": Colors.pink,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,


      child: Scaffold(
        backgroundColor: backgroundColor,
body: SafeArea(
  child: SingleChildScrollView(
    child: Column(
      children: [

        SupportHeader(
          topLabel: "Library",

          title: "Library Analytics",

          subtitle:
              "Track issued books, overdue returns and fines instantly.",

          imagePath: "assets/images/analytics.png",

          gradientColors: const [
            Color(0xFF5B2EFF),
            Color(0xFF8B5CF6),
          ],

          imageHeight: 290,
          imageWidth: 290,
          imageRight: -38,
          imageBottom: -107,
        ),

        Padding(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: 30,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              GridView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount: quickActions.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 74,
                ),
                itemBuilder: (_, index) {
                  return buildQuickActionCard(
                    quickActions[index],
                  );
                },
              ),

              const SizedBox(height: 28),

              buildSectionHeader("Analytics"),

              const SizedBox(height: 14),

GridView.count(

  shrinkWrap: true,

  physics:
      const NeverScrollableScrollPhysics(),

  crossAxisCount: 2,

  mainAxisSpacing: 12,

  crossAxisSpacing: 12,

  childAspectRatio: 1.8,

  children: [

    buildOverviewCard({
      "title": "Total Books",
      "value":
          "${analytics['totalBooks'] ?? 0}",
      "icon": Icons.menu_book,
      "color": Colors.deepPurple,
    }),

    buildOverviewCard({
      "title": "Available",
      "value":
          "${analytics['availableBooks'] ?? 0}",
      "icon": Icons.check_circle,
      "color": Colors.green,
    }),

    buildOverviewCard({
      "title": "Issued",
      "value":
          "${analytics['issuedBooks'] ?? 0}",
      "icon":
          Icons.people_alt_outlined,
      "color": Colors.blue,
    }),

    buildOverviewCard({
      "title": "Overdue",
      "value":
          "${analytics['overdueBooks'] ?? 0}",
      "icon": Icons.error,
      "color": Colors.red,
    }),

    buildOverviewCard({
      "title": "Pending",
      "value":
          "${analytics['pendingBooks'] ?? 0}",
      "icon": Icons.pending_actions,
      "color": Colors.orange,
    }),

    buildOverviewCard({
      "title": "Approved",
      "value":
          "${analytics['approvedBooks'] ?? 0}",
      "icon": Icons.verified,
      "color": Colors.teal,
    }),
  ],
),

const SizedBox(height: 24),

buildAnalyticsCard(),

const SizedBox(height: 24),

buildFineAnalyticsCard(),

              const SizedBox(height: 28),

              buildSectionHeader(
                "Recent Book Requests",
              ),

              const SizedBox(height: 14),

              ...recentRequests.map(
                (item) =>
                    buildRecentRequestCard(item),
              ),

              const SizedBox(height: 28),

              buildSectionHeader(
                "Overdue Books",
              ),

              const SizedBox(height: 14),

              ...overdueBooks.map(
                (item) =>
                    buildOverdueCard(item),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
),
      ),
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
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {},
          child: const Text(
            "View All",
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildQuickActionCard(
    Map<String, dynamic> item,
  ) {
    return InkWell(
      borderRadius:
          BorderRadius.circular(18),

onTap: () async {

  if (item['title'] == "Add Book") {

    final result = await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) => AddBookPage(

          menus: widget.menus,

          isLoadingMenus:
              widget.isLoadingMenus,

          photoUrl: widget.photoUrl,

          userId: widget.userId,

          navigateToPage:
              widget.navigateToPage,

          refreshPhoto:
              widget.refreshPhoto,
        ),
      ),
    );

    if (result == true) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Book added successfully",
          ),
        ),
      );
    }
  }

else if (item['title'] == "Book List") {

  await Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => BookManagementPage(

        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl: widget.photoUrl,

        userId: widget.userId,
        schoolId: widget.schoolId,

        navigateToPage:
            widget.navigateToPage,

        refreshPhoto:
            widget.refreshPhoto,
      ),
    ),
  );
}

else if (item['title'] == "Requests") {

  await Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => ManageBookRequestsPage(

        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl: widget.photoUrl,

        userId: widget.userId,
        schoolId: widget.schoolId,

        navigateToPage:
            widget.navigateToPage,

        refreshPhoto:
            widget.refreshPhoto,
      ),
    ),
  );
}

else if (item['title'] == "Returns") {

  await Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => ManageBookRequestsPage(

        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl: widget.photoUrl,

        userId: widget.userId,
        schoolId: widget.schoolId,

        navigateToPage:
            widget.navigateToPage,

        refreshPhoto:
            widget.refreshPhoto,

        initialStatus: "Granted",
      ),
    ),
  );
}

  else if (item['title'] == "Overdue") {

    // OPEN OVERDUE PAGE

  }

else if (item['title'] == "Fines") {

  await Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => BookPenaltyPage(

        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl: widget.photoUrl,

        userId: widget.userId,

        schoolId: widget.schoolId,

        navigateToPage:
            widget.navigateToPage,

        refreshPhoto:
            widget.refreshPhoto,
      ),
    ),
  );
}
},


      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color:
                        item['color']
                            .withOpacity(0.12),
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Icon(
                    item['icon'],
                    color: item['color'],
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    item['title'],
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight:
                          FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            if (item['badge'] != null)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration:
                      const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      item['badge'],
                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildOverviewCard(
    Map<String, dynamic> item,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  item['color']
                      .withOpacity(0.12),
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              item['icon'],
              color: item['color'],
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    item['value'],
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                      color: item['color'],
                      height: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  item['title'],
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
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

  Widget buildAnalyticsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(26),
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
            "Request Status",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: CircularProgressIndicator(
                        value: 0.75,
                        strokeWidth: 16,
                        backgroundColor:
                            Colors.grey.shade200,
                        valueColor:
                            const AlwaysStoppedAnimation(
                          Colors.green,
                        ),
                      ),
                    ),

                    Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: const [
                        Text(
                          "72",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Total",
                          style: TextStyle(
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  children: [
                    buildLegendItem(
                      "Approved",
                      Colors.green,
                      "42%",
                    ),
                    const SizedBox(height: 14),
                    buildLegendItem(
                      "Granted",
                      Colors.orange,
                      "25%",
                    ),
                    const SizedBox(height: 14),
                    buildLegendItem(
                      "Overdue",
                      Colors.red,
                      "14%",
                    ),
                    const SizedBox(height: 14),
                    buildLegendItem(
                      "Returned",
                      Colors.blue,
                      "19%",
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          const Text(
            "Books Issued This Week",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                buildBar(40),
                buildBar(60),
                buildBar(70),
                buildBar(55),
                buildBar(90),
                buildBar(110),
                buildBar(85),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: const [
              Text("Mon"),
              Text("Tue"),
              Text("Wed"),
              Text("Thu"),
              Text("Fri"),
              Text("Sat"),
              Text("Sun"),
            ],
          ),
        ],
      ),
    );
  }

Widget buildFineAnalyticsCard() {

  final totalFine =
      (fineAnalytics['totalFine'] as num?)
              ?.toDouble() ??
          0.0;

  final collectedFine =
      (fineAnalytics['collectedFine'] as num?)
              ?.toDouble() ??
          0.0;

  final pendingFine =
      (fineAnalytics['pendingFine'] as num?)
              ?.toDouble() ??
          0.0;

  final waivedFine =
      (fineAnalytics['waivedFine'] as num?)
              ?.toDouble() ??
          0.0;

  final recoveryPercent =
      totalFine == 0
          ? 0.0
          : collectedFine / totalFine;

  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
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
          "Fine Overview",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textPrimary,
          ),
        ),

        const SizedBox(height: 18),

        // TOP SUMMARY CARDS

        GridView.count(

          shrinkWrap: true,

          physics:
              const NeverScrollableScrollPhysics(),

          crossAxisCount: 2,

          crossAxisSpacing: 12,

          mainAxisSpacing: 12,

          childAspectRatio: 1.7,

          children: [

            buildFineCard(
              title: "Total Fine",
              value:
                  "₹${totalFine.toStringAsFixed(0)}",
              icon: Icons.currency_rupee,
              color: Colors.deepPurple,
            ),

            buildFineCard(
              title: "Collected",
              value:
                  "₹${collectedFine.toStringAsFixed(0)}",
              icon: Icons.wallet,
              color: Colors.green,
            ),

            buildFineCard(
              title: "Pending",
              value:
                  "₹${pendingFine.toStringAsFixed(0)}",
              icon: Icons.error,
              color: Colors.red,
            ),

            buildFineCard(
              title: "Waived",
              value:
                  "₹${waivedFine.toStringAsFixed(0)}",
              icon: Icons.block,
              color: Colors.orange,
            ),
          ],
        ),

        const SizedBox(height: 18),

        // FINE RECOVERY

        Container(

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius:
                BorderRadius.circular(18),
          ),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              const Text(
                "Fine Recovery",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Row(

                crossAxisAlignment:
                    CrossAxisAlignment.center,

                children: [

                  // DONUT CHART

                  SizedBox(

                    width: 100,
                    height: 100,

                    child: Stack(

                      alignment: Alignment.center,

                      children: [

                        SizedBox(

                          width: 100,
                          height: 100,

                          child:
                              CircularProgressIndicator(

                            value:
                                recoveryPercent,

                            strokeWidth: 12,

                            backgroundColor:
                                Colors.grey.shade200,

                            valueColor:
                                const AlwaysStoppedAnimation(
                              Colors.green,
                            ),
                          ),
                        ),

                        Column(

                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            Text(

                              "${(recoveryPercent * 100).toStringAsFixed(0)}%",

                              style:
                                  const TextStyle(

                                fontSize: 22,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const Text(

                              "Recovered",

                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 20),

                  // PROGRESS BARS

                  Expanded(

                    child: Column(

                      children: [

                        buildFineProgress(

                          title: "Collected",

                          value:
                              "₹${collectedFine.toStringAsFixed(0)}",

                          progress:
                              totalFine == 0
                                  ? 0
                                  : collectedFine /
                                      totalFine,

                          color: Colors.green,
                        ),

                        const SizedBox(height: 12),

                        buildFineProgress(

                          title: "Pending",

                          value:
                              "₹${pendingFine.toStringAsFixed(0)}",

                          progress:
                              totalFine == 0
                                  ? 0
                                  : pendingFine /
                                      totalFine,

                          color: Colors.red,
                        ),

                        const SizedBox(height: 12),

                        buildFineProgress(

                          title: "Waived",

                          value:
                              "₹${waivedFine.toStringAsFixed(0)}",

                          progress:
                              totalFine == 0
                                  ? 0
                                  : waivedFine /
                                      totalFine,

                          color: Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // PAYMENT TYPES

        Container(

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(

            color: Colors.deepPurple.shade50,

            borderRadius:
                BorderRadius.circular(18),
          ),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              const Text(

                "Payment Types",

                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 14),

              GridView.count(

                shrinkWrap: true,

                physics:
                    const NeverScrollableScrollPhysics(),

                crossAxisCount: 2,

                crossAxisSpacing: 10,

                mainAxisSpacing: 10,

                childAspectRatio: 3.2,

                children: [

                  buildPaymentTypeCard(

                    "Complete Pay",

                    Colors.green,

                    "${fineAnalytics['completePayCount'] ?? 0}",
                  ),

                  buildPaymentTypeCard(

                    "Partial Pay",

                    Colors.orange,

                    "${fineAnalytics['partialPayCount'] ?? 0}",
                  ),

                  buildPaymentTypeCard(

                    "Compromise",

                    Colors.deepPurple,

                    "${fineAnalytics['compromisePayCount'] ?? 0}",
                  ),

                  buildPaymentTypeCard(

                    "Exempted",

                    Colors.blue,

                    "${fineAnalytics['exemptedPayCount'] ?? 0}",
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ── Replace the old buildPaymentType with this card version ──
Widget buildPaymentTypeCard(
  String title,
  Color color,
  String count,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.65),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
        ),
        Text(
          count,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    ),
  );
}

Widget buildFineCard({

  required String title,

  required String value,

  required IconData icon,

  required Color color,

}) {

  return Container(

    padding: const EdgeInsets.all(14),

    decoration: BoxDecoration(

      color: Colors.grey.shade50,

      borderRadius:
          BorderRadius.circular(18),
    ),

    child: Row(

      children: [

        Container(

          width: 46,
          height: 46,

          decoration: BoxDecoration(

            color:
                color.withOpacity(0.12),

            borderRadius:
                BorderRadius.circular(14),
          ),

          child: Icon(
            icon,
            color: color,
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

                value,

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.bold,

                  color: color,
                ),
              ),

              const SizedBox(height: 4),

              Text(

                title,

                style: const TextStyle(

                  fontSize: 12,

                  color: textSecondary,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget buildFineProgress({

  required String title,

  required String value,

  required double progress,

  required Color color,

}) {

  return Column(

    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      Row(

        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

        children: [

          Text(

            title,

            style: const TextStyle(

              fontWeight:
                  FontWeight.w700,
            ),
          ),

          Text(

            value,

            style: TextStyle(

              color: color,

              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),

      const SizedBox(height: 8),

      ClipRRect(

        borderRadius:
            BorderRadius.circular(20),

        child: LinearProgressIndicator(

          value: progress,

          minHeight: 8,

          backgroundColor:
              Colors.grey.shade200,

          valueColor:
              AlwaysStoppedAnimation(
            color,
          ),
        ),
      ),
    ],
  );
}

Widget buildPaymentType(

  String title,

  Color color,

  String count,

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

            fontWeight:
                FontWeight.w600,
          ),
        ),
      ),

      Text(

        count,

        style: TextStyle(

          color: color,

          fontWeight:
              FontWeight.bold,
        ),
      ),
    ],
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

  Widget buildBar(double height) {
    return Container(
      width: 22,
      height: height,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius:
            BorderRadius.circular(20),
      ),
    );
  }

Widget buildRecentRequestCard(
  Map<String, dynamic> item,
) {

  Color statusColor = Colors.orange;

  if (item['status'] == "Approved") {
    statusColor = Colors.green;
  }

  else if (item['status'] == "Granted") {
    statusColor = Colors.blue;
  }

  else if (item['status'] == "Returned") {
    statusColor = Colors.purple;
  }

  else if (item['status'] == "Pending") {
    statusColor = Colors.orange;
  }

  return InkWell(

    borderRadius:
        BorderRadius.circular(22),

    onTap: () {},

    child: Container(

      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.03),

            blurRadius: 10,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(

        children: [

          ClipRRect(

            borderRadius:
                BorderRadius.circular(14),

            child: Image.network(

              item['image'] ?? "",

              width: 64,
              height: 84,

              fit: BoxFit.cover,

              errorBuilder:
                  (_, __, ___) {

                return Container(

                  width: 64,
                  height: 84,

                  color: Colors.grey.shade200,

                  child: const Icon(
                    Icons.menu_book,
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Row(

                  children: [

                    Expanded(

                      child: Text(

                        item['title'] ?? "",

                        maxLines: 1,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            const TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,

                          color:
                              textPrimary,
                        ),
                      ),
                    ),

                    buildStatusChip(
                      item['status'] ?? "",
                      statusColor,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(

                  item['author'] ?? "",

                  style: const TextStyle(

                    fontSize: 14,

                    color: textSecondary,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                Row(

                  children: [

                    const Icon(

                      Icons.person_outline,

                      size: 16,

                      color:
                          textSecondary,
                    ),

                    const SizedBox(width: 5),

                    Expanded(

                      child: Text(

                        item['requesterName'] ?? "",

                        style:
                            const TextStyle(

                          fontSize: 14,

                          fontWeight:
                              FontWeight.w600,

                          color:
                              textPrimary,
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
    ),
  );
}

Widget buildOverdueCard(
  Map<String, dynamic> item,
) {

  final overdueDays =
      item['overdueDays'] ?? 0;

  final finePerDay =
      (item['finePerDay'] ?? 0);

  final totalFine =
      overdueDays * finePerDay;

  return Container(

    margin: const EdgeInsets.only(
      bottom: 14,
    ),

    padding: const EdgeInsets.all(14),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(22),

      border: Border.all(
        color:
            Colors.red.withOpacity(0.2),
      ),
    ),

    child: Row(

      children: [

        ClipRRect(

          borderRadius:
              BorderRadius.circular(14),

          child: Image.network(

            item['image'] ?? "",

            width: 64,
            height: 84,

            fit: BoxFit.cover,

            errorBuilder:
                (_, __, ___) {

              return Container(

                width: 64,
                height: 84,

                color: Colors.grey.shade200,

                child: const Icon(
                  Icons.menu_book,
                ),
              );
            },
          ),
        ),

        const SizedBox(width: 12),

        Expanded(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              Text(

                item['title'] ?? "",

                maxLines: 1,

                overflow:
                    TextOverflow.ellipsis,

                style: const TextStyle(

                  fontSize: 17,

                  fontWeight:
                      FontWeight.bold,

                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(

                item['requesterName'] ?? "",

                style: const TextStyle(

                  color: textSecondary,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              Row(

                children: [

                  Container(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),

                    decoration:
                        BoxDecoration(

                      color: Colors.red
                          .withOpacity(
                        0.12,
                      ),

                      borderRadius:
                          BorderRadius
                              .circular(
                        30,
                      ),
                    ),

                    child: Text(

                      "$overdueDays days late",

                      style:
                          const TextStyle(

                        color: Colors.red,

                        fontWeight:
                            FontWeight.bold,

                        fontSize: 11,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Text(

                    "₹$totalFine",

                    style:
                        const TextStyle(

                      fontSize: 16,

                      fontWeight:
                          FontWeight.bold,

                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget buildStatusChip(
    String title,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color:
            color.withOpacity(0.12),
        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight:
              FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
