import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _idController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.getBackground(isDark),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                        colors: [AppColors.cyan, AppColors.blue]),
                  ),
                  child: const Icon(Icons.waves_rounded,
                      color: Colors.white, size: 32),
                )
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.easeOutBack)
                    .rotate(duration: 600.ms),
                const SizedBox(height: 32),
                Text('Register Your\nAerator System',
                    style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.getTextPrimary(isDark),
                        height: 1.1)),
                const SizedBox(height: 12),
                Text(
                    'Enter your device ID to start monitoring and controlling your smart synergies system.',
                    style: GoogleFonts.outfit(
                        fontSize: 15, color: AppColors.getTextMuted(isDark))),
                const SizedBox(height: 40),
                _inputField('Device ID', 'e.g. AER-101', _idController,
                    Icons.qr_code_scanner_rounded, isDark),
                const SizedBox(height: 20),
                _inputField('Admin Email', 'owner@example.com', _emailController,
                    Icons.alternate_email_rounded, isDark),
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: () => context.read<AppProvider>().completeOnboarding(),
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.cyan, AppColors.blue]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.cyan.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: Center(
                        child: Text('Register Device',
                            style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white))),
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 40),
              ]),
        ),
      ),
    );
  }

  Widget _inputField(String label, String hint, TextEditingController ctrl,
      IconData icon, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.getTextMuted(isDark))),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.getSurface(isDark) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.getGlassBorder(isDark)),
        ),
        child: TextField(
          controller: ctrl,
          style: GoogleFonts.outfit(color: AppColors.getTextPrimary(isDark)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.outfit(
                color: AppColors.getTextMuted(isDark), fontSize: 14),
            icon: Icon(icon, color: AppColors.cyan, size: 20),
            border: InputBorder.none,
          ),
        ),
      ),
    ]);
  }
}
