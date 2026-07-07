import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/tickets/ticket_form.dart';
import 'package:intl/intl.dart';
import 'package:my_app/src/widgets/app_layout.dart';
import 'package:my_app/src/widgets/support_header.dart';

const primaryColor = Color(0xFF0D47A1);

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

class UserTicketsPage extends StatefulWidget {

  final int userId;

  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userIdValue;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const UserTicketsPage({

    super.key,

    required this.userId,

    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userIdValue,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<UserTicketsPage> createState() => _UserTicketsPageState();
}

class _UserTicketsPageState extends State<UserTicketsPage> {
  List<dynamic> tickets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserTickets();
  }

  Future<void> fetchUserTickets() async {
    try {
      final data = await ApiService.getUserTickets(widget.userId);

      setState(() {
        tickets = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print(e);
    }
  }


void openTicketDialog(dynamic ticket, int index, {bool startEditing = false}) {
  showDialog(
    context: context,
builder: (context) => TicketDetailsDialog(
  ticket: ticket,
  startEditing: startEditing,
  onUpdate: (updatedTicket) async {
    await fetchUserTickets();

    ScaffoldMessenger.of(this.context).showSnackBar(
      const SnackBar(
        content: Text("Updated successfully"),
        backgroundColor: Colors.green,
      ),
    );
  },
),
  );
}

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      menus: widget.menus,
      isLoadingMenus:widget.isLoadingMenus,
      photoUrl: widget.photoUrl,
      userId: widget.userIdValue,
      navigateToPage:widget.navigateToPage,
      refreshPhoto:widget.refreshPhoto,

      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RaiseTicketPage(

                userId: widget.userId,
                menus: widget.menus,
                isLoadingMenus:widget.isLoadingMenus,
                photoUrl: widget.photoUrl,
                userIdValue:widget.userIdValue,
                navigateToPage: widget.navigateToPage,
                refreshPhoto:widget.refreshPhoto,
              ),
            ),
          );

          if (result == true) {
            fetchUserTickets();
          }
        },
      ),
      
