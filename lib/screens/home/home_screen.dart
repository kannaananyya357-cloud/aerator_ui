import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../control/control_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTap(int index) {
    context.read<AppProvider>().setTab(index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      final isDark = provider.darkMode;
      return Scaffold(
        backgroundColor: AppColors.getBackground(isDark),
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: const [DashboardScreen(), ControlScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: _buildBottomNav(provider),
      );
    });
  }

  Widget _buildBottomNav(AppProvider p) {
    final isDark = p.darkMode;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.navBg : Colors.white,
        border: Border(
            top: BorderSide(color: AppColors.getGlassBorder(isDark), width: 1)),
        boxShadow: [
          BoxShadow(
              color: isDark
                  ? AppColors.cyan.withOpacity(0.05)
                  : Colors.blueGrey.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5))
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.dashboard_rounded, 'Dashboard', p),
              _navItem(1, Icons.power_settings_new_rounded, 'Control', p),
              _navItem(2, Icons.person_rounded, 'Profile', p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, AppProvider p) {
    final isActive = p.currentTab == index;
    final isDark = p.darkMode;
    return GestureDetector(
      onTap: () => _onTabTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding:
            EdgeInsets.symmetric(horizontal: isActive ? 20 : 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.cyan.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive
              ? [
                  BoxShadow(
                      color: AppColors.cyan.withOpacity(0.2),
                      blurRadius: 12)
                ]
              : [],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: isActive ? 26 : 22,
              color:
                  isActive ? AppColors.cyan : AppColors.getTextMuted(isDark)),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.cyan : AppColors.getTextMuted(isDark),
              fontFamily: GoogleFonts.outfit().fontFamily,
            ),
            child: Text(label),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isActive ? 16 : 0,
            height: 2.5,
            decoration: BoxDecoration(
              color: isActive ? AppColors.cyan : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                          color: AppColors.cyan.withOpacity(0.6),
                          blurRadius: 6)
                    ]
                  : [],
            ),
          ),
        ]),
      ),
    );
  }
}
