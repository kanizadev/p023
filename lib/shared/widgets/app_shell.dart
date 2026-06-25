import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/features/analytics/presentation/analytics_screen.dart';
import 'package:p023/features/dashboard/presentation/dashboard_screen.dart';
import 'package:p023/features/meals/presentation/history_screen.dart';
import 'package:p023/features/profile/presentation/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _routes = ['/home', '/history', '/analytics', '/profile'];

  void _onTap(int index) {
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _routes.indexWhere((r) => location.startsWith(r));
    if (index >= 0 && index != _currentIndex) {
      _currentIndex = index;
    }

    return Scaffold(
      body: widget.child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/camera'),
        child: const Icon(Icons.camera_alt),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeShellPage extends StatelessWidget {
  const HomeShellPage({super.key});
  @override
  Widget build(BuildContext context) => const DashboardScreen();
}

class HistoryShellPage extends StatelessWidget {
  const HistoryShellPage({super.key});
  @override
  Widget build(BuildContext context) => const HistoryScreen();
}

class AnalyticsShellPage extends StatelessWidget {
  const AnalyticsShellPage({super.key});
  @override
  Widget build(BuildContext context) => const AnalyticsScreen();
}

class ProfileShellPage extends StatelessWidget {
  const ProfileShellPage({super.key});
  @override
  Widget build(BuildContext context) => const ProfileScreen();
}
