import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/financial_tracking_screen.dart';
import '../providers/navigation_provider.dart';
import '../providers/auth_provider.dart';
import 'theme.dart';

import '../providers/telemetry_provider.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    // Initialize telemetry and trace app launch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final telemetry = ref.read(telemetryServiceProvider);
      telemetry.traceAction('app_launch', () async {
        // Simulating some startup work or just recording the event
        await Future.delayed(const Duration(milliseconds: 100));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'Smoke-Free Health',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: authState.isAuthenticated ? const MainShell() : const LoginScreen(),
    );
  }
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static void navigateToTab(BuildContext context, WidgetRef ref, int index) {
    ref.read(bottomNavIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    final pages = const [
      HomeScreen(),
      InsightsScreen(),
      FinancialTrackingScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(230),
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(context, ref, Icons.grid_view, 'Home', 0),
                _buildNavItem(context, ref, Icons.insights, 'Insights', 1),
                _buildNavItem(context, ref, Icons.savings, 'Financial', 2),
                _buildNavItem(context, ref, Icons.person, 'Profile', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    WidgetRef ref,
    IconData icon,
    String label,
    int index,
  ) {
    final isSelected = ref.watch(bottomNavIndexProvider) == index;
    return GestureDetector(
      onTap: () => ref.read(bottomNavIndexProvider.notifier).state = index,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? AppTheme.primaryDark : Colors.grey.shade400,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppTheme.primaryDark : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
