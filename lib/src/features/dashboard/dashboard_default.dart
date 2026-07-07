import 'package:flutter/material.dart';

class DefaultDashboardContent extends StatelessWidget {
  const DefaultDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [

          // 👋 HEADER
          Text(
            "Dashboard",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 20),

          // 📊 CARDS
          Row(
            children: [
              DefaultCard(title: "Users", value: "120"),
              DefaultCard(title: "Tasks", value: "8"),
            ],
          ),

          Row(
            children: [
              DefaultCard(title: "Messages", value: "5"),
              DefaultCard(title: "Alerts", value: "2"),
            ],
          ),

          SizedBox(height: 20),

          // 📌 ACTIVITY
          Text(
            "Recent Activity",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),

          SizedBox(height: 10),

          ActivityTile(
            title: "User created",
            subtitle: "New user added to system",
          ),
          ActivityTile(
            title: "Ticket raised",
            subtitle: "Support request submitted",
          ),
        ],
      ),
    );
  }
}

//////////////////// CARD ////////////////////

class DefaultCard extends StatelessWidget {
  final String title;
  final String value;

  const DefaultCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////// ACTIVITY ////////////////////

class ActivityTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const ActivityTile({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.black87,
          child: Icon(Icons.notifications, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}