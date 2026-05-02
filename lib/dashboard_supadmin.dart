import 'package:flutter/material.dart';

class SuperAdminDashboardContent extends StatelessWidget {
  const SuperAdminDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [

          // 🎨 HEADER (colorful but not childish)
          _Header(),

          SizedBox(height: 20),

          // 📊 STATS
          Row(
            children: [
              AdminCard(title: "Users", value: "1,240", color: Color(0xFF6C63FF)),
              AdminCard(title: "Sessions", value: "312", color: Color(0xFF00C9A7)),
            ],
          ),
          Row(
            children: [
              AdminCard(title: "Schools", value: "24", color: Color(0xFFFF8A65)),
              AdminCard(title: "Tickets", value: "18", color: Color(0xFFFFC107)),
            ],
          ),

          SizedBox(height: 20),

          // ⚡ QUICK ACTIONS
          _SectionTitle(title: "Quick Actions"),

          Row(
            children: [
              AdminAction(icon: Icons.person_add, label: "Add User", color: Color(0xFF6C63FF)),
              AdminAction(icon: Icons.school, label: "Add School", color: Color(0xFF00C9A7)),
            ],
          ),
          Row(
            children: [
              AdminAction(icon: Icons.settings, label: "Settings", color: Color(0xFFFF8A65)),
              AdminAction(icon: Icons.bar_chart, label: "Reports", color: Color(0xFFFFC107)),
            ],
          ),

          SizedBox(height: 20),

          // 📌 STATUS
          _SectionTitle(title: "System Status"),

          StatusTile(title: "Server", status: "Running", color: Colors.green),
          StatusTile(title: "Database", status: "Connected", color: Colors.green),
          StatusTile(title: "API", status: "Stable", color: Colors.green),
        ],
      ),
    );
  }
}

//////////////////// HEADER ////////////////////

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF00C9A7)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Welcome Admin 👋",
              style: TextStyle(color: Colors.white70)),
          SizedBox(height: 5),
          Text("Super Admin Dashboard",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

//////////////////// CARD ////////////////////

class AdminCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const AdminCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          print("$title clicked");
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 10,
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//////////////////// ACTION ////////////////////

class AdminAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const AdminAction({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          print("$label clicked");
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

//////////////////// STATUS ////////////////////

class StatusTile extends StatelessWidget {
  final String title;
  final String status;
  final Color color;

  const StatusTile({
    super.key,
    required this.title,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          radius: 6,
        ),
        title: Text(title),
        trailing: Text(
          status,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

//////////////////// SECTION ////////////////////

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}