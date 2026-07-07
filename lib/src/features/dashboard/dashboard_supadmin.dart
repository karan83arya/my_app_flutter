import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:my_app/src/features/users/user_management.dart';
import 'package:my_app/src/features/tickets/tickets.dart';
import 'package:my_app/src/features/users/add_user.dart';

class SuperAdminDashboardContent extends StatefulWidget {
  final List menus;
  final bool isLoadingMenus;
  final String? photoUrl;
  final int? userId;
  final Function(String?) navigateToPage;
  final VoidCallback refreshPhoto;

  const SuperAdminDashboardContent({
    super.key,
    required this.menus,
    required this.isLoadingMenus,
    required this.photoUrl,
    required this.userId,
    required this.navigateToPage,
    required this.refreshPhoto,
  });

  @override
  State<SuperAdminDashboardContent> createState() =>
      _SuperAdminDashboardContentState();
}

class _SuperAdminDashboardContentState
    extends State<SuperAdminDashboardContent> {
  int userCount = 0;
  int ticketCount = 0;
  int schoolCount = 0;
  List users = [];
  List tickets = [];
  List schools = [];
  bool isLoading = true;
  Map<String, int> roleCounts = {};
  Map<String, int> ticketStatusCounts = {};

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      final results = await Future.wait([
        ApiService.getUsers(),
        ApiService.getAllTickets(),
        ApiService.getSchools(),
      ]);

      final fetchedUsers = results[0];
      final fetchedTickets = results[1];
      final fetchedSchools = results[2];

      setState(() {
        users = fetchedUsers;
        tickets = fetchedTickets;
        schools = fetchedSchools;

        userCount = users.length;
        ticketCount = tickets.length;
        schoolCount = schools.length;
        roleCounts = _buildRoleCounts(users);
        ticketStatusCounts = _buildTicketStatusCounts(tickets);
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Dashboard load error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Map<String, int> _buildRoleCounts(List users) {
    final Map<String, int> counts = {};
    for (final user in users) {
      final key = (user['userType'] ?? 'Other').toString();
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> _buildTicketStatusCounts(List tickets) {
    final Map<String, int> counts = {};
    for (final ticket in tickets) {
      final rawStatus = (ticket['status'] ?? 'Unknown').toString();
      final label = _normalizeTicketStatus(rawStatus);
      counts[label] = (counts[label] ?? 0) + 1;
    }
    return counts;
  }

  String _normalizeTicketStatus(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('open')) return 'Open';
    if (lower.contains('progress')) return 'In Progress';
    if (lower.contains('resolve')) return 'Resolved';
    if (lower.contains('closed')) return 'Closed';
    return '${status[0].toUpperCase()}${status.substring(1)}';
  }

  List<double> get _trendValues {
    if (users.isEmpty && tickets.isEmpty) return [1, 2, 1.5, 2.5, 2.2, 3, 2.8];
    final values = <double>[];
    final base = (userCount + ticketCount) / 20.0;
    for (var i = 0; i < 7; i++) {
      values.add(base * (1.0 + (i % 3) * 0.4));
    }
    return values;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final width = MediaQuery.of(context).size.width;
    final cardWidth = width > 900 ? (width - 80) / 2 : width;
    final tileWidth = width > 760 ? (width - 48) / 2 : width;
    final actionWidth = width > 760 ? (width - 48) / 2 : width;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
Column(
  children: [

    Row(
      children: [
        Expanded(
          child: _MetricCard(
            title: 'Users',
            value: userCount.toString(),
            subtext: 'Total active users',
            color: const Color(0xFF6C63FF),
            icon: Icons.person,
            onTap: () => _openUserManagement(context),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _MetricCard(
            title: 'Sessions',
            value: '312',
            subtext: 'Monthly sessions',
            color: const Color(0xFF00C9A7),
            icon: Icons.insights,
            onTap: null,
          ),
        ),
      ],
    ),

    const SizedBox(height: 12),

    Row(
      children: [
        Expanded(
          child: _MetricCard(
            title: 'Schools',
            value: schoolCount.toString(),
            subtext: 'Connected schools',
            color: const Color(0xFFFF8A65),
            icon: Icons.school,
            onTap: () {},
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _MetricCard(
            title: 'Tickets',
            value: ticketCount.toString(),
            subtext: 'Active support tickets',
            color: const Color(0xFFFFC107),
            icon: Icons.support_agent,
            onTap: () => _openTicketsPage(context),
          ),
        ),
      ],
    ),
  ],
),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: cardWidth,
                child: _OverviewAnalyticsCard(
                  values: _trendValues,
                  userCount: userCount,
                  ticketCount: ticketCount,
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: _RoleBreakdownCard(
                  roleCounts: roleCounts,
                  totalUsers: userCount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Quick Actions'),
          const SizedBox(height: 12),
Column(
  children: [

    Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.person_add,
            label: 'Add User',
            color: const Color(0xFF6C63FF),
            onTap: () => _openAddUser(context),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _ActionCard(
            icon: Icons.school,
            label: 'Add School',
            color: const Color(0xFF00C9A7),
            onTap: () {},
          ),
        ),
      ],
    ),

    const SizedBox(height: 12),

    Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.receipt_long,
            label: 'View Tickets',
            color: const Color(0xFFFF8A65),
            onTap: () => _openTicketsPage(context),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _ActionCard(
            icon: Icons.pie_chart,
            label: 'View Reports',
            color: const Color(0xFFFFC107),
            onTap: () {},
          ),
        ),
      ],
    ),
  ],
),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: cardWidth,
                child: _RecentTicketsCard(
                  tickets: tickets,
                  statusCounts: ticketStatusCounts,
                  onViewAll: () => _openTicketsPage(context),
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: _SystemStatusCard(),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _openUserManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserManagementPage(
          menus: widget.menus,
          isLoadingMenus: widget.isLoadingMenus,
          photoUrl: widget.photoUrl,
          userId: widget.userId,
          navigateToPage: widget.navigateToPage,
          refreshPhoto: widget.refreshPhoto,
        ),
      ),
    );
  }

  void _openTicketsPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketsPage(
          menus: widget.menus,
          isLoadingMenus: widget.isLoadingMenus,
          photoUrl: widget.photoUrl,
          userId: widget.userId,
          navigateToPage: widget.navigateToPage,
          refreshPhoto: widget.refreshPhoto,
        ),
      ),
    );
  }

  void _openAddUser(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddUserPage(
          menus: widget.menus,
          isLoadingMenus: widget.isLoadingMenus,
          photoUrl: widget.photoUrl,
          userId: widget.userId,
          navigateToPage: widget.navigateToPage,
          refreshPhoto: widget.refreshPhoto,
        ),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF00C9A7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Welcome back,',
              style: TextStyle(color: Colors.white70, fontSize: 16)),
          SizedBox(height: 8),
          Text('Super Admin Dashboard',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              )),
          SizedBox(height: 12),
          Text(
            'Your analytics, tickets, users and schools in one place.',
            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
          ),
        ],
      ),
    );
  }
}

