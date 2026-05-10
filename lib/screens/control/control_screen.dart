import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../models/aerator_model.dart';
import '../../widgets/aerator_icon.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_counter.dart';
import './device_history_screen.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, p, _) {
      final isDark = p.darkMode;
      return SafeArea(
        child: Column(
          children: [
            _buildHeader(context, p),
            const SizedBox(height: 12),
            _buildQuickActions(p),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                itemCount: p.relays.length,
                itemBuilder: (context, i) {
                  final relay = p.relays[i];
                  return GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRelayHeader(i, relay, isDark),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: relay.devices
                                .map((device) => _DeviceCard(
                                      device: device,
                                      onToggle: () => p.toggleRelay(device.id),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRelayHeader(int i, RelayZone relay, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity( 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.settings_input_component_rounded,
                color: AppColors.cyan, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(relay.name,
                    style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getTextPrimary(isDark))),
                Text('${relay.devices.length} Active Devices',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: AppColors.getTextMuted(isDark))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity( 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('ZONE ${i + 1}',
                style: GoogleFonts.outfit(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cyan,
                    letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Aerator Control',
              style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          const SizedBox(height: 4),
          Row(children: [
            Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.green.withOpacity( 0.5),
                          blurRadius: 4)
                    ])),
            const SizedBox(width: 12),
            Text('${p.onlineCount} Online · ${p.totalDevices} Total',
                style: GoogleFonts.outfit(
                    fontSize: 13, color: AppColors.getTextMuted(isDark))),
          ]),
        ]),
      ]),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildQuickActions(AppProvider p) {
    final isDark = p.darkMode;
    final allOn = p.workingCount == p.totalDevices && p.totalDevices > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        margin: EdgeInsets.zero,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (allOn ? AppColors.green : AppColors.red)
                    .withOpacity( 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.power_settings_new_rounded,
                  color: allOn ? AppColors.green : AppColors.red, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Master Control',
                      style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(isDark))),
                  const SizedBox(height: 2),
                  Text(
                      allOn
                          ? 'All Systems Running'
                          : 'Systems Offline / Partial',
                      style: GoogleFonts.outfit(
                          fontSize: 12, color: AppColors.getTextMuted(isDark))),
                ],
              ),
            ),
            _AnimatedToggle(
              value: allOn,
              onChanged: (val) => p.setAllDevices(val),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: 100.ms)
        .slideY(begin: -0.05, end: 0);
  }
}

class _DeviceCard extends StatefulWidget {
  final AeratorDevice device;
  final VoidCallback onToggle;
  const _DeviceCard({required this.device, required this.onToggle});

