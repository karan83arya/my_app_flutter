import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'dart:async';
import 'package:my_app/src/core/api/api_service.dart';

class ClassSchedulesPage extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;

  final Function(String?) navigateToPage;

  final VoidCallback refreshPhoto;

  const ClassSchedulesPage({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<ClassSchedulesPage> createState() =>
      _ClassSchedulesPageState();
}

class _ClassSchedulesPageState
    extends State<ClassSchedulesPage> {
  int selectedDay = 0;
  Timer? _timer;
  List<Map<String, dynamic>> schedules = [];

  bool isLoadingSchedules = true;

@override
void initState() {

  super.initState();

  final now = DateTime.now();

  if (now.weekday <= 6) {

    selectedDay =
        now.weekday - 1;

  } else {

    selectedDay = 0;
  }

  loadSchedules();

  _timer = Timer.periodic(

    const Duration(minutes: 1),

    (timer) {

      if (mounted) {

        setState(() {});
      }
    },
  );
}

@override
void dispose() {

  _timer?.cancel();

  super.dispose();
}

Future<void> loadSchedules() async {

  try {

    setState(() {
      isLoadingSchedules = true;
    });

    final user =
        await ApiService.getUserById(
      widget.userId!,
    );

    final schoolId =
        user['schoolId'];

    final response =
        await ApiService.getClassSchedules(

      schoolId: schoolId,

      dayOfWeek:
          selectedDay + 1,
    );

    final mappedSchedules =
        response.map<Map<String, dynamic>>(
      (item) {

        return {

          "time": _formatTime(
            item['startTime'],
          ),

          "end": _formatTime(
            item['endTime'],
          ),

          "subject":
              item['subjectName'] ?? "",

          "teacher":
              item['teacherName'] ?? "",

          "room":
              item['roomNumber'] ?? "",

          "icon":
              _getSubjectIcon(
            item['subjectName'],
          ),

          "color":
              _getSubjectColor(
            item['subjectName'],
          ),

          "period":
              "Period ${response.indexOf(item) + 1}",
        };
      },
    ).toList();

    setState(() {

      schedules = mappedSchedules;

      isLoadingSchedules = false;
    });

  } catch (e) {

    print(e);

    setState(() {
      isLoadingSchedules = false;
    });
  }
}

String _formatTime(
  String time,
) {

  final parsed =
      DateFormat("HH:mm:ss")
          .parse(time);

  return DateFormat(
    "hh:mm a",
  ).format(parsed);
}

IconData _getSubjectIcon(
  String? subject,
) {

  switch (
      subject?.toLowerCase()) {

    case "mathematics":
      return Icons.calculate_rounded;

    case "science":
      return Icons.science_outlined;

    case "english":
      return Icons.menu_book_rounded;

    case "computer":
      return Icons.computer_rounded;

    case "computer science":
      return Icons.computer_rounded;

    case "hindi":
      return Icons.translate_rounded;

    case "sanskrit":
      return Icons.language_rounded;

    case "french":
      return Icons.public_rounded;

    default:
      return Icons.book_rounded;
  }
}

Color _getSubjectColor(
  String? subject,
) {

  switch (
      subject?.toLowerCase()) {

    case "mathematics":
      return const Color(0xFF2563EB);

    case "science":
      return const Color(0xFF22C55E);

    case "english":
      return const Color(0xFFF97316);

    case "computer":
      return const Color(0xFFEC4899);

    case "computer science":
      return const Color(0xFFEC4899);

    case "hindi":
      return const Color(0xFF7C3AED);

    case "sanskrit":
      return const Color(0xFF14B8A6);

    case "french":
      return const Color(0xFF06B6D4);

    default:
      return const Color(0xFF6366F1);
  }
}

Map<String, dynamic>? getCurrentPeriod() {

  final now = TimeOfDay.now();

  for (final period in schedules) {

    final start =
        _convertToTimeOfDay(
      period['time'],
    );

    final end =
        _convertToTimeOfDay(
      period['end'],
    );

    final nowMinutes =
        now.hour * 60 + now.minute;

    final startMinutes =
        start.hour * 60 +
            start.minute;

    final endMinutes =
        end.hour * 60 +
            end.minute;

    if (nowMinutes >= startMinutes &&
        nowMinutes < endMinutes) {

      return period;
    }
  }

  return null;
}

Map<String, dynamic>? getNextPeriod() {

  final now = TimeOfDay.now();

  for (final period in schedules) {

    final start =
        _convertToTimeOfDay(
      period['time'],
    );

    final nowMinutes =
        now.hour * 60 + now.minute;

    final startMinutes =
        start.hour * 60 +
            start.minute;

    if (startMinutes > nowMinutes) {

      return period;
    }
  }

  return null;
}

TimeOfDay _convertToTimeOfDay(
  String time,
) {

  final format =
      DateFormat("hh:mm a");

  final dateTime =
      format.parse(time);

  return TimeOfDay(
    hour: dateTime.hour,
    minute: dateTime.minute,
  );
}

  final List<String> days = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
  ];

  // final List<Map<String, dynamic>> schedules = [
  //   {
  //     "time": "08:00 AM",
  //     "end": "08:45 AM",
  //     "subject": "Mathematics",
  //     "teacher": "Mr. Sharma",
  //     "room": "Room 204",
  //     "icon": Icons.calculate_rounded,
  //     "color": Color(0xFF2563EB),
  //     "period": "Period 1",
  //   },
  //   {
  //     "time": "08:45 AM",
  //     "end": "09:30 AM",
  //     "subject": "Science",
  //     "teacher": "Mrs. Gupta",
  //     "room": "Lab 2",
  //     "icon": Icons.science_outlined,
  //     "color": Color(0xFF22C55E),
  //     "period": "Period 2",
  //   },
  //   {
  //     "time": "09:30 AM",
  //     "end": "10:00 AM",
  //     "subject": "Break Time",
  //     "teacher": "Enjoy your break!",
  //     "room": "",
  //     "icon": Icons.coffee_rounded,
  //     "color": Color(0xFF8B5CF6),
  //     "period": "Break",
  //   },
  //   {
  //     "time": "10:00 AM",
  //     "end": "10:45 AM",
  //     "subject": "English",
  //     "teacher": "Ms. Priya",
  //     "room": "Room 105",
  //     "icon": Icons.menu_book_rounded,
  //     "color": Color(0xFFF97316),
  //     "period": "Period 3",
  //   },
  //   {
  //     "time": "10:45 AM",
  //     "end": "11:30 AM",
  //     "subject": "Computer Science",
  //     "teacher": "Mr. Verma",
  //     "room": "Lab 3",
  //     "icon": Icons.computer_rounded,
  //     "color": Color(0xFFEC4899),
  //     "period": "Period 4",
  //   },
  //   {
  //     "time": "11:30 AM",
  //     "end": "12:15 PM",
  //     "subject": "Social Studies",
  //     "teacher": "Mr. Khan",
  //     "room": "Room 201",
  //     "icon": Icons.public_rounded,
  //     "color": Color(0xFF06B6D4),
  //     "period": "Period 5",
  //   },
  //   {
  //     "time": "12:15 PM",
  //     "end": "01:00 PM",
  //     "subject": "Physical Education",
  //     "teacher": "Coach Rahul",
  //     "room": "Ground",
  //     "icon": Icons.sports_basketball_rounded,
  //     "color": Color(0xFF6366F1),
  //     "period": "Period 6",
  //   },
  // ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final scale = MediaQuery.textScalerOf(
      context,
    ).scale(1);

    final textScale = scale.clamp(1.0, 1.15);

    final bool isTablet = width > 700;

    final currentPeriod = getCurrentPeriod();

    final nextPeriod = getNextPeriod();

    return AppLayout(
      menus: widget.menus,
      isLoadingMenus: widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage: widget.navigateToPage,
      refreshPhoto: widget.refreshPhoto,

      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),

        slivers: [
          /// HEADER
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: 8,
              ),
              child: SupportHeader(
                topLabel: "Academics",
                title: "My Timetable",
                subtitle:
                    "View your class schedule \nand stay organized.",
                imagePath:
                    "assets/images/class.png",
                gradientColors: const [
                  Color(0xFF7F5CFF),
                  Color(0xFFB084FF),
                ],
              ),
            ),
          ),

          /// STICKY DAY BAR
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyDayHeader(
              minHeight: 110,
              maxHeight: 110,
              child: Container(
                color: const Color(0xFFF7F7FB),

                padding:
                    const EdgeInsets.only(
                  top: 8,
                  bottom: 12,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),

                      child: Text(
                        "Select Day",

                        style: TextStyle(
                          fontSize:
                              18 * textScale,

                          fontWeight:
                              FontWeight.w700,

                          color:
                              Colors.grey.shade900,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 42,

                      child: ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),

                        scrollDirection:
                            Axis.horizontal,

                        itemCount: days.length,

                        itemBuilder:
                            (context, index) {
                          final isSelected =
                              selectedDay ==
                                  index;

                          return GestureDetector(
                            onTap: () async {

  setState(() {
    selectedDay = index;
  });

  await loadSchedules();
},

                            child: AnimatedContainer(
                              duration:
                                  const Duration(
                                milliseconds:
                                    200,
                              ),

                              margin:
                                  const EdgeInsets.only(
                                right: 10,
                              ),

                              padding:
                                  EdgeInsets.symmetric(
                                horizontal:
                                    isTablet
                                        ? 24
                                        : 18,

                                vertical: 10,
                              ),

                              decoration:
                                  BoxDecoration(
                                color: isSelected
                                    ? const Color(
                                        0xFF7F5CFF,
                                      )
                                    : Colors.white,

                                borderRadius:
                                    BorderRadius.circular(
                                  22,
                                ),

                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withOpacity(
                                      0.03,
                                    ),

                                    blurRadius:
                                        8,

                                    offset:
                                        const Offset(
                                      0,
                                      3,
                                    ),
                                  ),
                                ],
                              ),

                              child: Center(
                                child: Text(
                                  days[index],

                                  style: TextStyle(
                                    fontSize:
                                        13 *
                                            textScale,

                                    fontWeight:
                                        FontWeight
                                            .w600,

                                    color:
                                        isSelected
                                            ? Colors
                                                .white
                                            : Colors
                                                .black87,
                                  ),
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
            ),
          ),

          /// DATE
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
              ),

              child: Text(
                DateFormat(
                  'EEEE, d MMMM yyyy',
                ).format(DateTime.now()),

                style: TextStyle(
                  fontSize: 14 * textScale,

                  fontWeight:
                      FontWeight.w700,

                  color:
                      const Color(0xFF6D5DF6),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 10),
          ),
          
          /// NOW / NEXT
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
              ),

              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    22,
                  ),

                  border: Border.all(
                    color:
                        Colors.grey.shade200,
                  ),
                ),

                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildCompactCard(
  title: "NOW",

  time:
      currentPeriod != null
          ? "${currentPeriod['time']} - ${currentPeriod['end']}"
          : "No Active Period",

  subject:
      currentPeriod?['subject'] ??
          "Free Time",

  teacher:
      currentPeriod?['teacher'] ??
          "",

  room:
      currentPeriod?['room'] ??
          "",

  color:
      currentPeriod?['color'] ??
          Colors.grey,

  icon:
      currentPeriod?['icon'] ??
          Icons.access_time,

  textScale:
      textScale,
),
                      ),

                      Container(
                        width: 1,
                        color:
                            Colors.grey.shade200,
                      ),

                      Expanded(
                        child: _buildCompactCard(
  title: "NEXT",

  time:
      nextPeriod != null
          ? "${nextPeriod['time']} - ${nextPeriod['end']}"
          : "No Upcoming Period",

  subject:
      nextPeriod?['subject'] ??
          "Completed",

  teacher:
      nextPeriod?['teacher'] ??
          "",

  room:
      nextPeriod?['room'] ??
          "",

  color:
      nextPeriod?['color'] ??
          Colors.grey,

  icon:
      nextPeriod?['icon'] ??
          Icons.check_circle,

  textScale:
      textScale,
),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 14),
          ),


