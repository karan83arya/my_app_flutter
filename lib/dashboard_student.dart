import 'package:flutter/material.dart';

class StudentDashboardContent extends StatelessWidget {
  const StudentDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // 🔷 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Welcome Back 👋",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                SizedBox(height: 5),
                Text("Student Dashboard",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [

                // 📊 SUMMARY CARDS
                Row(
                  children: const [
                    DashboardCard(title: "Attendance", value: "78%", color: Colors.blue),
                    DashboardCard(title: "Assignments", value: "3 Pending", color: Colors.red),
                  ],
                ),

                Row(
                  children: const [
                    DashboardCard(title: "Fees", value: "Due", color: Colors.orange),
                    DashboardCard(title: "Grades", value: "B+", color: Colors.green),
                  ],
                ),

                const SizedBox(height: 20),

                // 📌 TASKS
                const SectionTitle(title: "Upcoming Tasks"),
                const TaskTile(title: "Math Assignment", subtitle: "Due Tomorrow"),
                const TaskTile(title: "Physics Lab", subtitle: "Due in 2 days"),

                const SizedBox(height: 20),

                // 📅 CLASSES
                const SectionTitle(title: "Today’s Classes"),
                const TaskTile(title: "Math", subtitle: "10:00 - 11:00"),
                const TaskTile(title: "Physics", subtitle: "12:00 - 1:00"),

                const SizedBox(height: 20),

                // ⚡ QUICK ACTIONS
                const SectionTitle(title: "Quick Actions"),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    ActionTile(icon: Icons.upload, label: "Submit Assignment"),
                    ActionTile(icon: Icons.support, label: "Raise Ticket"),
                    ActionTile(icon: Icons.book, label: "Courses"),
                    ActionTile(icon: Icons.payment, label: "Pay Fees"),
                  ],
                ),

                const SizedBox(height: 20),

                // 📢 ANNOUNCEMENTS
                const SectionTitle(title: "Announcements"),
                const TaskTile(title: "Holiday Notice", subtitle: "Tomorrow is off"),
                const TaskTile(title: "Exam Schedule", subtitle: "Released"),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//////////////////// CARDS ////////////////////

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          print("$title clicked");
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

//////////////////// SECTION TITLE ////////////////////

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 10),
      child: Text(title,
          style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold)),
    );
  }
}

//////////////////// TASK TILE ////////////////////

class TaskTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const TaskTile({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF0D47A1),
          child: Icon(Icons.task, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

//////////////////// ACTION TILE ////////////////////

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const ActionTile({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          print("$label clicked");
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: Icon(icon, color: Colors.blue),
            ),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}