child: Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF6EA8FF),
        Color(0xFF4596F5),
      ],
    ),
  ),

  child: isLoading
      ? const Center(child: CircularProgressIndicator())
      : tickets.isEmpty
          ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.support_agent,
                        size: 60, color: Colors.grey),
                    SizedBox(height: 10),
                    Center(
                      child: Text(
                        "No tickets raised",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                )
: Column(
    children: [

      /// TOP SECTION
SupportHeader(
  topLabel: "Support Center",
  title: "My Tickets",
  subtitle: "View updates, manage issues,\nand stay connected.",
  imagePath: "assets/images/support_bg.png",
  gradientColors: const [
    Color(0xFF0F82FF),
    Color(0xFF56CCF2),
  ],
),

      /// TICKET LIST
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFDFBFB), Color(0xFFEBEDEE)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                        border: Border(
                          left: BorderSide(color: primaryColor, width: 4),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => openTicketDialog(ticket, index, startEditing: ticket['status'].toString().toLowerCase() == "open",),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              /// 🔹 TOP ROW (ID + STATUS)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "LOG ID: ${ticket['ticketId']}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  if (ticket['status'] == "Open")
                                    PopupMenuButton<String>(
                                      onSelected: (value) async {
                                        if (value == "edit") {
                                          openTicketDialog(ticket, index, startEditing: true);
                                        }

                                        if (value == "delete") {
                                          try {
                                            await ApiService.deleteTicket(ticket['ticketId']);

                                            setState(() {
                                              tickets.removeAt(index);
                                            });

                                          } catch (e) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(e.toString())),
                                            );
                                          }
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: "edit",
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, color: Colors.blue, size: 18),
                                              SizedBox(width: 8),
                                              Text(
                                                "Edit",
                                                style: TextStyle(color: Colors.blue),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: "delete",
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete, color: Colors.red, size: 18),
                                              SizedBox(width: 8),
                                              Text(
                                                "Delete",
                                                style: TextStyle(color: Colors.red),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  
                  
                                ],
                              ),
                              const SizedBox(height: 8),

                              /// 🔹 TITLE
                              Text(
                                ticket['subject'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              const SizedBox(height: 8),

                              /// 🔹 CATEGORY
                              Row(
                                children: [
                                  const Icon(Icons.label,
                                      size: 16, color: Colors.blueGrey),
                                  const SizedBox(width: 6),
                                  Text(
                                    ticket['category'] ?? "",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              /// 🔹 CREATED DATE
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [

                                /// LEFT SIDE → DATE
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 16, color: Colors.grey),
                                      const SizedBox(width: 6),
                                      Text(
                                        DateFormat('dd MMM yyyy')
                                            .format(DateTime.parse(ticket['createdAt'])),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),

                                  /// RIGHT SIDE → 3 DOTS
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: getStatusColor(ticket['status']).withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          ticket['status'].toUpperCase(),
                                          style: TextStyle(
                                            color: getStatusColor(ticket['status']),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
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
      );
  }
}

class TicketDetailsDialog extends StatefulWidget {
  final dynamic ticket;
  final Function(dynamic) onUpdate;
  final bool startEditing;

  const TicketDetailsDialog({
    super.key,
    required this.ticket,
    required this.onUpdate,
    this.startEditing = false,
  });

  @override
  State<TicketDetailsDialog> createState() =>
      _TicketDetailsDialogState();
}

class _TicketDetailsDialogState extends State<TicketDetailsDialog> {
  late TextEditingController subjectController;
  late TextEditingController descriptionController;

  late String status;
  late String category;
  late String communicationMethod;

  bool isEditing = false;

  final categories = [
    "Academic Issue",
    "Fee Payment Issue",
    "Login Problem",
    "Exam/Result Query",
    "Technical Support",
  ];

  final communicationMethods = [
    "Direct Call",
    "Live Chat",
    "Email",
    "Online Meeting",
    "WhatsApp",
];

  @override
  void initState() {
    super.initState();
    subjectController =
        TextEditingController(text: widget.ticket['subject']);
    descriptionController =
        TextEditingController(text: widget.ticket['description'] ?? "");

    status = widget.ticket['status'];
    category = categories.contains(widget.ticket['category'])
    ? widget.ticket['category']
    : "Technical Support";

    communicationMethod = communicationMethods.contains(widget.ticket['communicationMethod'])
    ? widget.ticket['communicationMethod']
    : communicationMethods.first;

    isEditing = widget.startEditing;
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = widget.ticket['imageUrl'];
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      backgroundColor: const Color(0xFFF8F9FB),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Padding(
          padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
  children: [

    /// 🔹 TITLE
    const Expanded(
      child: Text(
        "Ticket Details",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),

    /// 🔹 STATUS
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: getStatusColor(status),
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    const SizedBox(width: 8),

    /// ❌ CLOSE BUTTON
    GestureDetector(
      onTap: () => Navigator.pop(context),
      child: const CircleAvatar(
        radius: 14,
        backgroundColor: Colors.white,
        child: Icon(Icons.close, size: 16, color: Colors.grey),
      ),
    ),
  ],
),

              const SizedBox(height: 15),

              /// 🔹 TITLE
              TextField(
                controller: subjectController,
                readOnly: !isEditing,
                style: const TextStyle(
                  color: Colors.black87, // stays dark always
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  labelText: "Title",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              /// 🔹 CATEGORY
              IgnorePointer(
                ignoring: !isEditing, // 👈 blocks touch when not editing
                child: DropdownButtonFormField<String>(
                  initialValue: category,
                  items: categories
                      .map((e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(
                              e,
                              style: const TextStyle(color: Colors.black87),
                            ),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => category = val);
                    }
                  },
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    labelText: "Category",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              /// 🔹 COMMUNICATION METHO
IgnorePointer(
  ignoring: !isEditing,
  child: DropdownButtonFormField<String>(
    initialValue: communicationMethod,
    items: communicationMethods
        .map((e) => DropdownMenuItem<String>(
              value: e,
              child: Text(
                e,
                style: const TextStyle(color: Colors.black87),
              ),
            ))
        .toList(),
    onChanged: (val) {
      if (val != null) {
        setState(() => communicationMethod = val);
      }
    },
    style: const TextStyle(
      color: Colors.black87,
      fontSize: 16,
    ),
    decoration: InputDecoration(
      labelText: "Communication Method",
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  ),
),

const SizedBox(height: 10),

              /// 🔹 DESCRIPTION
              TextField(
                controller: descriptionController,
                maxLines: 3,
                readOnly: !isEditing,
                style: const TextStyle(
                  color: Colors.black87, // stays dark always
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  labelText: "Description",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            
              const SizedBox(height: 10),

              /// 🔹 IMAGE PREVIEW (ONLY IF EXISTS)
              

if (imagePath != null && imagePath.toString().isNotEmpty)
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Attached Image",
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),

      GestureDetector(
        onTap: () {
  showDialog(
    context: context,
    barrierColor: Colors.black,
    builder: (_) => Stack(
      children: [
        // 🔹 Zoomable Image
Center(
  child: InteractiveViewer(
    minScale: 0.5,
    maxScale: 4,
    child: Image.network(
      imagePath,
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      fit: BoxFit.contain,
    ),
  ),
),

        // ❌ CLOSE BUTTON (TOP RIGHT)
        Positioned(
          top: 40,
          right: 20,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const CircleAvatar(
              backgroundColor: Colors.black ,
              child: Icon(Icons.close, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
},
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imagePath,
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),

      const SizedBox(height: 10),
    ],
  ),

              /// 🔹 CREATED DATE
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Created: ${DateFormat('dd MMM yyyy').format(DateTime.parse(widget.ticket['createdAt']))}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// 🔹 BUTTONS
              Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [

    if (isEditing) ...[
      TextButton(
        onPressed: () {
          Navigator.pop(context); // 🔥 FIXED
        },
        style: TextButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
        ),
        child: const Text("Cancel"),
      ),

      const SizedBox(width: 10),

      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
onPressed: () async {
  try {
    await ApiService.updateTicket(
      ticketId: widget.ticket['ticketId'],
      title: subjectController.text,
      description: descriptionController.text,
      category: category,
      communicationMethod: communicationMethod,
    );

    Navigator.pop(context); // ✅ CLOSE FIRST

    widget.onUpdate({
      ...widget.ticket,
      "subject": subjectController.text,
      "description": descriptionController.text,
      "category": category,
      "communicationMethod": communicationMethod,
    });



  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Update failed: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
},
        child: const Text("Update",
            style: TextStyle(color: Colors.white)),
      ),
    ],
  ],
)
            ],
          ),
        ),
      ),
    ),
    );
  }
}
