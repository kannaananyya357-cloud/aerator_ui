import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, p, _) {
      final isDark = p.darkMode;
      return Scaffold(
        backgroundColor: AppColors.getBackground(isDark),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.getTextPrimary(isDark), size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('System Alerts',
              style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          actions: [
            TextButton(
              onPressed: p.clearNotifications,
              child: Text('Clear all',
                  style: GoogleFonts.outfit(
                      color: AppColors.cyan, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        body: p.notifications.isEmpty
            ? _buildEmptyState(isDark)
            : ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                itemCount: p.notifications.length,
                itemBuilder: (context, index) {
                  final n = p.notifications[index];
                  return GestureDetector(
                    onLongPress: () => _confirmDelete(context, p, index),
                    child: _buildNotificationCard(n, isDark),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: (index * 50).ms)
                      .slideY(begin: 0.05, end: 0);
                },
              ),
      );
    });
  }

  Widget _buildNotificationCard(Map<String, dynamic> n, bool isDark) {
    final type = n['type'] as String;
    final color = type == 'error'
        ? AppColors.red
        : type == 'warning'
            ? AppColors.orange
            : AppColors.cyan;
    final icon = type == 'error'
        ? Icons.error_outline_rounded
        : type == 'warning'
            ? Icons.warning_amber_rounded
            : Icons.info_outline_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.15), width: 1.2),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(n['title'],
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getTextPrimary(isDark))),
            Text(n['time'],
                style: GoogleFonts.outfit(
                    fontSize: 11, color: AppColors.getTextMuted(isDark))),
          ]),
          const SizedBox(height: 4),
          Text(n['body'],
              style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: AppColors.getTextSecondary(isDark),
                  height: 1.4)),
        ])),
      ]),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.notifications_off_outlined,
            size: 64,
            color: AppColors.getTextMuted(isDark).withOpacity(0.3)),
        const SizedBox(height: 16),
        Text('No new notifications',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextSecondary(isDark))),
        const SizedBox(height: 4),
        Text('We\'ll alert you when something happens',
            style: GoogleFonts.outfit(
                fontSize: 13, color: AppColors.getTextMuted(isDark))),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, AppProvider p, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.getSurface(p.darkMode),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Notification?',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                color: AppColors.getTextPrimary(p.darkMode))),
        content: Text('This alert will be permanently removed.',
            style: GoogleFonts.outfit(
                color: AppColors.getTextSecondary(p.darkMode))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.outfit(color: AppColors.getTextMuted(p.darkMode))),
          ),
          TextButton(
            onPressed: () {
              p.removeNotification(index);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification removed')),
              );
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
