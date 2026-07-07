import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF0D47A1);

class SchoolListPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const SchoolListPage({

    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<SchoolListPage> createState() =>_SchoolListPageState();
}
class _SchoolListPageState
    extends State<SchoolListPage> {
  bool isLoading = true;
  List<dynamic> schools = [];

  @override
  void initState() {
    super.initState();
    loadSchools();
  }

  Future<void> loadSchools() async {
    try {
      final data =
          await ApiService.getSchools();

      setState(() {
        schools = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  String getSchoolType(int? id) {
    switch (id) {

      case 1:
        return "Private School";

      case 2:
        return "Government School";

      case 3:
        return "Aided School";

      case 4:
        return "International School";

      case 5:
        return "Central School";

      case 6:
        return "Sainik School";

      case 7:
        return "Military School";

      case 8:
        return "Residential School";

      default:
        return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus:widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userId,
      navigateToPage:widget.navigateToPage,
      refreshPhoto:widget.refreshPhoto,
      child: isLoading
          ? const Center(
              child:CircularProgressIndicator(),
            )

          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: schools.length,
              itemBuilder: (context, index) {
                final school =schools[index];
                return Card(
                  elevation: 2,
                  margin:
                      const EdgeInsets.only(
                    bottom: 14,
                  ),

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  child: ListTile(

                    contentPadding:
                        const EdgeInsets.all(
                      14,
                    ),

                    leading: CircleAvatar(

                      radius: 28,

                      backgroundColor:
                          Colors.blue.shade100,

                      child: Text(

                        school['schoolName']
                            [0],

                        style:
                            const TextStyle(

                          fontWeight:
                              FontWeight.bold,

                          color: primaryColor,
                        ),
                      ),
                    ),

                    title: Text(

                      school['schoolName']
                          ?? '',

                      style:
                          const TextStyle(

                        fontWeight:
                            FontWeight.bold,

                        fontSize: 16,
                      ),
                    ),

                    subtitle: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        const SizedBox(
                          height: 6,
                        ),

                        Text(
                          "Reg No: ${school['schoolRegistrationNo']}",
                        ),

                        const SizedBox(
                          height: 6,
                        ),

                        Container(

                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),

                          decoration:
                              BoxDecoration(

                            color:
                                Colors.blue.shade50,

                            borderRadius:
                                BorderRadius.circular(
                              20,
                            ),
                          ),

                          child: Text(

                            getSchoolType(
                              school[
                                  'schoolTypeId'],
                            ),

                            style:
                                const TextStyle(

                              fontWeight:
                                  FontWeight.w600,

                              color:
                                  primaryColor,
                            ),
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
}
