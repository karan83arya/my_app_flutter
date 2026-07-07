import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/widgets/app_layout.dart';

const primaryColor = Color(0xFF0D47A1);

class TicketsPage extends StatefulWidget {

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const TicketsPage({

    super.key,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  List<dynamic> tickets = [];
  List<dynamic> filteredTickets = [];
  bool isLoading = true;

  String searchQuery = "";
  String selectedStatus = "All";
  String selectedPriority = "All";

  @override
  void initState() {
    super.initState();
    fetchTickets();
  }

  Future<void> fetchTickets() async {
    final data = await ApiService.getAllTickets();
    setState(() {
      tickets = data;
      filteredTickets = data;
      isLoading = false;
    });
  }

  void applyFilters() {
    setState(() {
      filteredTickets = tickets.where((t) {
        final matchSearch = t['subject']
            .toLowerCase()
            .contains(searchQuery.toLowerCase());

        final matchStatus =
            selectedStatus == "All" || t['status'] == selectedStatus;

        final matchPriority =
            selectedPriority == "All" || t['priority'] == selectedPriority;

        return matchSearch && matchStatus && matchPriority;
      }).toList();
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Open":
        return Colors.red;
      case "In Progress":
        return Colors.orange;
      case "Resolved":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color getPriorityColor(String? priority) {
    switch (priority) {
      case "High":
        return Colors.red;
      case "Medium":
        return Colors.orange;
      case "Low":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void openFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Filters", style: TextStyle(fontSize: 18)),

              DropdownButton<String>(
                value: selectedStatus,
                items: ["All", "Open", "In Progress", "Resolved"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => selectedStatus = val!),
              ),

              DropdownButton<String>(
                value: selectedPriority,
                items: ["All", "Low", "Medium", "High"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => selectedPriority = val!),
              ),

              ElevatedButton(
                onPressed: () {
                  applyFilters();
                  Navigator.pop(context);
                },
                child: const Text("Apply"),
              )
            ],
          ),
        );
      },
    );
  }

  void openDialog(dynamic ticket) {
    String newStatus = ticket['status'];
    final imagePath = ticket['imageUrl'];


    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
child: Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      /// 🔥 HEADER
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              ticket['subject'],
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: getStatusColor(ticket['status']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              ticket['status'],
              style: TextStyle(
                color: getStatusColor(ticket['status']),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      /// 🔹 DESCRIPTION
      Text(
        ticket['description'] ?? "",
        style: const TextStyle(color: Colors.black87),
      ),

      const SizedBox(height: 14),

      /// 🔹 ATTACHMENT
      if (imagePath != null && imagePath.toString().isNotEmpty)
        InkWell(
          onTap: () {
            showDialog(
              context: context,
              barrierColor: Colors.black,
              builder: (_) => Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      child: Image.network(
                        imagePath,
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const CircleAvatar(
                        backgroundColor: Colors.black,
                        child: Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          child: Row(
            children: const [
              Icon(Icons.attachment, color: Colors.blue),
              SizedBox(width: 6),
              Text(
                "View Attachment",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),

      const SizedBox(height: 12),

      /// 🔹 INFO ROW
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("User ID: ${ticket['userId']}"),
          Text(
            ticket['priority'] ?? "N/A",
            style: TextStyle(
              color: getPriorityColor(ticket['priority']),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      /// 🔹 STATUS DROPDOWN
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return DropdownButtonFormField<String>(
            initialValue: newStatus,
            decoration: const InputDecoration(
              labelText: "Update Status",
              border: OutlineInputBorder(),
            ),
            items: ["Open", "In Progress", "Resolved"]
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ))
                .toList(),
            onChanged: (val) {
              setStateDialog(() {
                newStatus = val!;
              });
            },
          );
        },
      ),

      const SizedBox(height: 16),

      /// 🔥 ACTION BUTTON
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () async {
            await ApiService.updateTicketStatus(
              id: ticket['id'],
              status: newStatus,
            );

            Navigator.pop(context);
            fetchTickets();
          },
          child: const Text(
            "Update Status",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    ],
  ),
),
        );
      },
    );
  }

  Widget buildTicketCard(dynamic ticket) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            color: Colors.black.withOpacity(0.08),
          )
        ],
      ),
      child: InkWell(
        onTap: () => openDialog(ticket),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(ticket['subject'],
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                Text(ticket['status'],
                    style: TextStyle(
                        color: getStatusColor(ticket['status']),
                        fontWeight: FontWeight.bold))
              ],
            ),
            const SizedBox(height: 6),
            Text(ticket['description'],
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("User Id: ${ticket['userId']}"),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: getPriorityColor(ticket['priority']).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    ticket['priority'] ?? "N/A",
                    style: TextStyle(
                      color: getPriorityColor(ticket['priority']),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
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
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [

              // 🔍 SEARCH BAR
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search tickets...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    searchQuery = val;
                    applyFilters();
                  },
                ),
              ),

              // 🔥 FILTERS (NOW ALWAYS VISIBLE)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [

                    // STATUS FILTER
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: "Status",
                          border: OutlineInputBorder(),
                        ),
                        items: ["All", "Open", "In Progress", "Resolved"]
                            .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedStatus = val!;
                            applyFilters();
                          });
                        },
                      ),
                    ),

                    const SizedBox(width: 10),

                    // PRIORITY FILTER
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedPriority,
                        decoration: const InputDecoration(
                          labelText: "Priority",
                          border: OutlineInputBorder(),
                        ),
                        items: ["All", "Low", "Medium", "High"]
                            .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedPriority = val!;
                            applyFilters();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 📋 LIST
              Expanded(
                child: filteredTickets.isEmpty
                    ? const Center(child: Text("No tickets raised yet"))
                    : ListView.builder(
                        itemCount: filteredTickets.length,
                        itemBuilder: (_, i) =>
                            buildTicketCard(filteredTickets[i]),
                      ),
              ),
            ],
          ),
  );
}
}
