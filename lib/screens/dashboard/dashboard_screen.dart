import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animations/animations.dart';
import 'dart:async';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_counter.dart';
import '../../widgets/aerator_icon.dart';
import '../../models/aerator_model.dart';
import '../home/notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  final PageController _pageCtrl = PageController(viewportFraction: 0.88);
  Timer? _slideshowTimer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);

    _slideshowTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageCtrl.hasClients) {
        _currentPage = (_currentPage + 1) % 3; // 3 relays
        _pageCtrl.animateToPage(_currentPage,
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeInOutExpo);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _slideshowTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, p, _) {
      final isDark = p.darkMode;
      return Scaffold(
        backgroundColor: isDark ? AppColors.surface : const Color(0xFFF8FAFC),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _header(context, p),
              if (p.isAlarmActive) _stopAlarmBanner(p),
              const SizedBox(height: 16),
              _greeting(p),
              const SizedBox(height: 20),
              _systemOverview(p),
              const SizedBox(height: 24),
              _relaySection(context, p),
            ],
          ),
        ),
      );
    });
  }

  Widget _header(BuildContext context, AppProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        const Icon(Icons.menu_rounded, size: 28),
        const Spacer(),
        _notifBtn(context, p),
      ]),
    );
  }

  Widget _notifBtn(BuildContext context, AppProvider p) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      closedColor: Colors.transparent,
      openColor: AppColors.getBackground(p.darkMode),
      closedBuilder: (context, openContainer) => IconButton(
        onPressed: openContainer,
        icon: Badge(
          label: Text(p.notifications.length.toString()),
          isLabelVisible: p.notifications.isNotEmpty,
          child: const Icon(Icons.notifications_none_rounded),
        ),
      ),
      openBuilder: (context, _) => const NotificationScreen(),
    );
  }

  Widget _greeting(AppProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Good Morning, ${p.userName.split(' ')[0]} 👋',
            style: GoogleFonts.outfit(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.getTextPrimary(p.darkMode))),
        const SizedBox(height: 4),
        Text('System running normally',
            style: GoogleFonts.outfit(
                fontSize: 15,
                color: AppColors.getTextMuted(p.darkMode),
                fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _systemOverview(AppProvider p) {
    final isDark = p.darkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.getSurface(true) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 30,
                offset: const Offset(0, 10))
          ],
        ),
        child: Column(children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cyan.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.hub_rounded, color: AppColors.cyan, size: 24),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('System Overview',
                  style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.getTextMuted(isDark))),
              Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(p.totalDevices.toString(),
                        style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppColors.getTextPrimary(isDark))),
                    const SizedBox(width: 8),
                    Text('Active Units',
                        style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.getTextMuted(isDark))),
                  ]),
            ]),
          ]),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(children: [
                  Text('${p.workingCount}/${p.totalDevices}',
                      style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green)),
                  Text('Working',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getTextMuted(isDark))),
                ]),
              ),
              Container(width: 1, height: 40, color: AppColors.cyan.withOpacity(0.15)),
              Expanded(
                child: Column(children: [
                  Text(p.faultCount.toString(),
                      style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.red)),
                  Text('Need Fix',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getTextMuted(isDark))),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _relaySection(BuildContext context, AppProvider p) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Text('Relay Zones Status',
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.getTextPrimary(p.darkMode))),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('LIVE',
                style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.cyan,
                    letterSpacing: 1)),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 260,
        child: PageView.builder(
          controller: _pageCtrl,
          itemCount: p.relays.length,
          itemBuilder: (context, index) {
            final relay = p.relays[index];
            return _buildRelayCard(context, relay, p);
          },
        ),
      ),
    ]);
  }

  Widget _buildRelayCard(BuildContext context, RelayZone relay, AppProvider p) {
    final isDark = p.darkMode;
    final hasFault = relay.hasFaultyDevice;
    final statusColor = hasFault ? AppColors.orange : AppColors.green;
    final statusText = hasFault ? 'Attention' : 'Healthy';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: OpenContainer(
        transitionType: ContainerTransitionType.fadeThrough,
        closedElevation: 0,
        closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        closedColor: Colors.transparent,
        openColor: AppColors.getBackground(isDark),
        closedBuilder: (context, openContainer) => GestureDetector(
          onTap: openContainer,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.getSurface(true) : Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 8))
              ],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.hub_outlined, color: AppColors.cyan, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(relay.name,
                        style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.getTextPrimary(isDark))),
                    Text('${relay.devices.length} Units Connected',
                        style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: AppColors.getTextMuted(isDark),
                            fontWeight: FontWeight.w500)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('LOAD',
                      style: GoogleFonts.outfit(
                          fontSize: 10,
                          color: AppColors.getTextMuted(isDark),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                  Text('${relay.totalCurrent.toStringAsFixed(1)}A',
                      style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: relay.totalCurrent < 8.0 ? AppColors.red : AppColors.cyan)),
                ]),
              ]),
              const Spacer(),
              // Phase Row
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _phaseItem('R-Phase', relay.phaseR, AppColors.red, isDark),
                _phaseItem('Y-Phase', relay.phaseY, AppColors.yellow, isDark),
                _phaseItem('B-Phase', relay.phaseB, AppColors.blue, isDark),
              ]),
              const Spacer(),
              // Bottom Row
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                    const SizedBox(width: 8),
                    Text(statusText,
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: statusColor)),
                  ]),
                ),
                const Spacer(),
                Text('Analyze',
                    style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cyan)),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: AppColors.cyan, size: 20),
              ]),
            ]),
          ),
        ),
        openBuilder: (context, _) => RelayDetailScreen(relay: relay),
      ),
    );
  }

  Widget _phaseItem(String label, double val, Color color, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.getTextMuted(isDark))),
      const SizedBox(height: 4),
      Text('${val.toStringAsFixed(1)}A',
          style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: val < 5.0 ? AppColors.red : AppColors.cyan)),
      // Nice animation below the looks (as requested)
      Container(
        margin: const EdgeInsets.only(top: 4),
        height: 2,
        width: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(1),
          color: color.withOpacity(0.1),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: (val / 15).clamp(0.1, 1.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1),
              color: color,
            ),
          ),
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds),
      ),
    ]);
  }

  Widget _stopAlarmBanner(AppProvider p) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.red.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
        ],
      ),
      child: Row(children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CRITICAL ALARM',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
            Text('Action Required Immediately',
                style: GoogleFonts.outfit(
                    color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500, fontSize: 11)),
          ]),
        ),
        ElevatedButton(
          onPressed: p.stopAlarm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.red,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: Text('STOP',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 13)),
        ),
      ]),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.2));
  }
}

