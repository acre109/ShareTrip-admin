import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../analytics/reports_analytics_page.dart';
import '../auth/admin_login_page.dart';
import '../complaints/complaints_safety_reports_page.dart';
import '../dashboard/admin_dashboard_page.dart';
import '../notifications/notifications_announcements_page.dart';
import '../ratings/ratings_feedback_page.dart';
import '../rides/ride_management_page.dart';
import '../routes/route_fare_page.dart';
import '../settings/admin_settings_page.dart';
import '../users/admin_user_management_page.dart';
import '../verification/driver_verification_page.dart';

const _navPurple = Color(0xFF6935DC);
const _navNavy = Color(0xFF101027);
const _navBackground = Color(0xFFF6F5FA);

class AdminNavigationShell extends StatefulWidget {
  const AdminNavigationShell({super.key});

  @override
  State<AdminNavigationShell> createState() => _AdminNavigationShellState();
}

class _AdminNavigationShellState extends State<AdminNavigationShell> {
  int _selectedIndex = 0;
  bool _loggingOut = false;

  final List<_AdminDestination> _destinations = const [
    _AdminDestination('Dashboard', Icons.dashboard_outlined),
    _AdminDestination('User Management', Icons.people_outline_rounded),
    _AdminDestination('Driver Verification', Icons.verified_user_outlined),
    _AdminDestination('Ride Management', Icons.route_outlined),
    _AdminDestination('Routes & Fares', Icons.map_outlined),
    _AdminDestination('Ratings & Feedback', Icons.star_outline_rounded),
    _AdminDestination('Safety Reports', Icons.health_and_safety_outlined),
    _AdminDestination('Notifications', Icons.notifications_none_rounded),
    _AdminDestination('Reports & Analytics', Icons.analytics_outlined),
    _AdminDestination('Settings', Icons.settings_outlined),
  ];

  late final List<Widget> _pages = [
    const AdminDashboardPage(),
    const AdminUserManagementPage(),
    const DriverVerificationPage(),
    const RideManagementPage(),
    const RouteFarePage(),
    const RatingsFeedbackPage(),
    const ComplaintsSafetyReportsPage(),
    const NotificationsAnnouncementsPage(),
    const ReportsAnalyticsPage(),
    const AdminSettingsPage(),
  ];

  Future<void> _logout() async {
    if (_loggingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Are you sure you want to sign out of ShareTrip Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loggingOut = true);
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const AdminWelcomePage()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to sign out: $error')),
      );
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  void _selectPage(int index) {
    if (index < 0 || index >= _pages.length) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 900;
    final email = Supabase.instance.client.auth.currentUser?.email ?? 'Admin account';

    return WillPopScope(
      onWillPop: () async {
        if (_selectedIndex != 0) _selectPage(0);
        return false;
      },
      child: Scaffold(
        backgroundColor: _navBackground,
        body: SafeArea(
          child: Row(
            children: [
              _buildSidebar(compact: compact, email: email),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _pages,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar({required bool compact, required String email}) {
    final sidebarWidth = compact ? 76.0 : 252.0;
    return Container(
      width: sidebarWidth,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFEAE8F1))),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 18, vertical: 20),
            child: compact
                ? const Icon(Icons.route_rounded, color: _navPurple, size: 30)
                : Row(
                    children: const [
                      Icon(Icons.route_rounded, color: _navPurple, size: 27),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'ShareTrip Admin',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _navNavy, fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
          ),
          const Divider(height: 1, color: Color(0xFFEAE8F1)),
          if (!compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MAIN MENU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF9996AA))),
                  const SizedBox(height: 5),
                  Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF77758A))),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 10),
              itemCount: _destinations.length,
              itemBuilder: (context, index) {
                final destination = _destinations[index];
                final selected = _selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Tooltip(
                    message: compact ? destination.label : '',
                    child: Material(
                      color: selected ? const Color(0xFFF0EAFE) : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => _selectPage(index),
                        child: Container(
                          height: 45,
                          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
                          alignment: compact ? Alignment.center : Alignment.centerLeft,
                          child: Row(
                            mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                            children: [
                              Icon(destination.icon, size: 20, color: selected ? _navPurple : const Color(0xFF77758A)),
                              if (!compact) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    destination.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? _navPurple : _navNavy),
                                  ),
                                ),
                                if (selected) const Icon(Icons.chevron_right_rounded, size: 17, color: _navPurple),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEAE8F1)),
          Padding(
            padding: EdgeInsets.fromLTRB(compact ? 8 : 12, 10, compact ? 8 : 12, 14),
            child: Tooltip(
              message: 'Sign Out',
              child: Material(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(11),
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: _loggingOut ? null : _logout,
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                      children: [
                        const SizedBox(width: 13),
                        Icon(_loggingOut ? Icons.hourglass_top_rounded : Icons.logout_rounded, color: Colors.redAccent, size: 19),
                        if (!compact) ...[
                          const SizedBox(width: 11),
                          const Text('Sign Out', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                        if (!compact) const Spacer(),
                        if (!compact) const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDestination {
  final String label;
  final IconData icon;
  const _AdminDestination(this.label, this.icon);
}
