import 'package:flutter/material.dart';
import 'package:my_app/src/features/admission/admission_raise_enquiry.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF6A35FF);

const backgroundColor = Color(0xFFF5F6FB);

const textPrimary = Color(0xFF1F2937);

const textSecondary = Color(0xFF6B7280);

class AdmissionDashboardPage extends StatefulWidget {

  final List menus;

  final bool isLoadingMenus;

  final String? photoUrl;

  final int? userId;

  final int? schoolId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const AdmissionDashboardPage({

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
  State<AdmissionDashboardPage> createState() =>
      _AdmissionDashboardPageState();
}

class _AdmissionDashboardPageState
    extends State<AdmissionDashboardPage> {

  bool loading = true;

  List enquiries = [];

  String selectedFilter = "All";

  Map<String, int> analytics = {

    "all": 0,

    "new": 0,

    "contacted": 0,

    "scheduled": 0,

    "admitted": 0,

    "rejected": 0,
  };

  final List<Map<String, dynamic>> quickActions = [

    {
      "title": "Raise",
      "icon": Icons.add,
      "color": Color(0xFF6A35FF),
    },

    {
      "title": "Enquiries",
      "icon": Icons.groups_rounded,
      "color": Color(0xFF2196F3),
    },

    {
      "title": "Follow Ups",
      "icon": Icons.notifications_rounded,
      "color": Color(0xFFFF9800),
    },

    {
      "title": "Scheduled",
      "icon": Icons.calendar_month_rounded,
      "color": Color(0xFF34C759),
    },

    {
      "title": "Admissions",
      "icon": Icons.school_rounded,
      "color": Color(0xFFFF2D55),
    },

    {
      "title": "Reports",
      "icon": Icons.bar_chart_rounded,
      "color": Color(0xFFFF3B30),
    },
  ];

  @override
  void initState() {

    super.initState();

    fetchDashboard();
  }

  Future<void> fetchDashboard() async {

    try {

      final data =
          await ApiService.getAdmissionEnquiries(
        widget.schoolId!,
      );

      print(data);

      int all = data.length;

      int newCount = 0;

      int contacted = 0;

      int scheduled = 0;

      int admitted = 0;

      int rejected = 0;

      for (var item in data) {

        final status =
            (item['enquiryStatus'] ?? '')
                .toString()
                .toLowerCase();

        if (status == "new") {

          newCount++;
        }

        else if (status == "contacted") {

          contacted++;
        }

        else if (status == "scheduled") {

          scheduled++;
        }

        else if (status == "admitted") {

          admitted++;
        }

        else if (status == "rejected") {

          rejected++;
        }
      }

      setState(() {

        enquiries = data;

        analytics = {

          "all": all,

          "new": newCount,

          "contacted": contacted,

          "scheduled": scheduled,

          "admitted": admitted,

          "rejected": rejected,
        };

        loading = false;
      });

    } catch (e) {

      print(e);

      setState(() {

        loading = false;
      });
    }
  }

  Color getStatusColor(String status) {

    switch (status.toLowerCase()) {

      case "new":
        return const Color.fromARGB(255, 255, 112, 136);

      case "contacted":
        return const Color.fromARGB(255, 255, 185, 79);

      case "scheduled":
        return const Color.fromARGB(255, 134, 91, 253);

      case "admitted":
        return const Color.fromARGB(255, 55, 179, 98);

      case "rejected":
        return const Color.fromARGB(255, 223, 84, 74);

      default:
        return primaryColor;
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

      child: Scaffold(

        backgroundColor: backgroundColor,

        body: loading

            ? const Center(

                child:
                    CircularProgressIndicator(
                  color: primaryColor,
                ),
              )

            : SafeArea(

                child: SingleChildScrollView(

                  child: Padding(

                    padding: const EdgeInsets.only(
                      bottom: 120,
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [


                        buildHeroBanner(),

                        const SizedBox(height: 12),

                        buildQuickActions(),

                        const SizedBox(height: 12),

                        buildAnalyticsSection(),

                        const SizedBox(height: 12),

                        buildConversionCard(),

                        const SizedBox(height: 16),

                        buildSectionHeader(
                          "Recent Enquiries",
                          showViewAll: true,
                        ),

                        const SizedBox(height: 12),

                        buildRecentEnquiries(),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildHeroBanner() {

    return Container(

      margin: const EdgeInsets.symmetric(
        horizontal: 12,
      ),

      height: 200,

      decoration: BoxDecoration(

        borderRadius:
            BorderRadius.circular(28),

        gradient: const LinearGradient(

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,

colors: [

  Color(0xFF7C5CFF),

  Color(0xFFB08CFF),

  Color(0xFFFFD6C8),
],
        ),
      ),

      child: Stack(

        children: [

          Positioned(

            top: -20,
            right: -40,

            child: Container(

              width: 200,
              height: 200,

              decoration: BoxDecoration(

                color:
                    Colors.white.withOpacity(
                  0.05,
                ),

                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(

            bottom: -50,
            left: -30,

            child: Container(

              width: 180,
              height: 180,

              decoration: BoxDecoration(

                color:
                    Colors.white.withOpacity(
                  0.05,
                ),

                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(

            padding: const EdgeInsets.all(20),

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Row(

                  children: [

                    Container(

                      padding:
                          const EdgeInsets.all(4),

                      decoration: BoxDecoration(

                        color:
                            Colors.white.withOpacity(
                          0.16,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),

                      child: const Icon(

                        Icons.badge_rounded,

                        color: Colors.white,

                        size: 18,
                      ),
                    ),

                    const SizedBox(width: 5),

                    const Text(

                      "Admissions",

                      style: TextStyle(

                        color: Colors.white,

                        fontSize: 14,

                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                const Text(

                  "Enquiry Dashboard",

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 22,

                    fontWeight: FontWeight.w800,

                    
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Track enquiries and admission\nconversions instantly.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 10),

                InkWell(

onTap: () {

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) => RaiseEnquiryPage(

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
},

                  child: Container(

                    padding:
                        const EdgeInsets.symmetric(

                      horizontal: 10,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(

                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        8,
                      ),
                    ),

                    child: const Row(

                      mainAxisSize:
                          MainAxisSize.min,

                      children: [

                        Icon(

                          Icons.add_rounded,

                          color: primaryColor,

                          size: 20,
                        ),

                        SizedBox(width: 5),

                        Text(

                          "Raise Enquiry",

                          style: TextStyle(

                            color: primaryColor,

                            fontSize: 14,

                            
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

Widget buildSectionHeader(
  String title, {
  bool showViewAll = false,
}) {

  return Padding(

    padding: const EdgeInsets.symmetric(
      horizontal: 18,
    ),

    child: Row(

      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,

      children: [

        Text(

          title,

          style: const TextStyle(

            fontSize: 22,

            fontWeight: FontWeight.w500,

            color: textPrimary,
          ),
        ),

        if (showViewAll)

          GestureDetector(

            onTap: () {

              widget.navigateToPage(
                "admission_enquiries",
              );
            },

            child: const Text(

              "View All",

              style: TextStyle(

                color: primaryColor,

                fontWeight: FontWeight.w700,

                fontSize: 15,
              ),
            ),
          ),
      ],
    ),
  );
}

  Widget buildQuickActions() {

    return SizedBox(

      height: 100,

      child: ListView.separated(

        padding: const EdgeInsets.symmetric(
          horizontal: 14,
        ),

        scrollDirection: Axis.horizontal,

        itemCount: quickActions.length,

        separatorBuilder: (_, __) =>
            const SizedBox(width: 8),

        itemBuilder: (_, index) {

          final item =
              quickActions[index];

          return InkWell(

            borderRadius:
                BorderRadius.circular(20),

onTap: () {

  if (item['title'] ==
      "Raise") {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) =>
            RaiseEnquiryPage(

          menus: widget.menus,

          isLoadingMenus:
              widget.isLoadingMenus,

          photoUrl:
              widget.photoUrl,

          schoolId: widget.schoolId,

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

  else {

    widget.navigateToPage(
      "admission_enquiries",
    );
  }
},
            child: Container(

              width: 90,

              padding: const EdgeInsets.all(
                5,
              ),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  15,
                ),

                boxShadow: [

                  BoxShadow(

                    color:
                        Colors.black.withOpacity(
                      0.04,
                    ),

                    blurRadius: 12,

                    offset:
                        const Offset(0, 5),
                  ),
                ],
              ),

              child: Column(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Container(

                    width: 45,
                    height: 45,

                    decoration: BoxDecoration(

                      color: item['color']
                          .withOpacity(0.12),

                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),

                    child: Icon(

                      item['icon'],

                      color: item['color'],

                      size: 22,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(

                    item['title'],

                    textAlign: TextAlign.center,

                    style: const TextStyle(

                      fontSize: 14,

                      fontWeight:
                          FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

Widget buildAnalyticsSection() {

  return Padding(

    padding: const EdgeInsets.symmetric(
      horizontal: 14,
    ),

    child: Column(

      children: [

        /// TOP BIG CARD

        buildMainAnalyticsCard(),

        const SizedBox(height: 10), 

        /// GRID SMALL CARDS

        GridView.count(

          shrinkWrap: true,

          physics:
              const NeverScrollableScrollPhysics(),

          crossAxisCount: 2,

          crossAxisSpacing: 10,

          mainAxisSpacing: 10,

          childAspectRatio: 1.65,

          children: [

            buildSmallAnalyticsCard(
              "New",
              analytics['new'].toString(),
              const Color.fromARGB(255, 255, 122, 144),
              Icons.fiber_new_rounded,
            ),

            buildSmallAnalyticsCard(
              "Scheduled",
              analytics['scheduled'].toString(),
              const Color.fromARGB(255, 154, 117, 255),
              Icons.calendar_month_rounded,
            ),

            buildSmallAnalyticsCard(
              "Contacted",
              analytics['contacted'].toString(),
              const Color.fromARGB(255, 255, 186, 82),
              Icons.phone_rounded,
            ),

            buildSmallAnalyticsCard(
              "Admitted",
              analytics['admitted'].toString(),
              const Color(0xFF2DBE60),
              Icons.school_rounded,
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildMainAnalyticsCard() {

  return Container(

    padding: const EdgeInsets.all(15),

    decoration: BoxDecoration(

      color: const Color(0xFFF1EAFF),

      borderRadius:
          BorderRadius.circular(30),
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        /// TOP SECTION

        Row(

          children: [
            const Expanded(

              child: Text(

                "Total Enquiries",

                style: TextStyle(

                  fontSize: 20,

                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            /// FILTER DROPDOWN

            Container(

              padding:
                  const EdgeInsets.symmetric(

                horizontal: 10,
                vertical: 0,
              ),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),

              child: DropdownButtonHideUnderline(

                child: DropdownButton<String>(

                  value: selectedFilter,

                  icon: const Icon(

                    Icons.keyboard_arrow_down_rounded,

                    size: 20,
                  ),

                  style: const TextStyle(

                    color: textPrimary,

                    fontSize: 13,

                    fontWeight: FontWeight.w600,
                  ),

                  items: [

                    "All",

                    "This Week",

                    "This Month",

                    "This Year",

                  ].map((e) {

                    return DropdownMenuItem(

                      value: e,

                      child: Text(e),
                    );
                  }).toList(),

                  onChanged: (value) {

                    setState(() {

                      selectedFilter =
                          value!;
                    });
                  },
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height:5),

        /// NUMBER
        const SizedBox(width: 14),
        Text(

          "${analytics['all']}",

          style: const TextStyle(

            fontSize: 32,

            fontWeight: FontWeight.w600,

            color: Color.fromARGB(255, 117, 67, 255),
          ),
        ),

        const SizedBox(height: 1),

        const Text(

          "↑ 18% this month",

          style: TextStyle(

            color: Color(0xFF2DBE60),

            fontSize: 14,

            fontWeight: FontWeight.w600,
          ),
        ),

        /// MODERN GRAPH

        SizedBox(

          height: 80,

          width: double.infinity,

          child: CustomPaint(

            painter: ModernGraphPainter(),
          ),
        ),
      ],
    ),
  );
}

Widget buildSmallAnalyticsCard(

  String title,

  String value,

  Color color,

  IconData icon,

) {

  return Container(

    height: 92,

    padding: const EdgeInsets.all(16),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(24),

      boxShadow: [

        BoxShadow(

          color:
              Colors.black.withOpacity(0.03),

          blurRadius: 12,

          offset: const Offset(0, 5),
        ),
      ],
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        /// TOP ROW

        Row(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Container(

              width: 42,
              height: 42,

              decoration: BoxDecoration(

                color:
                    color.withOpacity(0.12),

                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),

              child: Icon(

                icon,

                color: color,

                size: 22,
              ),
            ),

            /// THIS SHIFTS NUMBER RIGHT
          
            const SizedBox(width: 14),

            Padding(

              padding:
                  const EdgeInsets.only(
                top: 2,
              ),

              child: Text(

                value,

                style: TextStyle(

                  fontSize: 30,

                  fontWeight:
                      FontWeight.w800,

                  color: color,

                  height: 1,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        /// TITLE SHIFTED RIGHT

        Padding(

          padding:
              const EdgeInsets.only(
            left: 2,
          ),

          child: Text(

            title,

            style: const TextStyle(

              fontSize: 16,

              fontWeight: FontWeight.w500,

              color: textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget buildConversionCard() {

    final total =
        analytics['all'] ?? 0;

    final admitted =
        analytics['admitted'] ?? 0;

    final rejected =
        analytics['rejected'] ?? 0;

    final progress =
        total == 0
            ? 0.0
            : admitted / total;

    return Container(

      margin: const EdgeInsets.symmetric(
        horizontal: 14,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withOpacity(
              0.03,
            ),

            blurRadius: 12,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Row(

        children: [

          SizedBox(

            width: 160,
            height: 160,

            child: Stack(

              alignment: Alignment.center,

              children: [

                SizedBox(

                  width: 150,
                  height: 150,

                  child:
                      CircularProgressIndicator(

                    value: progress,

                    strokeWidth: 14,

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

                      "${(progress * 100).toStringAsFixed(0)}%",

                      style:
                          const TextStyle(

                        fontSize: 40,

                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),

                    const Text(

                      "Converted",

                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 15),

          Expanded(

            child: Column(

              children: [

                buildLegendItem(
                  "Total Enquiries",
                  primaryColor,
                  "$total",
                ),

                const SizedBox(height: 22),

                buildLegendItem(
                  "Admissions",
                  Colors.green,
                  "$admitted",
                ),

                const SizedBox(height: 22),

                buildLegendItem(
                  "Rejected",
                  Colors.red,
                  "$rejected",
                ),
              ],
            ),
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

          width: 14,
          height: 14,

          decoration: BoxDecoration(

            color: color,

            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(

          child: Text(

            title,

            style: const TextStyle(

              fontSize: 14,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),

        Text(

          value,

          style: TextStyle(

            color: color,

            fontSize: 22,

            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget buildRecentEnquiries() {

    return Padding(

      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),

      child: Container(

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(30),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black.withOpacity(
                0.03,
              ),

              blurRadius: 12,

              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(

          children: enquiries.take(3).map(

            (item) {

              return buildEnquiryCard(
                item,
              );
            },
          ).toList(),
        ),
      ),
    );
  }

Widget buildEnquiryCard(
  Map<String, dynamic> item,
) {

  final status =
      item['enquiryStatus'] ?? "New";

  return Container(

    padding: const EdgeInsets.all(15),

    decoration: BoxDecoration(

      border: Border(

        bottom: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
    ),

    child: Row(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        /// AVATAR

        CircleAvatar(

          radius: 30,

          backgroundColor:
              getStatusColor(status)
                  .withOpacity(0.12),

          child: Text(

            (item['studentName'] ?? "U")
                .toString()
                .substring(0, 1),

            style: TextStyle(

              color:
                  getStatusColor(status),

              fontSize: 26,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(width: 14),

        /// DETAILS

        Expanded(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              /// TOP ROW

              Row(

                children: [

                  Expanded(

                    child: Text(

                      item['studentName'] ?? "",

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style: const TextStyle(

                        fontSize: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// STATUS BADGE

                  Container(

                    padding:
                        const EdgeInsets.symmetric(

                      horizontal: 14,
                      vertical: 7,
                    ),

                    decoration: BoxDecoration(

                      color:
                          getStatusColor(status)
                              .withOpacity(0.12),

                      borderRadius:
                          BorderRadius.circular(
                        100,
                      ),
                    ),

                    child: Text(

                      status,

                      style: TextStyle(

                        color:
                            getStatusColor(status),

                        fontWeight:
                            FontWeight.w700,

                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),

              

              Text(

                item['email'] ?? "",

                style: const TextStyle(

                  color: textSecondary,

                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 4),

              Text(

                item['mobile'] ?? "",

                style: const TextStyle(

                  color: textSecondary,

                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
}

class ModernGraphPainter extends CustomPainter {

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {

    final linePaint = Paint()

      ..color = Color.fromARGB(255, 157, 122, 255)

      ..strokeWidth = 4

      ..style = PaintingStyle.stroke

      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()

      ..color =
          primaryColor.withOpacity(0.10)

      ..style = PaintingStyle.fill;

    final linePath = Path();

    linePath.moveTo(0, 60);

    linePath.cubicTo(
      size.width * 0.20,
      25,

      size.width * 0.35,
      85,

      size.width * 0.50,
      50,
    );

    linePath.cubicTo(
      size.width * 0.68,
      10,

      size.width * 0.82,
      75,

      size.width,
      20,
    );

    /// FILL PATH

    final fillPath = Path.from(linePath);

    fillPath.lineTo(
      size.width,
      size.height,
    );

    fillPath.lineTo(
      0,
      size.height,
    );

    fillPath.close();

    canvas.drawPath(
      fillPath,
      fillPaint,
    );

    canvas.drawPath(
      linePath,
      linePaint,
    );

    canvas.drawCircle(

      Offset(size.width, 20),

      6,

      Paint()
        ..color = const Color.fromARGB(255, 157, 122, 255),
    );
  }

  @override
  bool shouldRepaint(
    CustomPainter oldDelegate,
  ) {

    return false;
  }
}