if (isLoadingSchedules)

  const SliverFillRemaining(
    child: Center(
      child:
          CircularProgressIndicator(),
    ),
  )

else if (schedules.isEmpty)

  const SliverFillRemaining(
    child: Center(
      child: Text(
        "No timetable found",
      ),
    ),
  )

else

/// TIMELINE LIST
SliverPadding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
            ),

            sliver: SliverList(
              delegate:
                  SliverChildBuilderDelegate(
                (context, index) {
                  final item =
                      schedules[index];

return Padding(
  padding: const EdgeInsets.only(
    bottom: 6,
  ),

  child: Row(
    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      /// OUTSIDE TIMELINE
      SizedBox(
        width: 20,

        child: Column(
          children: [

            Container(
              width: 10,
              height: 10,

              decoration:
                  BoxDecoration(
                color:
                    item['color'],
                shape:
                    BoxShape.circle,
              ),
            ),

            if (index !=
                schedules.length - 1)

              Column(
                children: [

                  Container(
                    width: 2,
                    height: 34,

                    color:
                        item['color']
                            .withOpacity(
                      0.18,
                    ),
                  ),

                  Icon(
                    Icons
                        .keyboard_arrow_down_rounded,

                    size: 18,

                    color:
                        item['color']
                            .withOpacity(
                      0.55,
                    ),
                  ),

                  Container(
                    width: 2,
                    height: 18,

                    color:
                        item['color']
                            .withOpacity(
                      0.18,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),

      const SizedBox(width: 10),

      Expanded(
        child: Container(

          height: 94,

          padding:
              const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),

          decoration:
              BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        22,
                      ),

                      border: Border.all(
                        color: Colors
                            .grey.shade200,
                      ),
                    ),

                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        /// TIMELINE

                        const SizedBox(width: 6),

                        /// TIME
                        SizedBox(
                          width:
                              isTablet
                                  ? 92
                                  : 72,

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Text(
                                item['time'],

                                maxLines: 1,

                                overflow:
                                    TextOverflow
                                        .ellipsis,

                                style:
                                    TextStyle(
                                  fontSize:
                                      12 *
                                          textScale,

                                  fontWeight:
                                      FontWeight
                                          .w700,
                                ),
                              ),

                              const SizedBox(
                                height: 3,
                              ),

                              Text(
                                item['end'],

                                maxLines: 1,

                                overflow:
                                    TextOverflow
                                        .ellipsis,

                                style:
                                    TextStyle(
                                  fontSize:
                                      11 *
                                          textScale,

                                  color: Colors
                                      .grey
                                      .shade600,
                                ),
                              ),

const SizedBox(height: 8),

Container(
  padding:
      const EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 4,
  ),

  decoration: BoxDecoration(
    color:
        item['color']
            .withOpacity(0.12),

    borderRadius:
        BorderRadius.circular(
      20,
    ),
  ),

  child: Text(
    item['period'],

    maxLines: 1,

    overflow:
        TextOverflow.ellipsis,

    style: TextStyle(
      fontSize:
          9 * textScale,

      fontWeight:
          FontWeight.w700,

      color: item['color'],
    ),
  ),
),

                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        /// ICON
                        Container(
                          width:
                              isTablet
                                  ? 56
                                  : 48,

                          height:
                              isTablet
                                  ? 56
                                  : 48,

                          decoration:
                              BoxDecoration(
                            color:
                                item['color']
                                    .withOpacity(
                              0.12,
                            ),

                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),

                          child: Icon(
                            item['icon'],

                            size:
                                isTablet
                                    ? 28
                                    : 24,

                            color:
                                item['color'],
                          ),
                        ),

                        const SizedBox(width: 12),

                        /// CONTENT
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
Text(
  item['subject'],

  maxLines: 1,

  overflow:
      TextOverflow.ellipsis,

  style: TextStyle(
    fontSize:
        15 * textScale,

    fontWeight:
        FontWeight.w700,
  ),
),

                              const SizedBox(
                                height: 6,
                              ),

                              Text(
                                item['teacher'],

                                maxLines: 1,

                                overflow:
                                    TextOverflow
                                        .ellipsis,

                                style:
                                    TextStyle(
                                  fontSize:
                                      12 *
                                          textScale,

                                  color: Colors
                                      .grey
                                      .shade700,
                                ),
                              ),

                              if (item['room'] !=
                                  "")
                                Padding(
                                  padding:
                                      const EdgeInsets.only(
                                    top: 2,
                                  ),

                                  child: Text(
                                    item['room'],

                                    maxLines:
                                        1,

                                    overflow:
                                        TextOverflow
                                            .ellipsis,

                                    style:
                                        TextStyle(
                                      fontSize:
                                          12 *
                                              textScale,

                                      color: Colors
                                          .grey
                                          .shade700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 6),

                        Icon(
                          Icons
                              .chevron_right_rounded,

                          size: 20,

                          color:
                              Colors.grey.shade400,
                        ),
                          
                        
                      ],
                    ),
        ),
      ),
    ],
  ),
                  );
                },
                childCount:
                    schedules.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 18),
          ),

          /// FOOTER
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
              ),

              child: Container(
                padding:
                    const EdgeInsets.all(
                  14,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),

                  border: Border.all(
                    color:
                        Colors.grey.shade200,
                  ),
                ),

                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color:
                          Colors.deepPurple,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        "Timetable is subject to change.",

                        style: TextStyle(
                          fontSize:
                              12 * textScale,

                          color:
                              Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCard({
    required String title,
    required String time,
    required String subject,
    required String teacher,
    required String room,
    required Color color,
    required IconData icon,
    required double textScale,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: TextStyle(
                    fontSize:
                        11 * textScale,

                    fontWeight:
                        FontWeight.w700,

                    color: color,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  time,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize:
                        11 * textScale,

                    color:
                        Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  subject,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize:
                        15 * textScale,

                    fontWeight:
                        FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  "$teacher • $room",

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize:
                        12 * textScale,

                    color:
                        Colors.grey.shade700,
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

/// STICKY HEADER
class _StickyDayHeader
    extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyDayHeader({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(
    covariant _StickyDayHeader oldDelegate,
  ) {
    return true;
  }
}
