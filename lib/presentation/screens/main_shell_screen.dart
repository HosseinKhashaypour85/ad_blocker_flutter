import 'package:flutter/material.dart';
import '../../core/storage/preferences_service.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/app_header.dart';
import 'blocklist/blocklist_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'report/report_screen.dart';
import 'settings/settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  final PreferencesService prefs;

  const MainShellScreen({super.key, required this.prefs});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'پیشخوان هوشمند پیام‌بان',
    'فهرست مسدودها و قوانین',
    'گزارش فرستنده مشکوک',
    'تنظیمات اپلیکیشن پیام‌بان',
  ];

  void _onSelectTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateTab: _onSelectTab),
      const BlocklistScreen(),
      const ReportScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppHeader(title: _titles[_currentIndex]),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.secondary),
            label: 'داشبورد',
          ),
          NavigationDestination(
            icon: Icon(Icons.block_outlined),
            selectedIcon: Icon(Icons.block, color: AppColors.secondary),
            label: 'لیست مسدودها',
          ),
          NavigationDestination(
            icon: Icon(Icons.report_problem_outlined),
            selectedIcon: Icon(Icons.report, color: AppColors.secondary),
            label: 'ثبت گزارش',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppColors.secondary),
            label: 'تنظیمات',
          ),
        ],
      ),
    );
  }
}