class RelayDetailScreen extends StatelessWidget {
  final RelayZone relay;
  const RelayDetailScreen({required this.relay, super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().darkMode;
    return Scaffold(
      backgroundColor: isDark ? AppColors.surface : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surface : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.getTextPrimary(isDark)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${relay.name} Data Analysis',
            style: GoogleFonts.outfit(
                color: AppColors.getTextPrimary(isDark), fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _summaryCard(relay, isDark),
          const SizedBox(height: 24),
          Text('Connected Devices', 
            style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.getTextPrimary(isDark))),
          const SizedBox(height: 12),
          ...relay.devices.map((d) => _deviceRow(d, isDark)),
        ],
      ),
    );
  }

  Widget _summaryCard(RelayZone relay, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 8))
        ],
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _stat('Total Amps', '${relay.totalCurrent.toStringAsFixed(1)}A', AppColors.cyan),
          _stat('Efficiency', '94%', AppColors.green),
          _stat('Health', relay.hasFaultyDevice ? 'Error' : 'Good', relay.hasFaultyDevice ? AppColors.red : AppColors.green),
        ]),
      ]),
    );
  }

  Widget _stat(String l, String v, Color c) {
    return Column(children: [
      Text(l, style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(v, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: c)),
    ]);
  }

  Widget _deviceRow(AeratorDevice d, bool isDark) {
    final statusColor = d.hasFault ? AppColors.red : (d.isOn ? AppColors.green : Colors.grey);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cyan.withOpacity(0.05)),
      ),
      child: Row(children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(d.name, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.getTextPrimary(isDark)))),
        Text('${d.currentAmps.toStringAsFixed(1)}A', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.cyan)),
      ]),
    );
  }
}
