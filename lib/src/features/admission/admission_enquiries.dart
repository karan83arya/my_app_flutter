import 'package:flutter/material.dart';
import 'package:my_app/src/features/admission/admission_raise_enquiry.dart';
import 'package:my_app/src/features/admission/adm_enq_detail.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';
import 'package:my_app/src/widgets/avatar_utils.dart';
import 'package:my_app/src/widgets/custom_floating_button.dart';
import 'package:my_app/src/widgets/text_utils.dart';
import 'package:my_app/src/features/admission/adm_convert.dart';

class AdmissionEnquiries extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final int? schoolId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const AdmissionEnquiries({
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
  State<AdmissionEnquiries> createState() =>
      _AdmissionEnquiriesState();
}

class _AdmissionEnquiriesState
    extends State<AdmissionEnquiries> {

  List enquiries = [];
  List filtered = [];

  bool loading = true;

  String selectedFilter = "All";

  final List<Map<String, dynamic>> filters = [

    {
      "title": "All",
      "icon": Icons.grid_view_rounded,
      "color": Color(0xFF7B4DFF),
    },

    {
      "title": "New",
      "icon": Icons.fiber_new_rounded,
      "color": Color(0xFFFF5E7A),
    },

    {
      "title": "Contacted",
      "icon": Icons.pending_actions_rounded,
      "color": Color(0xFFFFA726),
    },

    {
      "title": "Scheduled",
      "icon": Icons.calendar_month_rounded,
      "color": Color(0xFF7C4DFF),
    },

    {
      "title": "Admitted",
      "icon": Icons.school_rounded,
      "color": Color(0xFF2DBE60),
    },

    {
      "title": "Rejected",
      "icon": Icons.lock_rounded,
      "color": Color.fromARGB(255, 255, 0, 0),
    },
  ];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

void fetchData() async {

  try {

    final data =
        await ApiService.getAdmissionEnquiries(
          widget.schoolId!,
        );

    setState(() {

      enquiries = data;
      filtered = data;
      loading = false;
    });

  } catch (e) {

    print("❌ ERROR: $e");

    setState(() {
      loading = false;
    });
  }
}

  void search(String query) {

    final q = query.toLowerCase().trim();

    setState(() {

      filtered = enquiries.where((e) {

        final name =
            (e['studentName'] ?? '')
                .toString()
                .toLowerCase();

        final email =
            (e['email'] ?? '')
                .toString()
                .toLowerCase();

        final phone =
            (e['mobile'] ?? '')
                .toString()
                .toLowerCase();

        return name.contains(q) ||
            email.contains(q) ||
            phone.contains(q);

      }).toList();
    });
  }

  Color getStatusColor(String status) {

    switch (status.toLowerCase()) {

      case "new":
        return const Color(0xFFFF5E7A);

      case "contacted":
        return const Color(0xFFFFA726);

      case "scheduled":
        return const Color(0xFF7C4DFF);

      case "admitted":
        return const Color(0xFF2DBE60);

      case "rejected":
        return const Color.fromARGB(255, 255, 0, 0);

      default:
        return const Color(0xFF7B4DFF);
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

      child: Stack(

        children: [

          Container(

            color: const Color(0xFFF5F6FB),

            child: loading

                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF7B4DFF),
                    ),
                  )

                : CustomScrollView(

                    slivers: [

                      /// HEADER
                      SliverToBoxAdapter(

                        child: Column(

                          children: [

                            SupportHeader(

                              topLabel: "Admissions",

                              title: "Enquiries",

                              subtitle:
                                  "Manage and respond to \nenquiries efficiently.",

                              imagePath:
                                  "assets/images/enquiries.png",

                              gradientColors: const [

                               Color(0xFF7F5CFF),
                               Color(0xFFB084FF),
                              ],

                              imageHeight: 115,
                              imageWidth: 115,
                              imageRight: -15,
                              imageBottom: 0,
                            ),

                            const SizedBox(height: 2),
                          ],
                        ),
                      ),

                      /// STICKY FILTER + SEARCH
                      SliverPersistentHeader(

                        pinned: true,

                        delegate: _StickyHeaderDelegate(

                          child: Container(

                            color: const Color(0xFFF5F6FB),

                          
padding: const EdgeInsets.only(
  top: 4,
  bottom: 6,
),

                            child: Column(

                              children: [
                                /// FILTERS
                                SizedBox(

                                  height: 42,

                                  child: ListView.separated(

                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),

                                    scrollDirection:
                                        Axis.horizontal,

                                    itemBuilder:
                                        (context, index) {

                                      final item =
                                          filters[index];

                                      final bool isSelected =
                                          selectedFilter ==
                                              item['title'];

                                      return GestureDetector(

onTap: () {

  final filter =
      item['title'];

  setState(() {

    selectedFilter = filter;

    if (filter == "All") {

      filtered = enquiries;

    } else {

      filtered = enquiries.where((e) {

        final status =
            (e['enquiryStatus'] ?? '')
                .toString()
                .toLowerCase();

        return status ==
            filter.toLowerCase();
      }).toList();
    }
  });
},

                                        child:
                                            AnimatedContainer(

                                          duration:
                                              const Duration(
                                            milliseconds: 250,
                                          ),

                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 18,
                                          ),

                                          decoration:
                                              BoxDecoration(

                                            color: Colors.white,

                                            borderRadius:
                                                BorderRadius.circular(
                                              18,
                                            ),

                                            border: Border.all(

                                              color: isSelected
                                                  ? item['color']
                                                  : Colors
                                                      .transparent,

                                              width: 1.5,
                                            ),

                                            boxShadow: [

                                              BoxShadow(

                                                color: Colors.black
                                                    .withOpacity(
                                                        0.04),

                                                blurRadius: 10,

                                                offset:
                                                    const Offset(
                                                  0,
                                                  4,
                                                ),
                                              ),
                                            ],
                                          ),

                                          child: Row(

                                            children: [

                                              Icon(
                                                item['icon'],
                                                size: 20,
                                                color:
                                                    item['color'],
                                              ),

                                              const SizedBox(
                                                  width: 8),

                                              Text(

                                                item['title'],

                                                style: TextStyle(

                                                  fontWeight:
                                                      FontWeight
                                                          .w600,

                                                  color:
                                                      isSelected
                                                          ? item[
                                                              'color']
                                                          : Colors
                                                              .black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },

                                    separatorBuilder:
                                        (_, __) =>
                                            const SizedBox(
                                                width: 10),

                                    itemCount: filters.length,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                /// SEARCH
                                Padding(

                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),

                                  child: Row(

                                    children: [

                                      Expanded(

                                        child: Container(

                                          decoration:
                                              BoxDecoration(

                                            color: Colors.white,

                                            borderRadius:
                                                BorderRadius.circular(
                                              18,
                                            ),

                                            boxShadow: [

                                              BoxShadow(

                                                color: Colors.black
                                                    .withOpacity(
                                                        0.04),

                                                blurRadius: 10,

                                                offset:
                                                    const Offset(
                                                  0,
                                                  4,
                                                ),
                                              ),
                                            ],
                                          ),

                                          child: TextField(

                                            onChanged: search,

                                            decoration:
                                                const InputDecoration(

                                              hintText:
                                                  "Search enquiries...",

                                              prefixIcon:
                                                  Icon(
                                                Icons
                                                    .search_rounded,
                                                color:
                                                    Colors.grey,
                                              ),

                                              border:
                                                  InputBorder.none,

                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                vertical: 18,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      Container(

                                        height: 54,
                                        width: 54,

                                        decoration:
                                            BoxDecoration(

                                          color: Colors.white,

                                          borderRadius:
                                              BorderRadius.circular(
                                            18,
                                          ),

                                          boxShadow: [

                                            BoxShadow(

                                              color: Colors.black
                                                  .withOpacity(
                                                      0.04),

                                              blurRadius: 10,

                                              offset:
                                                  const Offset(
                                                0,
                                                4,
                                              ),
                                            ),
                                          ],
                                        ),

                                        child: IconButton(

                                          onPressed: () {},

                                          icon: const Icon(
                                            Icons.tune_rounded,
                                            color: Color(
                                                0xFF7B4DFF),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      /// EMPTY STATE
                      if (filtered.isEmpty)

                        SliverFillRemaining(

                          child: Center(

                            child: Column(

                              mainAxisAlignment:
                                  MainAxisAlignment.center,

                              children: [

                                Icon(
                                  Icons.search_off_rounded,
                                  size: 75,
                                  color: Colors.grey
                                      .withOpacity(0.5),
                                ),

                                const SizedBox(height: 14),

                                const Text(
                                  "No enquiries found",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight:
                                        FontWeight.w700,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  "Try another keyword",
                                  style: TextStyle(
                                    color:
                                        Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )

                      else

                        SliverPadding(

                          padding: const EdgeInsets.only(
                            left: 14,
                            right: 14,
                            top: 2,
                            bottom: 120,
                          ),

                          sliver: SliverList(

                            delegate:
                                SliverChildBuilderDelegate(

                              (context, index) {

                                final item =
                                    filtered[index];

                                final name =
                                    TextUtils.capitalizeWords(
                                  item['studentName'] ??
                                      'Unknown',
                                );

                                final email =
                                    item['email'] ?? '';

                                final phone =
                                    item['mobile'] ?? '';

                                final status =
                                    item['enquiryStatus'] ??
                                        'New';

                                return Container(

                                  margin:
                                      const EdgeInsets.only(
                                    bottom: 10,
                                  ),

                                  decoration: BoxDecoration(

                                    color: Colors.white,

                                    borderRadius:
                                        BorderRadius.circular(
                                      24,
                                    ),

                                    boxShadow: [

                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.04),
                                        blurRadius: 14,
                                        offset:
                                            const Offset(0, 6),
                                      ),
                                    ],
                                  ),

                                  child: InkWell(

                                    borderRadius:
                                        BorderRadius.circular(
                                      24,
                                    ),

                                    onTap: () {

                                      Navigator.push(

                                        context,

                                        MaterialPageRoute(

                                          builder:
                                              (context) =>
                                                  EnquiryDetailPage(

                                            enquiryId:
                                                item['id'],

                                            menus:
                                                widget.menus,

                                            isLoadingMenus:
                                                widget
                                                    .isLoadingMenus,

                                            photoUrl:
                                                widget
                                                    .photoUrl,

                                            userId:
                                                widget
                                                    .userId,

                                            navigateToPage:
                                                widget
                                                    .navigateToPage,

                                            refreshPhoto:
                                                widget
                                                    .refreshPhoto,
                                          ),
                                        ),
                                      );
                                    },

                                    child: Padding(

                                      padding:
                                          const EdgeInsets.all(
                                        10,
                                      ),

                                      child: Row(

                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,

                                        children: [

                                          /// AVATAR
                                          CircleAvatar(

                                            radius: 32,

                                            backgroundColor:
                                                AvatarUtils
                                                    .getAvatarColor(
                                              name,
                                            ),

                                            child: Text(

                                              AvatarUtils
                                                  .getInitial(
                                                name,
                                              ),

                                              style:
                                                  TextStyle(

                                                fontSize: 24,

                                                fontWeight:
                                                    FontWeight
                                                        .bold,

                                                color:
                                                    AvatarUtils
                                                        .getTextColor(
                                                  name,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(
                                              width: 16),

                                          /// DETAILS
                                          Expanded(

                                            child: Column(

                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,

                                              children: [

Row(

  crossAxisAlignment:
      CrossAxisAlignment.center,

  children: [

    Expanded(

      child: Text(

        name,

        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    ),



    /// STATUS
    Container(

      padding:
          const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 2,
      ),

      decoration: BoxDecoration(

        color: getStatusColor(
          status,
        ).withOpacity(0.12),

        borderRadius:
            BorderRadius.circular(50),
      ),

      child: Text(

  status,

  style: TextStyle(

    fontSize: 12,

    fontWeight: FontWeight.w600,

    color: getStatusColor(status),
  ),
),
    ),

    const SizedBox(width: 4),

    /// 3 DOT MENU
    PopupMenuButton<String>(

      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),

      icon: Icon(

        Icons.more_vert_rounded,

        color: Colors.grey.shade700,
      ),

      shape: RoundedRectangleBorder(

        borderRadius:
            BorderRadius.circular(14),
      ),

      onSelected: (value) {

        if (value == "edit") {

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

                userId:
                    widget.userId,
                schoolId: widget.schoolId,
                navigateToPage:
                    widget.navigateToPage,

                refreshPhoto:
                    widget.refreshPhoto,
              ),
            ),
          );
        }

else if (value == "convert") {

  Navigator.push(

    context,

    MaterialPageRoute(

      builder: (_) =>
          AdmissionConvertPage(

        enquiryId: item['id'],

        menus: widget.menus,

        isLoadingMenus:
            widget.isLoadingMenus,

        photoUrl:
            widget.photoUrl,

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

        else if (value ==
            "delete") {

          ScaffoldMessenger.of(
                  context)
              .showSnackBar(

            const SnackBar(

              content: Text(
                "Delete clicked",
              ),
            ),
          );
        }
      },

      itemBuilder: (context) => [

        PopupMenuItem(

          value: "edit",

          child: Row(

            children: const [

              Icon(
                Icons.edit_rounded,
                color:
                    Color(0xFF5E5CE6),
                size: 18,
              ),

              SizedBox(width: 10),

              Text("Edit"),
            ],
          ),
        ),

        PopupMenuItem(

          value: "convert",

          child: Row(

            children: const [

              Icon(
                Icons.school_rounded,
                color:
                    Color(0xFF16A34A),
                size: 18,
              ),

              SizedBox(width: 10),

              Text(
                "Convert to Admission",
              ),
            ],
          ),
        ),

        PopupMenuItem(

          value: "delete",

          child: Row(

            children: const [
  
              Icon(
                Icons.delete_rounded,
                color: Colors.red,
                size: 18,
              ),

              SizedBox(width: 10),

              Text("Delete"),
            ],
          ),
        ),
      ],
    ),
  ],
),

                                                const SizedBox(height: 2),

                                                Text(
                                                  email,
                                                  style: TextStyle(
                                                    color: Colors
                                                        .grey
                                                        .shade700,
                                                    fontSize: 15,
                                                  ),
                                                ),

                                                const SizedBox( height: 3),

                                                Text(
                                                  phone,
                                                  style: TextStyle(
                                                    color: Colors
                                                        .grey
                                                        .shade700,
                                                    fontSize: 15,
                                                  ),
                                                ),

                                                const SizedBox(height: 5),

                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons.calendar_today_rounded,
                                                      size: 16,
                                                      color: Colors
                                                          .grey
                                                          .shade600,
                                                    ),

                                                    const SizedBox(width: 2),

                                                    Text(
                                                      item['createdAt'] != null
                                                          ? item['createdAt']
                                                              .toString()
                                                              .split(' ')[0]
                                                          : '',
                                                      style: TextStyle(
                                                        color: Colors
                                                            .grey
                                                            .shade700,
                                                      ),
                                                    ),

                                                    const SizedBox(width:14),

                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF1EBFF,),
                                                        borderRadius: BorderRadius.circular(50),
                                                      ),

                                                      child: Text(
                                                        "ENQ-${item['id']}",
                                                        style: const TextStyle(
                                                          color: Color(0xFF7B4DFF),
                                                          fontWeight: FontWeight.w700,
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
                                  ),
                                );
                              },
                              childCount: filtered.length,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),

          /// FLOATING BUTTON
          Positioned(
            bottom: 22,
            right: 20,
            child: CustomFloatingButton(
              label: "Raise Enquiry",
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RaiseEnquiryPage(
                      menus: widget.menus,
                      isLoadingMenus: widget.isLoadingMenus,
                      photoUrl:  widget.photoUrl,
                      userId: widget.userId,
                      schoolId: widget.schoolId,
                      navigateToPage: widget.navigateToPage,
                      refreshPhoto: widget.refreshPhoto,
                    ),
                  ),
                );
                fetchData();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate
    extends SliverPersistentHeaderDelegate {

  final Widget child;

  _StickyHeaderDelegate({
    required this.child,
  });

  @override
  double get minExtent => 112;

  @override
  double get maxExtent => 112;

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
    covariant SliverPersistentHeaderDelegate oldDelegate,
  ) {
    return true;
  }
}
