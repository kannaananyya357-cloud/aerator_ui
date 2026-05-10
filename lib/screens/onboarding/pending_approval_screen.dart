import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.getBackground(isDark),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Stack(alignment: Alignment.center, children: [
              const SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                    color: AppColors.cyan,
                    strokeWidth: 2,
                    backgroundColor: Colors.transparent),
              ),
              SizedBox(
                width: 100,
                height: 100,
                child: const CircularProgressIndicator(
                        color: AppColors.cyan, strokeWidth: 4)
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(duration: 2.seconds),
              ),
              const Icon(Icons.lock_clock_rounded,
                      color: AppColors.cyan, size: 40)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1.1, 1.1),
                      duration: 1.seconds),
            ]),
            const SizedBox(height: 48),
            Text('Waiting for Approval',
                style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getTextPrimary(isDark))),
            const SizedBox(height: 12),
            Text(
              'Your registration request has been sent to the administrator. You will be redirected automatically once approved.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  color: AppColors.getTextMuted(isDark),
                  height: 1.5),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 60),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.cyan.withOpacity(0.2)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const SizedBox(
                    width: 8,
                    height: 8,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.cyan)),
                const SizedBox(width: 12),
                Text('Checking status...',
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cyan)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
