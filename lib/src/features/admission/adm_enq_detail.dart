import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

class EnquiryDetailPage extends StatefulWidget {
  final int enquiryId;
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const EnquiryDetailPage({
    super.key, 
    required this.enquiryId,
    required this.menus,
    required this.isLoadingMenus,  
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
    });

  @override
  State<EnquiryDetailPage> createState() => _EnquiryDetailPageState();
}

class _EnquiryDetailPageState extends State<EnquiryDetailPage> {
  Map<String, dynamic>? enquiry;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchDetails();
  }

  void fetchDetails() async {
    try {
      final data = await ApiService.getEnquiryById(widget.enquiryId);
      setState(() {
        enquiry = data;
        loading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => loading = false);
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

    child: loading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : enquiry == null
            ? const Center(
                child: Text("No data found"),
              )
            : Container(
                color: const Color(0xFFF4F6FA),

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    children: [

                      // HEADER
                      Container(
                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2196F3),
                              Color(0xFF64B5F6),
                            ],
                          ),

                          borderRadius:
                              BorderRadius.circular(16),
                        ),

                        child: Row(
                          children: [

                            CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.white,

                              child: Text(
                                enquiry!['studentName'][0],

                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                enquiry!['studentName'],

                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      buildSection(
                        "Student Details",
                        Colors.pink,
                        [
                          buildTile(Icons.person, "DOB", enquiry!['dateOfBirth']),
                          buildTile(Icons.badge, "Gender", enquiry!['gender']),
                          buildTile(Icons.flag, "Nationality", enquiry!['nationality']),
                          buildTile(Icons.school, "Institution", enquiry!['currentInstitution']),
                        ],
                      ),

                      buildSection(
                        "Parent Details",
                        Colors.purple,
                        [
                          buildTile(Icons.person_outline, "Father", enquiry!['fatherName']),
                          buildTile(Icons.person_outline, "Mother", enquiry!['motherName']),
                          buildTile(Icons.phone, "Mobile", enquiry!['mobile']),
                          buildTile(Icons.email, "Email", enquiry!['email']),
                        ],
                      ),

                      buildSection(
                        "Address",
                        Colors.blue,
                        [
                          buildTile(Icons.location_on, "Address", enquiry!['address']),
                          buildTile(Icons.public, "Country", enquiry!['countryName']),
                          buildTile(Icons.map, "State", enquiry!['stateName']),
                          buildTile(Icons.location_city, "City", enquiry!['cityName']),
                          buildTile(Icons.pin_drop, "Pincode", enquiry!['addressPincode']),
                        ],
                      ),

                      buildSection(
                        "Course Details",
                        Colors.teal,
                        [
                          buildTile(Icons.menu_book, "Course", enquiry!['courseApplying']),
                          buildTile(Icons.calendar_today, "Year", enquiry!['academicYear']),
                          buildTile(Icons.apartment, "Campus", enquiry!['preferredCampus']),
                          buildTile(Icons.campaign, "Heard From", enquiry!['heardFrom']),
                        ],
                      ),

                      buildSection(
                        "Additional Info",
                        Colors.orange,
                        [
                          buildTile(Icons.help_outline, "Questions", enquiry!['questions']),
                          buildTile(Icons.note, "Special Requirements", enquiry!['specialRequirements']),
                        ],
                      ),

                      buildSection(
                        "System Info",
                        Colors.indigo,
                        [
                          buildTile(Icons.access_time, "Created", enquiry!['createdAt']),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
  );
}

  // 🔹 SECTION UI
  Widget buildSection(String title, Color color, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.8),
                  color.withOpacity(0.5),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  // 🔹 TILE UI
  Widget buildTile(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: value ?? "-",
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
