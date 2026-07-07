import 'package:flutter/material.dart';

class TeacherDashboardContent extends StatelessWidget {
  const TeacherDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "Teacher Dashboard",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          Row(
            children: const [
              DashboardCard(title: "Students", value: "36", color: Color(0xFF6C63FF)),
              DashboardCard(title: "Assignments", value: "12", color: Color(0xFF00C9A7)),
            ],
          ),

          Row(
            children: const [
              DashboardCard(title: "Avg Score", value: "68%", color: Color(0xFFFFC107)),
              DashboardCard(title: "Pending", value: "5", color: Color(0xFFFF6F61)),
            ],
          ),

          const SizedBox(height: 20),

          const SectionTitle(title: "Subjects"),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              SubjectChip(name: "Math", className: "8A"),
              SubjectChip(name: "Math", className: "9B"),
              SubjectChip(name: "Physics", className: "10A"),
            ],
          ),

          const SectionTitle(title: "Today's Schedule"),

          ScheduleTile(time: "9:00 AM", subject: "Math", className: "8A"),
          ScheduleTile(time: "10:00 AM", subject: "Math", className: "9B"),
          ScheduleTile(time: "12:00 PM", subject: "Physics", className: "10A"),

          const SizedBox(height: 20),

          const SectionTitle(title: "Substitute Classes"),

          SubstituteTile(subject: "Chemistry", className: "9A"),

          const SizedBox(height: 20),

          const SectionTitle(title: "Assignments"),
          const AssignmentTile(title: "Math Homework", due: "Tomorrow"),
          const AssignmentTile(title: "Science Project", due: "2 Days"),

          const SizedBox(height: 20),

          const SectionTitle(title: "Students Performance"),
          const StudentTile(name: "Aman", score: 82),
          const StudentTile(name: "Riya", score: 53),
          const StudentTile(name: "Kunal", score: 23),
        ],
      ),
    );
  }
}

class SubstituteTile extends StatelessWidget {
  final String subject;
  final String className;

  const SubstituteTile({
    super.key,
    required this.subject,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.swap_horiz, color: Colors.orange),
      title: Text("Substitute: $subject"),
      subtitle: Text("Class $className"),
    );
  }
}

class ScheduleTile extends StatelessWidget {
  final String time;
  final String subject;
  final String className;

  const ScheduleTile({
    super.key,
    required this.time,
    required this.subject,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.schedule),
      title: Text("$subject - Class $className"),
      subtitle: Text(time),
    );
  }
}

//////////////////// SUBJECT CHIP ////////////////////

class SubjectChip extends StatelessWidget {
  final String name;
  final String className;

  const SubjectChip({
    super.key,
    required this.name,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubjectDetailPage(
              subject: name,
              className: className,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple)),
            Text("Class $className",
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

//////////////////// SUBJECT DETAIL PAGE ////////////////////

class SubjectDetailPage extends StatelessWidget {

  final String subject;
  final String className;

  const SubjectDetailPage({
    super.key,
    required this.subject,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final students = [
      {"name": "Aman", "score": 82},
      {"name": "Riya", "score": 53},
      {"name": "Kunal", "score": 23},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(subject)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          final score = student['score'] as int;

          Color color;
          if (score >= 75) {
            color = Colors.green;
          } else if (score >= 40) {
            color = Colors.orange;
          } else {
            color = Colors.red;
          }

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(student['name'] as String),
              subtitle: Text("Score: $score%"),
              trailing: Text(
                "$score%",
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}

//////////////////// CARD ////////////////////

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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
            ),
            borderRadius: BorderRadius.circular(16),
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

//////////////////// SECTION TITLE ////////////////////

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

//////////////////// ASSIGNMENT ////////////////////

class AssignmentTile extends StatelessWidget {
  final String title;
  final String due;

  const AssignmentTile({super.key, required this.title, required this.due});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF6C63FF),
          child: Icon(Icons.assignment, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text("Due: $due"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      ),
    );
  }
}

//////////////////// STUDENT TILE ////////////////////

class StudentTile extends StatelessWidget {
  final String name;
  final int score;

  const StudentTile({super.key, required this.name, required this.score});

  Color getColor() {
    if (score >= 75) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final color = getColor();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(name[0], style: const TextStyle(color: Colors.white)),
        ),
        title: Text(name),
        subtitle: Text("Score: $score%"),
        trailing: Text(
          "$score%",
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}