//////////////////// METRIC CARD ////////////////////

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtext;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtext,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: color.withOpacity(0.16),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(height: 20),
                Text(title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    )),
                const SizedBox(height: 10),
                Text(value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    )),
                const SizedBox(height: 8),
                Text(subtext,
                    style: const TextStyle(fontSize: 13, color: Colors.black45)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////// ANALYTICS CARD ////////////////////

class _OverviewAnalyticsCard extends StatelessWidget {
  final List<double> values;
  final int userCount;
  final int ticketCount;

  const _OverviewAnalyticsCard({
    required this.values,
    required this.userCount,
    required this.ticketCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Overview Analytics',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('This Month',
                      style: TextStyle(fontSize: 13, color: Colors.black54)),
                )
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 180,
              child: _DashboardLineChart(values: values),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MetricInfoDot(
                  label: 'Users',
                  value: '$userCount',
                  color: const Color(0xFF6C63FF),
                ),
                _MetricInfoDot(
                  label: 'Tickets',
                  value: '$ticketCount',
                  color: const Color(0xFF00C9A7),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardLineChart extends StatelessWidget {
  final List<double> values;

  const _DashboardLineChart({required this.values});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LineChartPainter(values),
      child: Container(),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;

  _LineChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6C63FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.18)
      ..strokeWidth = 1;

    for (var i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;

    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final verticalRange = (maxValue - minValue).clamp(1.0, double.infinity);
    final pointGap = size.width / (values.length - 1);

    final path = Path();
    for (var index = 0; index < values.length; index++) {
      final x = pointGap * index;
      final y =
          size.height - ((values[index] - minValue) / verticalRange) * size.height;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = const Color(0xFF00C9A7);
    for (var index = 0; index < values.length; index++) {
      final x = pointGap * index;
      final y =
          size.height - ((values[index] - minValue) / verticalRange) * size.height;
      canvas.drawCircle(Offset(x, y), 5, dotPaint);
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MetricInfoDot extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricInfoDot({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ],
    );
  }
}

//////////////////// ROLE BREAKDOWN ////////////////////

class _RoleBreakdownCard extends StatelessWidget {
  final Map<String, int> roleCounts;
  final int totalUsers;

  const _RoleBreakdownCard({
    required this.roleCounts,
    required this.totalUsers,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = roleCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Users by Role',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$totalUsers Total',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          )),
                      const SizedBox(height: 8),
                      const Text('Breakdown across available roles',
                          style: TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [
                        Color(0xFF6C63FF),
                        Color(0xFF00C9A7),
                        Color(0xFFFF8A65),
                        Color(0xFFFFC107),
                      ],
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 18),
            ...sorted.take(4).map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorForIndex(sorted.indexOf(entry)),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Text('${entry.value}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorForIndex(int index) {
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFF00C9A7),
      const Color(0xFFFF8A65),
      const Color(0xFFFFC107),
    ];
    return colors[index % colors.length];
  }
}

//////////////// ACTION CARD ////////////////
 
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: Column(
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  radius: 22,
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(height: 14),
                Text(label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////// RECENT TICKETS ////////////////////

class _RecentTicketsCard extends StatelessWidget {
  final List<dynamic> tickets;
  final Map<String, int> statusCounts;
  final VoidCallback onViewAll;

  const _RecentTicketsCard({
    required this.tickets,
    required this.statusCounts,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final recent = tickets.take(4).toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Tickets',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            ...recent.map((ticket) {
              final status = ticketStatusLabel(ticket['status'] ?? 'Unknown');
              final subject = ticket['subject'] ?? 'Ticket update';
              final requester = ticket['createdBy'] ?? 'User';
              final id = ticket['ticketId'] ?? ticket['id'] ?? '-';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.blue.shade50,
                      child: Text(
                        subject.toString().characters.first.toUpperCase(),
                        style: const TextStyle(color: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(subject,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('#TK-$id • $requester',
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 12)),
                        ],
                      ),
                    ),
                    _StatusChip(status: status),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            const Text('Status summary',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontSize: 14)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: statusCounts.entries.map((entry) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _statusColor(entry.key).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${entry.key}: ${entry.value}',
                    style: TextStyle(
                      color: _statusColor(entry.key),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.blue.shade50,
                  foregroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('View all tickets'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String ticketStatusLabel(dynamic raw) {
    final value = raw.toString();
    final lower = value.toLowerCase();
    if (lower.contains('open')) return 'Open';
    if (lower.contains('progress')) return 'In Progress';
    if (lower.contains('resolve')) return 'Resolved';
    if (lower.contains('closed')) return 'Closed';
    return value;
  }

  Color _statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('open')) return Colors.red;
    if (lower.contains('progress') || lower.contains('in progress')) return Colors.amber;
    if (lower.contains('resolve') || lower.contains('resolved')) return Colors.green;
    if (lower.contains('closed')) return Colors.grey;
    return Colors.blue;
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Color _statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('open')) return Colors.red;
    if (lower.contains('progress')) return Colors.amber;
    if (lower.contains('resolve') || lower.contains('resolved')) return Colors.green;
    if (lower.contains('closed')) return Colors.grey;
    return Colors.blue;
  }
}

//////////////////// SYSTEM STATUS ////////////////////

class _SystemStatusCard extends StatelessWidget {
  const _SystemStatusCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('System Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            _StatusRow(label: 'Server', status: 'Healthy', color: const Color(0xFF00C9A7)),
            _StatusRow(label: 'Database', status: 'Connected', color: const Color(0xFF00C9A7)),
            _StatusRow(label: 'API Services', status: 'Stable', color: const Color(0xFF00C9A7)),
            _StatusRow(label: 'Storage', status: '68% Used', color: const Color(0xFFFFC107)),
            const SizedBox(height: 18),
            const Text('Backup', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Last backup: 2h ago', style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String status;
  final Color color;

  const _StatusRow({
    required this.label,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(status,
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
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
