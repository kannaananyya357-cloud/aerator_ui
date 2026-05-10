import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/aerator_model.dart';
import '../../widgets/sparkline_chart.dart';

class DeviceHistoryScreen extends StatelessWidget {
  final AeratorDevice device;
  const DeviceHistoryScreen({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.getBackground(isDark),
      body: SafeArea(
        child: Column(children: [
          _header(context, isDark),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _statsRow(isDark),
                const SizedBox(height: 24),
                _chartCard(isDark),
                const SizedBox(height: 24),
                _logsSection(isDark),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _header(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.getTextPrimary(isDark), size: 20),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(device.name,
              style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          Text('Usage History · 24h',
              style: GoogleFonts.outfit(
                  fontSize: 12, color: AppColors.getTextMuted(isDark))),
        ]),
      ]),
    );
  }

  Widget _statsRow(bool isDark) {
    return Row(children: [
      _statItem('Avg Amps', '12.4A', AppColors.cyan, isDark),
      const SizedBox(width: 12),
      _statItem('Runtime', '18.5h', AppColors.green, isDark),
      const SizedBox(width: 12),
      _statItem('Faults', '0', AppColors.red, isDark),
    ]);
  }

  Widget _statItem(String label, String val, Color c, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.getSurface(isDark),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.getGlassBorder(isDark)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 11, color: AppColors.getTextMuted(isDark))),
          const SizedBox(height: 4),
          Text(val,
              style: GoogleFonts.outfit(
                  fontSize: 18, fontWeight: FontWeight.w700, color: c)),
        ]),
      ),
    );
  }

  Widget _chartCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.getSurface(isDark),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.getGlassBorder(isDark)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Current Consumption',
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          Text('Max: 20A',
              style: GoogleFonts.outfit(
                  fontSize: 11, color: AppColors.getTextMuted(isDark))),
        ]),
        const SizedBox(height: 32),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: SparklineChart(
              data: device.history,
              color: AppColors.cyan,
              width: 300,
              height: 120),
        ),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('00:00',
              style: GoogleFonts.outfit(
                  fontSize: 10, color: AppColors.getTextMuted(isDark))),
          Text('12:00',
              style: GoogleFonts.outfit(
                  fontSize: 10, color: AppColors.getTextMuted(isDark))),
          Text('23:59',
              style: GoogleFonts.outfit(
                  fontSize: 10, color: AppColors.getTextMuted(isDark))),
        ]),
      ]),
    );
  }

  Widget _logsSection(bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Recent Activity',
          style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(isDark))),
      const SizedBox(height: 16),
      _logRow('Calibration Completed', 'Manual calibration successful',
          '3h ago', AppColors.cyan, isDark),
      _logRow('Device Started', 'Remote command by Engineer', '8h ago',
          AppColors.green, isDark),
      _logRow('Scheduled Stop', 'Timer reached 100%', '14h ago',
          AppColors.orange, isDark),
    ]);
  }

  Widget _logRow(String title, String sub, String time, Color c, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.getSurface(isDark),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.getGlassBorder(isDark)),
        ),
        child: Row(children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getTextPrimary(isDark))),
                Text(sub,
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: AppColors.getTextMuted(isDark))),
              ])),
          Text(time,
              style: GoogleFonts.outfit(
                  fontSize: 10, color: AppColors.getTextMuted(isDark))),
        ]),
      ),
    );
  }
}
