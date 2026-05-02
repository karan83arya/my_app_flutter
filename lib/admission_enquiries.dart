import 'package:flutter/material.dart';
import 'admission_raise_enquiry.dart';
import 'adm_enq_detail.dart';
import 'api_service.dart';

class AdmissionEnquiries extends StatefulWidget {
  const AdmissionEnquiries({super.key});

  @override
  State<AdmissionEnquiries> createState() => _AdmissionEnquiriesState();
}

class _AdmissionEnquiriesState extends State<AdmissionEnquiries> {
  List enquiries = [];
  List filtered = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  void fetchData() async {
    try {
      final data = await ApiService.getAdmissionEnquiries();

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
    setState(() {
      filtered = enquiries.where((e) {
        final name = (e['studentName'] ?? '').toString().toLowerCase();
        final email = (e['email'] ?? '').toString().toLowerCase();

        return name.contains(query.toLowerCase()) ||
            email.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Admission Enquiries",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              showSearch(
                context: context,
                delegate: MySearchDelegate(enquiries),
              );
            },
          )
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : filtered.isEmpty
              ? const Center(child: Text("No enquiries found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];

                    final name = item['studentName'] ?? 'Unknown';
                    final email = item['email'] ?? '';
                    final phone = item['mobile'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade50,
                            Colors.white,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                          )
                        ],
                      ),
                      child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EnquiryDetailPage(enquiryId: item['id']),
                          ),
                        );
                      },
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          name.toString().isNotEmpty
                              ? name[0].toUpperCase()
                              : "?",
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(email),
                          Text(phone),
                          const SizedBox(height: 5),
                        ],
                      ),
                    )
                  );
                },
              ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.add),
        label: const Text("Raise Enquiry",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
onPressed: () async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const RaiseEnquiryPage(),
    ),
  );

  // 🔥 REFRESH AFTER RETURN
  fetchData();
}, //do nothing,
      ),
    );
  }
}

class MySearchDelegate extends SearchDelegate {
  final List enquiries;

  MySearchDelegate(this.enquiries);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = "",
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = enquiries.where((e) {
      final name = (e['studentName'] ?? '').toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    return ListView(
      children: results
          .map(
            (e) => ListTile(
              title: Text(e['studentName'] ?? ''),
              subtitle: Text(e['email'] ?? ''),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}