  @override
  State<_DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<_DeviceCard> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    final p = context.watch<AppProvider>();
    final isDark = p.darkMode;
    final statusColor = d.hasFault
        ? AppColors.orange
        : d.isOn
            ? AppColors.green
            : AppColors.getTextMuted(isDark);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.getSurface(isDark).withOpacity( 0.3)
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: d.isOn
              ? AppColors.green.withOpacity( 0.25)
              : AppColors.getGlassBorder(isDark).withOpacity( 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: d.isOn
                ? AppColors.green.withOpacity( 0.05)
                : Colors.black.withOpacity( isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onToggle,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(children: [
              AeratorIcon(
                  isOn: d.isOn, color: statusColor, size: 24, padding: 10),
              const SizedBox(width: 16),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(d.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getTextPrimary(isDark))),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text(d.id,
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: AppColors.getTextMuted(isDark))),
                      const SizedBox(width: 8),
                      Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                              color: AppColors.getTextMuted(isDark)
                                  .withOpacity( 0.4),
                              shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Text(d.zone,
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: AppColors.cyan,
                              fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity( 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: statusColor.withOpacity( 0.1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text(
                                d.hasFault
                                    ? 'FAULT'
                                    : d.isOn
                                        ? 'RUNNING'
                                        : 'STOPPED',
                                style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: statusColor,
                                    letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                        if (d.isOn) _PerfectCurrentDisplay(value: d.currentAmps),
                      ],
                    ),
                  ])),
              SizedBox(
                width: 54,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _AnimatedToggle(
                          value: d.isOn, onChanged: (_) => widget.onToggle()),
                      const SizedBox(height: 12),
                      IconButton(
                        onPressed: () => _showDeviceOptions(context, d, p),
                        icon: Icon(Icons.more_horiz_rounded,
                            color: AppColors.getTextMuted(isDark), size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        visualDensity: VisualDensity.compact,
                      ),
                    ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _showDeviceOptions(
      BuildContext context, AeratorDevice d, AppProvider p) {
    final isDark = p.darkMode;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.getBackground(isDark),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border:
              Border.all(color: AppColors.getGlassBorder(isDark), width: 1.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(d.name,
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          const SizedBox(height: 24),
          _optionTile(context, Icons.tune_rounded, 'Calibrate Device',
              'Adjust sensors and current limits', () {
            Navigator.pop(context);
            _showCalibrationProgress(context, d, p);
          }),
          const SizedBox(height: 12),
          _optionTile(context, Icons.history_rounded, 'View History',
              'See 24h usage and fault logs', () {
            Navigator.pop(context);
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => DeviceHistoryScreen(device: d)));
          }),
          const SizedBox(height: 12),
          _optionTile(context, Icons.info_outline_rounded, 'Device Info',
              'Firmware version and network details', () {}),
        ]),
      ),
    );
  }

  void _showCalibrationProgress(
      BuildContext context, AeratorDevice d, AppProvider p) {
    final isDark = p.darkMode;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          backgroundColor: AppColors.getBackground(isDark),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Calibrating ${d.name}',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(isDark))),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 10),
            SizedBox(
              width: 100,
              height: 100,
              child: const CircularProgressIndicator(
                      color: AppColors.cyan, strokeWidth: 8)
                  .animate(onPlay: (c) => c.repeat())
                  .rotate(duration: 2.seconds),
            ),
            const SizedBox(height: 24),
            Text('Analyzing phase currents...',
                style: GoogleFonts.outfit(
                    fontSize: 14, color: AppColors.getTextSecondary(isDark))),
            const SizedBox(height: 8),
            Text('Step 1 of 3',
                style: GoogleFonts.outfit(
                    fontSize: 11, color: AppColors.getTextMuted(isDark))),
          ]),
        );
      }),
    );

    // Simulate calibration
    Future.delayed(const Duration(seconds: 3), () {
      if (context.mounted) {
        p.calibrateDevice(d.id);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Calibration successful for ${d.name}',
                style: GoogleFonts.outfit(color: Colors.white)),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    });
  }

  Widget _optionTile(BuildContext context, IconData icon, String title,
      String sub, VoidCallback onTap) {
    final isDark = context.read<AppProvider>().darkMode;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.getGlassBg(isDark),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.getGlassBorder(isDark)),
        ),
        child: Row(children: [
          Icon(icon, color: AppColors.cyan, size: 24),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getTextPrimary(isDark))),
                Text(sub,
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: AppColors.getTextMuted(isDark))),
              ])),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.getTextMuted(isDark)),
        ]),
      ),
    );
  }
}

class _PerfectCurrentDisplay extends StatelessWidget {
  final double value;
  const _PerfectCurrentDisplay({required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().darkMode;
    final Color color =
        value < 9.0 ? AppColors.red : AppColors.getTextSecondary(isDark);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedCounter(
          value: value.toInt(),
          style: GoogleFonts.outfit(
              fontSize: 13, fontWeight: FontWeight.w700, color: color),
        ),
        Text(
          '.${(value % 1 * 10).toInt()}A',
          style: GoogleFonts.outfit(
              fontSize: 13, fontWeight: FontWeight.w700, color: color),
        ),
      ]
          .animate(onPlay: (c) => c.repeat())
          .shimmer(
              duration: 2.seconds,
              color: color.withOpacity(0.3),
              stops: [0.4, 0.5, 0.6])
          .shake(duration: 1.seconds, hz: 0.5, offset: const Offset(0.01, 0)),
    );
  }
}

class _AnimatedToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _AnimatedToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        width: 54,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: value
              ? AppColors.green.withOpacity(0.2)
              : Colors.grey.withOpacity(0.1),
          border: Border.all(
            color: value
                ? AppColors.green.withOpacity(0.5)
                : Colors.grey.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                      color: AppColors.green.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 1)
                ]
              : [],
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? AppColors.green : Colors.grey[400],
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.power_settings_new_rounded,
                    size: 14,
                    color: value ? Colors.white : Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
