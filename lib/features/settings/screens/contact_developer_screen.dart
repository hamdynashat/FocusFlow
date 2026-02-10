import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';

/// Contact the Developer screen.
/// Shows developer photo, name, and social media links.
class ContactDeveloperScreen extends StatelessWidget {
  const ContactDeveloperScreen({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldColor,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).contactDeveloper,
            style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                color: context.textPrimary)),
        backgroundColor: context.scaffoldColor,
        iconTheme: IconThemeData(color: context.textPrimary),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Developer photo
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(60),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/developer.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primaryLight,
                    child: const Icon(Icons.person,
                        size: 60, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(AppConstants.developerName,
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context).appDesignerDeveloper,
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: context.textSecondary)),
            const SizedBox(height: 36),

            // Social links
            _socialTile(
              context,
              icon: Icons.camera_alt_outlined,
              label: 'Instagram',
              subtitle: '@its7amdon',
              color: const Color(0xFFE4405F),
              onTap: () => _openUrl('https://www.instagram.com/its7amdon'),
            ),
            const SizedBox(height: 12),
            _socialTile(
              context,
              icon: Icons.send_outlined,
              label: 'Telegram',
              subtitle: '@its7amdon',
              color: const Color(0xFF0088CC),
              onTap: () => _openUrl('https://t.me/its7amdon'),
            ),
            const SizedBox(height: 12),
            _socialTile(
              context,
              icon: Icons.work_outline,
              label: 'LinkedIn',
              subtitle: 'hamdynashat',
              color: const Color(0xFF0A66C2),
              onTap: () =>
                  _openUrl('https://linkedin.com/in/hamdynashat'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialTile(BuildContext context,
      {required IconData icon,
      required String label,
      required String subtitle,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary)),
                  Text(subtitle,
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: context.textMuted)),
                ],
              ),
            ),
            Icon(Icons.open_in_new, size: 18, color: context.textMuted),
          ],
        ),
      ),
    );
  }
}
