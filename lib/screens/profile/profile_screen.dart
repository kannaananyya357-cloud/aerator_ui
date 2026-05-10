import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aerator_icon.dart';
import '../../widgets/glass_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, p, _) {
      return SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            _profileHero(context, p)
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.05, end: 0),
            const SizedBox(height: 12),
            _sectionLabel(Icons.devices_rounded, 'Assigned Devices')
                .animate()
                .fadeIn(duration: 500.ms, delay: 150.ms),
            _assignedDevices(p)
                .animate()
                .fadeIn(duration: 500.ms, delay: 200.ms),
            const SizedBox(height: 12),
            _sectionLabel(Icons.share_rounded, 'Device Management')
                .animate()
                .fadeIn(duration: 500.ms, delay: 250.ms),
            _managementSection(context, p)
                .animate()
                .fadeIn(duration: 500.ms, delay: 300.ms),
            _sectionLabel(Icons.notifications_active_rounded,
                    'Alerts & Notifications')
                .animate()
                .fadeIn(duration: 500.ms, delay: 350.ms),
            _alertsSection(context, p)
                .animate()
                .fadeIn(duration: 500.ms, delay: 400.ms),
            _sectionLabel(Icons.settings_rounded, 'Settings')
                .animate()
                .fadeIn(duration: 500.ms, delay: 450.ms),
            _settingsSection(context, p)
                .animate()
                .fadeIn(duration: 500.ms, delay: 500.ms),
            const SizedBox(height: 12),
            _logoutBtn().animate().fadeIn(duration: 500.ms, delay: 600.ms),
          ],
        ),
      );
    });
  }

  Widget _profileHero(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.blue.withOpacity(0.25),
            AppColors.cyan.withOpacity(0.08)
          ],
        ),
        border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
              color: isDark
                  ? AppColors.blue.withOpacity(0.1)
                  : Colors.blueGrey.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(children: [
        Row(children: [
          Stack(children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [AppColors.cyan, AppColors.blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.cyan.withOpacity(0.3),
                      blurRadius: 16)
                ],
              ),
              child: Center(
                  child: Text(p.userName[0],
                      style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white))),
            ),
            Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.getBackground(isDark), width: 2.5),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.green.withOpacity(0.5),
                          blurRadius: 4)
                    ],
                  ),
                )),
          ]),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(p.userName,
                    style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getTextPrimary(isDark))),
                const SizedBox(height: 2),
                Text(p.userRole,
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(p.userEmail,
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: AppColors.getTextMuted(isDark))),
              ])),
          GestureDetector(
            onTap: () => _showEditProfileSheet(context, p),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cyan.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.cyan.withOpacity(0.3)),
              ),
              child: Text('Edit',
                  style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppColors.cyan,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: AppColors.getGlassBg(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.getGlassBorder(isDark))),
          child: Row(children: [
            _pStat(context, p.totalDevices.toString(), 'Devices'),
            _vDiv(isDark),
            _pStat(context, p.workingCount.toString(), 'Active'),
            _vDiv(isDark),
            _pStat(context, p.faultCount.toString(), 'Faulty'),
            _vDiv(isDark),
            _pStat(context, '99%', 'Uptime'),
          ]),
        ),
      ]),
    );
  }

  void _showEditProfileSheet(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    final nameController = TextEditingController(text: p.userName);
    final roleController = TextEditingController(text: p.userRole);
    final emailController = TextEditingController(text: p.userEmail);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        decoration: BoxDecoration(
          color: AppColors.getBackground(isDark),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border:
              Border.all(color: AppColors.getGlassBorder(isDark), width: 1.5),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Edit Profile',
                    style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getTextPrimary(isDark))),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded,
                        color: AppColors.getTextMuted(isDark))),
              ]),
              const SizedBox(height: 24),
              _inputField(context, 'Full Name', nameController,
                  Icons.person_outline_rounded),
              const SizedBox(height: 16),
              _inputField(context, 'Role & Zone', roleController,
                  Icons.work_outline_rounded),
              const SizedBox(height: 16),
              _inputField(context, 'Email Address', emailController,
                  Icons.alternate_email_rounded),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () {
                  p.updateProfile(nameController.text, roleController.text,
                      emailController.text);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Profile updated successfully',
                          style: GoogleFonts.outfit(color: Colors.white)),
                      backgroundColor: AppColors.green,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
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
                      child: Text('Save Changes',
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white))),
                ),
              ),
            ]),
      ),
    );
  }

  Widget _inputField(BuildContext context, String label,
      TextEditingController controller, IconData icon) {
    final p = context.read<AppProvider>();
    final isDark = p.darkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextMuted(isDark))),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
              color: AppColors.getGlassBg(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.getGlassBorder(isDark))),
          child: TextField(
            controller: controller,
            style: GoogleFonts.outfit(
                color: AppColors.getTextPrimary(isDark), fontSize: 15),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.cyan, size: 20),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pStat(BuildContext context, String v, String l) {
    final p = context.read<AppProvider>();
    final isDark = p.darkMode;
    return Expanded(
        child: Column(children: [
      Text(v,
          style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.getTextPrimary(isDark))),
      const SizedBox(height: 2),
      Text(l,
          style: GoogleFonts.outfit(
              fontSize: 11, color: AppColors.getTextMuted(isDark))),
    ]));
  }

  Widget _vDiv(bool isDark) =>
      Container(width: 1, height: 30, color: AppColors.getGlassBorder(isDark));

  Widget _sectionLabel(IconData icon, String label) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Row(children: [
          Icon(icon, color: AppColors.cyan, size: 16),
          const SizedBox(width: 8),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyan,
                  letterSpacing: 0.3)),
        ]),
      );

  Widget _assignedDevices(AppProvider p) {
    final isDark = p.darkMode;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.getSurface(isDark),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.getGlassBorder(isDark), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity( isDark ? 0.2 : 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(children: [
        Row(children: [
          const AeratorIcon(
              isOn: true,
              color: Colors.white,
              useSolidGradient: true,
              size: 24,
              padding: 12),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('${p.totalDevices} Devices Assigned',
                    style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getTextPrimary(isDark))),
                Text('Smart Synergies Ecosystem · Active',
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: AppColors.getTextMuted(isDark))),
              ])),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.getTextMuted(isDark).withOpacity( 0.5)),
        ]),
        const SizedBox(height: 20),
        Divider(height: 1, color: AppColors.getGlassBorder(isDark)),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _miniStat(
              p.workingCount.toString(), 'Working', AppColors.green, isDark),
          _miniStat(
              p.faultCount.toString(), 'Faulty', AppColors.orange, isDark),
          _miniStat(p.onlineCount.toString(), 'Online', AppColors.cyan, isDark),
        ]),
      ]),
    );
  }

  Widget _miniStat(String val, String label, Color c, bool isDark) {
    return Column(children: [
      Text(val,
          style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.w800, color: c)),
      Text(label,
          style: GoogleFonts.outfit(
              fontSize: 11, color: AppColors.getTextMuted(isDark))),
    ]);
  }

  Widget _managementSection(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: [
        _actionRow(
          context,
          Icons.person_add_alt_1_rounded,
          AppColors.cyan,
          'Share Device Access',
          'Grant control to other users',
          () => _showShareDialog(context, p),
        ),
        Divider(
            height: 1,
            color: AppColors.getGlassBorder(isDark),
            indent: 16,
            endIndent: 16),
        Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Shared with (${p.sharedUsers.length})',
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getTextMuted(isDark))),
            const SizedBox(height: 12),
            ...List.generate(p.sharedUsers.length, (i) {
              final user = p.sharedUsers[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _sharedUserRow(context, isDark, user['name']!,
                    user['email']!, () => p.removeSharedUser(i)),
              );
            }),
          ]),
        ),
      ]),
    );
  }

  Widget _sharedUserRow(BuildContext context, bool isDark, String name,
      String email, VoidCallback onRemove) {
    return Row(children: [
      CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.cyan.withOpacity(0.1),
          child: Text(name[0],
              style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyan))),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name,
            style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextPrimary(isDark))),
        Text(email,
            style: GoogleFonts.outfit(
                fontSize: 11, color: AppColors.getTextMuted(isDark))),
      ])),
      IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.remove_circle_outline_rounded,
              color: AppColors.red, size: 18),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints()),
    ]);
  }

  void _showShareDialog(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.getBackground(isDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Share Access',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                color: AppColors.getTextPrimary(isDark))),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              'Enter the email of the person you want to share your devices with.',
              style: GoogleFonts.outfit(
                  fontSize: 13, color: AppColors.getTextMuted(isDark))),
          const SizedBox(height: 16),
          _inputField(context, 'Recipient Email', emailController,
              Icons.alternate_email_rounded),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: GoogleFonts.outfit(
                      color: AppColors.getTextMuted(isDark)))),
          ElevatedButton(
            onPressed: () {
              p.shareAccess(emailController.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:
                      Text('Access request sent to ${emailController.text}')));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: Text('Share',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _actionRow(BuildContext context, IconData icon, Color c, String title,
      String sub, VoidCallback onTap) {
    final p = context.read<AppProvider>();
    final isDark = p.darkMode;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: c.withOpacity(0.12)),
              child: Icon(icon, color: c, size: 18)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getTextPrimary(isDark))),
                Text(sub,
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: AppColors.getTextMuted(isDark))),
              ])),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.getTextMuted(isDark).withOpacity( 0.5)),
        ]),
      ),
    );
  }

  Widget _alertsSection(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: [
        _alertRow(
            context,
            Icons.flash_on_rounded,
            AppColors.red,
            'Power Failure Alert',
            'Instant notification on power cut',
            p.powerAlert,
            p.togglePowerAlert),
        Divider(
            height: 1,
            color: AppColors.getGlassBorder(isDark),
            indent: 16,
            endIndent: 16),
        _alertRow(
            context,
            Icons.warning_amber_rounded,
            AppColors.orange,
            'Device Fault Alert',
            'Alert on device malfunction',
            p.faultAlert,
            p.toggleFaultAlert),
        Divider(
            height: 1,
            color: AppColors.getGlassBorder(isDark),
            indent: 16,
            endIndent: 16),
        _alertRow(
            context,
            Icons.electric_bolt_rounded,
            AppColors.cyan,
            'Overcurrent Alert',
            'Alert when current exceeds limit',
            p.overcurrentAlert,
            p.toggleOvercurrentAlert),
      ]),
    );
  }

  Widget _alertRow(BuildContext context, IconData icon, Color c, String title,
      String sub, bool value, ValueChanged<bool> onChanged) {
    final p = context.read<AppProvider>();
    final isDark = p.darkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: c.withOpacity(0.12)),
            child: Icon(icon, color: c, size: 18)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getTextPrimary(isDark))),
          Text(sub,
              style: GoogleFonts.outfit(
                  fontSize: 11, color: AppColors.getTextMuted(isDark))),
        ])),
        _SmartToggle(value: value, color: c, onChanged: onChanged),
      ]),
    );
  }

  Widget _settingsSection(BuildContext context, AppProvider p) {
    final isDark = p.darkMode;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: [
        _settingRow(context, Icons.dark_mode_rounded, AppColors.blue,
            'Dark Mode', p.darkMode, p.toggleDarkMode),
        Divider(
            height: 1,
            color: AppColors.getGlassBorder(isDark),
            indent: 16,
            endIndent: 16),
        _settingRow(context, Icons.sync_rounded, AppColors.cyan, 'Auto Refresh',
            p.autoRefresh, p.toggleAutoRefresh),
        Divider(
            height: 1,
            color: AppColors.getGlassBorder(isDark),
            indent: 16,
            endIndent: 16),
        _settingRow(context, Icons.volume_up_rounded, AppColors.teal,
            'Sound Alerts', p.soundAlerts, p.toggleSoundAlerts),
      ]),
    );
  }

  Widget _settingRow(BuildContext context, IconData icon, Color c, String label,
      bool v, ValueChanged<bool> onChanged) {
    final p = context.read<AppProvider>();
    final isDark = p.darkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: c.withOpacity(0.12)),
            child: Icon(icon, color: c, size: 18)),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getTextPrimary(isDark)))),
        _SmartToggle(value: v, color: c, onChanged: onChanged),
      ]),
    );
  }

  Widget _logoutBtn() => Consumer<AppProvider>(builder: (context, p, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.red.withOpacity(0.3)),
              color: AppColors.red.withOpacity(0.08),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.logout_rounded, color: AppColors.red, size: 20),
              const SizedBox(width: 10),
              Text('Sign Out',
                  style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.red)),
            ]),
          ),
        );
      });
}

class _SmartToggle extends StatelessWidget {
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;
  const _SmartToggle(
      {required this.value, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: value
              ? color.withOpacity(0.15)
              : Colors.grey.withOpacity(0.1),
          border: Border.all(
            color: value
                ? color.withOpacity(0.4)
                : Colors.grey.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: value
              ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10)]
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
                  color: value ? color : Colors.grey[400],
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
