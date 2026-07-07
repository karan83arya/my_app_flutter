import 'package:flutter/material.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ConversionReportPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;
  final int? schoolId;

  const ConversionReportPage({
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
  State<ConversionReportPage> createState() =>
      _ConversionReportPageState();
}

class _ConversionReportPageState
    extends State<ConversionReportPage> {

  List<dynamic> enquiries = [];

List<FlSpot> enquirySpots = [];
List<FlSpot> admissionSpots = [];

List<String> chartLabels = [];

double maxYValue = 5;

  bool isLoading = true;

  int totalEnquiries = 0;
  int admittedCount = 0;
  int contactedCount = 0;
  int scheduledCount = 0;
  int rejectedCount = 0;
  int newCount = 0;

  double conversionRate = 0;

  int selectedMonth = 1;

  final Color primary =
      const Color(0xFF6C4DFF);


@override
void initState() {
  super.initState();

  loadAdmissionReport();
}

Future<void> loadAdmissionReport() async {

  try {

    setState(() {
      isLoading = true;
    });


final data =
    await ApiService.getAdmissionEnquiries(
  widget.schoolId!,
);

    enquiries = data;
    print(enquiries);

    calculateAnalytics();
    generateChartData();

  } catch (e) {

    print("ERROR REPORT: $e");

  } finally {

    setState(() {
      isLoading = false;
    });
  }
}

void calculateAnalytics() {

  totalEnquiries = enquiries.length;

  admittedCount = 0;
  contactedCount = 0;
  scheduledCount = 0;
  rejectedCount = 0;
  newCount = 0;

  for (var enquiry in enquiries) {

    final status =
        (enquiry['enquiryStatus'] ?? '')
            .toString()
            .toLowerCase();

    if (status == 'admitted') {
      admittedCount++;
    }

    else if (status == 'contacted') {
      contactedCount++;
    }

    else if (status == 'scheduled') {
      scheduledCount++;
    }

    else if (status == 'rejected') {
      rejectedCount++;
    }

    else if (status == 'new') {
      newCount++;
    }
  }

  conversionRate =
      totalEnquiries == 0
          ? 0
          : (admittedCount /
                  totalEnquiries) *
              100;

  setState(() {});
}

void generateChartData() {

  Map<String, int> enquiryMap = {};
  Map<String, int> admissionMap = {};

  int monthsToShow = 3;

  if (selectedMonth == 1) {
    monthsToShow = 6;
  }

  else if (selectedMonth == 2) {
    monthsToShow = 12;
  }

  DateTime now = DateTime.now();

  /// CREATE LAST MONTHS
  for (int i = monthsToShow - 1; i >= 0; i--) {

    DateTime monthDate = DateTime(
      now.year,
      now.month - i,
    );

    String key = DateFormat('MMM').format(monthDate);

    enquiryMap[key] = 0;
    admissionMap[key] = 0;
  }

  /// LOOP DATABASE DATA
  for (var enquiry in enquiries) {

    print(enquiry);

    String? createdDate =
        enquiry['createdAt'];

    if (createdDate == null) continue;

    DateTime date =
        DateTime.parse(createdDate);

    String monthKey =
        DateFormat('MMM').format(date);

    /// ONLY COUNT IF MONTH EXISTS
    if (enquiryMap.containsKey(monthKey)) {

      enquiryMap[monthKey] =
          enquiryMap[monthKey]! + 1;

      String status =
          (enquiry['enquiryStatus'] ?? '')
              .toString()
              .toLowerCase();

      if (status == 'admitted') {

        admissionMap[monthKey] =
            admissionMap[monthKey]! + 1;
      }
    }
  }

  chartLabels = enquiryMap.keys.toList();

  enquirySpots = [];
  admissionSpots = [];

  int index = 0;

  int maxValue = 0;

  for (String key in chartLabels) {

    int enquiryCount =
        enquiryMap[key] ?? 0;

    int admissionCount =
        admissionMap[key] ?? 0;

    enquirySpots.add(
      FlSpot(
        index.toDouble(),
        enquiryCount.toDouble(),
      ),
    );

    admissionSpots.add(
      FlSpot(
        index.toDouble(),
        admissionCount.toDouble(),
      ),
    );

    if (enquiryCount > maxValue) {
      maxValue = enquiryCount;
    }

    if (admissionCount > maxValue) {
      maxValue = admissionCount;
    }

    index++;
  }

  /// AUTO Y AXIS
  maxYValue = (maxValue + 2).toDouble();

  setState(() {});
}

String getPercent(int value) {

  if (totalEnquiries == 0) {
    return "0";
  }

  return (
    (value / totalEnquiries) * 100
  ).toStringAsFixed(0);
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
          const Color(0xFFF6F7FB),

      body: SafeArea(

child: isLoading
    ? const Center(
        child:
            CircularProgressIndicator(),
      )
    : SingleChildScrollView(

          padding:
              const EdgeInsets.only(
            bottom: 110,
          ),

          child: Column(

            children: [

              /// ===================================================
              /// FULL WIDTH HEADER
              /// ===================================================

              buildHeader(),

              /// ===================================================
              /// BODY CONTENT
              /// ===================================================

              Padding(

    padding: const EdgeInsets.fromLTRB(
      12,
      0,
      12,
      12,
    ),

                child: Column(

                  children: [

                    buildFilterBar(),

                    const SizedBox(height: 14),

                    /// STATS GRID
GridView.count(

  shrinkWrap: true,

  physics:
      const NeverScrollableScrollPhysics(),

  crossAxisCount: 3,

  childAspectRatio: 1.48,

  crossAxisSpacing: 10,

  mainAxisSpacing: 10,

  children: [

    buildStatCard(

      icon:
          Icons.mail_outline_rounded,

      title:
          "Total Enquiries",

      value: "$totalEnquiries",

      color:
          const Color(0xFF6C4DFF),
    ),

    buildStatCard(

      icon:
          Icons.school_outlined,

      title: "Admissions",

      value: "$admittedCount",

      color:
          const Color(0xFF22C55E),
    ),

    buildStatCard(

      icon:
          Icons.percent_rounded,

      title:
          "Conversion Rate",

      value:
        "${conversionRate.toStringAsFixed(1)}%",

      color:
          const Color(0xFF06B6D4),
    ),

    buildStatCard(

      icon:
          Icons.mark_email_unread_outlined,

      title:
          "New Enquiries",

      value: "$newCount",

      color:
          const Color(0xFF3B82F6),
    ),

    buildStatCard(

      icon:
          Icons.blur_circular_rounded,

      title:
          "In Progress",

      value:
            "${contactedCount + scheduledCount}",

      color:
          const Color(0xFFF59E0B),
    ),

    buildStatCard(

      icon:
          Icons.cancel_outlined,

      title:
          "Rejected",

      value: "$rejectedCount",

      color:
          const Color(0xFFFF4D6D),
    ),
  ],
),

                    const SizedBox(height: 14),

                    /// TREND
                    buildTrendCard(),

                    const SizedBox(height: 14),

                    /// STATUS
                    buildStatusCard(),

                    const SizedBox(height: 14),

                    Row(

                      children: [

                        Expanded(

                          child: buildMiniCard(

                            title:
                                "Enquiries vs Admissions",

                            icon:
                                Icons.bar_chart_rounded,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(

                          child: buildMiniCard(

                            title:
                                "Enquiry Summary",

                            icon:
                                Icons.edit_rounded,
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
      ),
    ),
  );
}

  /// =======================================================
  /// TOP CARD
  /// =======================================================

Widget buildHeader() {

  return Container(

    width: double.infinity,

    padding: const EdgeInsets.fromLTRB(
      18,
      5,
      18,
      10,
    ),

    decoration: const BoxDecoration(

      gradient: LinearGradient(

        begin: Alignment.topLeft,

        end: Alignment.bottomRight,

        colors: [

          Color(0xFF5B3FFF),

          Color(0xFF8B72FF),
        ],
      ),

      borderRadius: BorderRadius.only(

        bottomLeft: Radius.circular(40),

        bottomRight: Radius.circular(40),
      ),
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        const Text(

          "Conversion Report",

          style: TextStyle(

            color: Colors.white,

            fontSize: 28,

            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 4),

        Text(

          "  Track enquiry conversions",

          style: TextStyle(

            color: Colors.white
                .withOpacity(0.85),

            fontSize: 14,
          ),
        ),
      ],
    ),
  );
}


Widget buildFilterBar() {

  return Container(

    padding: const EdgeInsets.symmetric(
      horizontal: 8,
      vertical: 6,
    ),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(24),

      boxShadow: [

        BoxShadow(

          color:
              Colors.black.withOpacity(0.04),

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
                const Color(0xFFF3F1FF),

            borderRadius:
                BorderRadius.circular(14),
          ),

          child: Icon(

            Icons.calendar_month_rounded,

            color: primary,
          ),
        ),

        const SizedBox(width: 5),

        const Expanded(

          child: Text(

            "Select Duration",

            style: TextStyle(

              fontSize: 14,

              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        buildSmallMonthButton("3M", 0),

        const SizedBox(width: 8),

        buildSmallMonthButton("6M", 1),

        const SizedBox(width: 8),

        buildSmallMonthButton("12M", 2),
      ],
    ),
  );
}

Widget buildSmallMonthButton(
  String title,
  int index,
) {

  final bool selected =
      selectedMonth == index;

  return GestureDetector(

    onTap: () {

      setState(() {

        selectedMonth = index;
      });
      generateChartData();
    },

    child: AnimatedContainer(

      duration:
          const Duration(milliseconds: 250),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),

      decoration: BoxDecoration(

        color: selected
            ? primary
            : Colors.white,

        borderRadius:
            BorderRadius.circular(10),

        border: Border.all(

          color: selected
              ? primary
              : Colors.grey.shade300,
        ),
      ),

      child: Text(

        title,

        style: TextStyle(

          color: selected
              ? Colors.white
              : primary,

          fontWeight:
              FontWeight.w700,
        ),
      ),
    ),
  );
}
  /// =======================================================
  /// MONTH BUTTON
  /// =======================================================

  Widget buildMonthButton(
    String title,
    int index,
  ) {

    final bool selected =
        selectedMonth == index;

    return GestureDetector(

      onTap: () {

        setState(() {

          selectedMonth = index;
        });
      },

      child: AnimatedContainer(

        duration:
            const Duration(milliseconds: 250),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),

        decoration: BoxDecoration(

          color: selected
              ? Colors.white
              : Colors.white
                  .withOpacity(0.12),

          borderRadius:
              BorderRadius.circular(18),

          border: Border.all(

            color: Colors.white
                .withOpacity(0.18),
          ),
        ),

        child: Text(

          title,

          style: TextStyle(

            color: selected
                ? primary
                : Colors.white,

            fontWeight:
                FontWeight.w700,
          ),
        ),
      ),
    );
  }

  /// =======================================================
  /// STATS CARD
  /// =======================================================
Widget buildStatCard({

  required IconData icon,

  required String title,

  required String value,

  required Color color,
}) {

  return Container(

    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 12,
    ),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(22),

      border: Border.all(
        color: color.withOpacity(0.35),
      ),

      boxShadow: [

        BoxShadow(

          color:
              Colors.black.withOpacity(0.025),

          blurRadius: 8,

          offset: const Offset(0, 3),
        ),
      ],
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      mainAxisAlignment:
          MainAxisAlignment.center,

      children: [

        /// ICON + NUMBER
        Row(

          crossAxisAlignment:
              CrossAxisAlignment.center,

          children: [

            Container(

              width: 35,

              height: 35,

              decoration: BoxDecoration(

                color:
                    color.withOpacity(0.08),

                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Icon(

                icon,

                color: color,

                size: 18,
              ),
            ),

            const SizedBox(width: 4),

            Expanded(

              child: Text(

                value,

                overflow:
                    TextOverflow.ellipsis,

                style: TextStyle(

                  fontSize: 20,

                  height: 1,

                  color: color,

                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ),
          ],
        ),

        const Spacer(),

        /// TITLE
        Text(

          title,

          maxLines: 2,

          overflow:
              TextOverflow.ellipsis,

          style: TextStyle(

            fontSize: 12,

            height: 1.2,

            color:
                Colors.grey.shade700,

            fontWeight:
                FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

  /// =======================================================
  /// TREND CARD
  /// =======================================================

Widget buildTrendCard() {

  return Container(

    width: double.infinity,

    padding: const EdgeInsets.all(18),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(30),

      boxShadow: [

        BoxShadow(

          color: Colors.black
              .withOpacity(0.03),

          blurRadius: 12,

          offset: const Offset(0, 4),
        ),
      ],
    ),

    child: Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Row(

          children: [

            Icon(
              Icons.show_chart_rounded,
              color: primary,
            ),

            const SizedBox(width: 10),

            const Expanded(

              child: Text(

                "Enquiries vs Admissions Trend",

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Container(

          height: 280,

          decoration: BoxDecoration(

            color:
                const Color(0xFFF8FAFF),

            borderRadius:
                BorderRadius.circular(24),
          ),

          child: Padding(

            padding:
                const EdgeInsets.only(

              top: 20,
              right: 20,
              left: 10,
              bottom: 10,
            ),

            child: LineChart(

              LineChartData(

                minX: 0,

                maxX:
                    (chartLabels.length - 1)
                        .toDouble(),

                minY: 0,

                maxY: maxYValue <= 5
                    ? 5
                    : maxYValue,

                clipData:
                    FlClipData.all(),

                lineTouchData:
                    LineTouchData(

                  handleBuiltInTouches:
                      true,

                  touchTooltipData:
                      LineTouchTooltipData(

                    tooltipPadding:
                        const EdgeInsets.all(
                      10,
                    ),

                    getTooltipItems:
                        (spots) {

                      return spots.map(
                        (spot) {

                          return LineTooltipItem(

                            '${spot.y.toInt()}',

                            TextStyle(

                              color:
                                  spot.bar.color,

                              fontWeight:
                                  FontWeight.bold,

                              fontSize: 15,
                            ),
                          );
                        },
                      ).toList();
                    },
                  ),
                ),

                gridData: FlGridData(

                  show: true,

                  drawVerticalLine: true,

                  horizontalInterval:
                      maxYValue > 10
                          ? 2
                          : 1,

                  getDrawingHorizontalLine:
                      (value) {

                    return FlLine(

                      color: Colors.grey
                          .withOpacity(0.12),

                      strokeWidth: 1,
                    );
                  },

                  getDrawingVerticalLine:
                      (value) {

                    return FlLine(

                      color: Colors.grey
                          .withOpacity(0.08),

                      strokeWidth: 1,
                    );
                  },
                ),

                titlesData: FlTitlesData(

                  topTitles:
                      const AxisTitles(

                    sideTitles:
                        SideTitles(
                      showTitles: false,
                    ),
                  ),

                  rightTitles:
                      const AxisTitles(

                    sideTitles:
                        SideTitles(
                      showTitles: false,
                    ),
                  ),

                  leftTitles: AxisTitles(

                    sideTitles:
                        SideTitles(

                      showTitles: true,

                      reservedSize: 34,

                      interval: 1,

                      getTitlesWidget:
                          (value, meta) {

                        return Text(

                          value
                              .toInt()
                              .toString(),

                          style: TextStyle(

                            color: Colors
                                .grey.shade500,

                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),

                  bottomTitles:
                      AxisTitles(

                    sideTitles:
                        SideTitles(

                      showTitles: true,

                      reservedSize: 30,

                      getTitlesWidget:
                          (value, meta) {

                        final months =
                            chartLabels;

                        if (value.toInt() >=
                                0 &&
                            value.toInt() <
                                months.length) {

                          return Padding(

                            padding:
                                const EdgeInsets
                                    .only(
                              top: 8,
                            ),

                            child: Text(

                              months[
                                  value.toInt()],

                              style:
                                  TextStyle(

                                color: Colors
                                    .grey.shade600,

                                fontSize: 11,

                                fontWeight:
                                    FontWeight
                                        .w500,
                              ),
                            ),
                          );
                        }

                        return const SizedBox();
                      },
                    ),
                  ),
                ),

                borderData:
                    FlBorderData(
                  show: false,
                ),

                lineBarsData: [

                  /// BLUE LINE
                  LineChartBarData(

                    spots: enquirySpots,

                    isCurved: true,

                    curveSmoothness:
                        0.35,

                    color:
                        const Color(
                      0xFF2563EB,
                    ),

                    barWidth: 4.5,

                    isStrokeCapRound:
                        true,

                    dotData: FlDotData(

                      show: true,

                      getDotPainter:
                          (
                        spot,
                        percent,
                        bar,
                        index,
                      ) {

                        return FlDotCirclePainter(

                          radius: 4.8,

                          color:
                              const Color(
                            0xFF2563EB,
                          ),

                          strokeWidth: 2,

                          strokeColor:
                              Colors.white,
                        );
                      },
                    ),

                    belowBarData:
                        BarAreaData(

                      show: true,

                      gradient:
                          LinearGradient(

                        begin: Alignment
                            .topCenter,

                        end: Alignment
                            .bottomCenter,

                        colors: [

                          const Color(
                            0xFF2563EB,
                          ).withOpacity(
                              0.28),

                          const Color(
                            0xFF2563EB,
                          ).withOpacity(
                              0.02),
                        ],
                      ),
                    ),
                  ),

                  /// GREEN LINE
                  LineChartBarData(

                    spots:
                        admissionSpots,

                    isCurved: true,

                    curveSmoothness:
                        0.35,

                    color:
                        const Color(
                      0xFF22C55E,
                    ),

                    barWidth: 4.5,

                    isStrokeCapRound:
                        true,

                    dotData: FlDotData(

                      show: true,

                      getDotPainter:
                          (
                        spot,
                        percent,
                        bar,
                        index,
                      ) {

                        return FlDotCirclePainter(

                          radius: 4.8,

                          color:
                              const Color(
                            0xFF22C55E,
                          ),

                          strokeWidth: 2,

                          strokeColor:
                              Colors.white,
                        );
                      },
                    ),

                    belowBarData:
                        BarAreaData(

                      show: true,

                      gradient:
                          LinearGradient(

                        begin: Alignment
                            .topCenter,

                        end: Alignment
                            .bottomCenter,

                        colors: [

                          const Color(
                            0xFF22C55E,
                          ).withOpacity(
                              0.22),

                          const Color(
                            0xFF22C55E,
                          ).withOpacity(
                              0.02),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  /// =======================================================
  /// STATUS CARD
  /// =======================================================

  Widget buildStatusCard() {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [

          BoxShadow(

            color: Colors.black
                .withOpacity(0.03),

            blurRadius: 12,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              const Icon(

                Icons.pie_chart_rounded,

                color: Color(0xFF16A34A),
              ),

              const SizedBox(width: 10),

              const Text(

                "Status Breakdown",

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(

            children: [

              /// PIE
/// PIE
Expanded(

  child: SizedBox(

    height: 180,

    child: PieChart(

      PieChartData(

        sectionsSpace: 4,

        centerSpaceRadius: 42,

        sections: [

          PieChartSectionData(

            value: newCount.toDouble(),

            color:
                const Color(0xFF06B6D4),

            radius: 38,

            showTitle: false,
          ),

          PieChartSectionData(

            value:
                contactedCount.toDouble(),

            color:
                const Color(0xFFF59E0B),

            radius: 38,

            showTitle: false,
          ),

          PieChartSectionData(

            value:
                scheduledCount.toDouble(),

            color:
                const Color(0xFF7C3AED),

            radius: 38,

            showTitle: false,
          ),

          PieChartSectionData(

            value:
                admittedCount.toDouble(),

            color:
                const Color(0xFF22C55E),

            radius: 38,

            showTitle: false,
          ),

          PieChartSectionData(

            value:
                rejectedCount.toDouble(),

            color:
                const Color(0xFFEF4444),

            radius: 38,

            showTitle: false,
          ),
        ],
      ),
    ),
  ),
),

              const SizedBox(width: 16),

              /// LEGEND
              Expanded(

                child: Column(

                  children: [

                    buildLegend(
                      "New",
                      "$newCount (${getPercent(newCount)}%)",
                      const Color(0xFF06B6D4),
                    ),

                    buildLegend(
                      "Contacted",
                      "$contactedCount (${getPercent(contactedCount)}%)",
                      const Color(0xFFF59E0B),
                    ),

buildLegend(
  "Scheduled",
  "$scheduledCount (${getPercent(scheduledCount)}%)",
  const Color(0xFF7C3AED),
),

buildLegend(
  "Admitted",
  "$admittedCount (${getPercent(admittedCount)}%)",
  const Color(0xFF22C55E),
),

buildLegend(
  "Rejected",
  "$rejectedCount (${getPercent(rejectedCount)}%)",
  const Color(0xFFEF4444),
),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// =======================================================
  /// LEGEND
  /// =======================================================

  Widget buildLegend(
    String title,
    String value,
    Color color,
  ) {

    return Padding(

      padding:
          const EdgeInsets.only(bottom: 14),

      child: Row(

        children: [

          Container(

            width: 14,

            height: 14,

            decoration: BoxDecoration(

              color: color,

              borderRadius:
                  BorderRadius.circular(4),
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

            value,

            style: TextStyle(

              color: color,

              fontWeight:
                  FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// =======================================================
  /// MINI CARD
  /// =======================================================

  Widget buildMiniCard({

    required String title,

    required IconData icon,
  }) {

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(28),

        boxShadow: [

          BoxShadow(

            color: Colors.black
                .withOpacity(0.03),

            blurRadius: 12,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              Icon(
                icon,
                color: primary,
              ),

              const SizedBox(width: 8),

              Expanded(

                child: Text(

                  title,

                  style: const TextStyle(

                    fontSize: 16,

                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(

            height: 150,

            decoration: BoxDecoration(

              color:
                  const Color(0xFFF8FAFF),

              borderRadius:
                  BorderRadius.circular(20),
            ),

            child: Center(

              child: Text(

                "Analytics",

                style: TextStyle(

                  color:
                      Colors.grey.shade500,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// =======================================================
  /// BOTTOM BAR
  /// =======================================================

  Widget buildBottomBar() {

    return BottomAppBar(

      height: 80,

      color: Colors.white,

      elevation: 8,

      shape:
          const CircularNotchedRectangle(),

      notchMargin: 10,

      child: Row(

        mainAxisAlignment:
            MainAxisAlignment.spaceAround,

        children: [

          buildBottomItem(
            Icons.dashboard_rounded,
            "Dashboard",
            true,
          ),

          buildBottomItem(
            Icons.groups_rounded,
            "Enquiries",
            false,
          ),

          const SizedBox(width: 20),

          buildBottomItem(
            Icons.school_outlined,
            "Admissions",
            false,
          ),

          buildBottomItem(
            Icons.more_horiz_rounded,
            "More",
            false,
          ),
        ],
      ),
    );
  }

  Widget buildBottomItem(
    IconData icon,
    String label,
    bool active,
  ) {

    return Column(

      mainAxisAlignment:
          MainAxisAlignment.center,

      children: [

        Icon(

          icon,

          size: 28,

          color: active
              ? primary
              : Colors.grey.shade500,
        ),

        const SizedBox(height: 4),

        Text(

          label,

          style: TextStyle(

            fontSize: 13,

            fontWeight:
                FontWeight.w600,

            color: active
                ? primary
                : Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
