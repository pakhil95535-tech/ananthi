import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/student/presentation/screens/home_dashboard_screen.dart';
import '../../features/student/presentation/screens/upload_asset_screen.dart';
import '../../features/student/presentation/screens/assets_screen.dart';
import '../../features/student/presentation/screens/text_files_screen.dart';
import '../../features/student/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../network/api_service.dart';
import '../../main.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      backgroundColor: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Simplified Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.03),
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/avanthi.png',
                  height: 70,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              children: [
                _tile(
                  context,
                  Icons.dashboard_outlined,
                  'Home Dashboard',
                  () async {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const HomeDashboardScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
                _sectionTitle('Content Management'),
                _tile(
                  context,
                  Icons.cloud_upload_outlined,
                  'Upload Files',
                  () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const UploadAssetScreen(),
                      ),
                    );
                  },
                ),
                _tile(
                  context,
                  Icons.video_library_outlined,
                  'My Videos',
                  () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AssetsScreen()),
                    );
                  },
                ),
                _tile(
                  context,
                  Icons.description_outlined,
                  'My Text Files',
                  () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TextFilesScreen(),
                      ),
                    );
                  },
                ),
                _sectionTitle('Account'),
                _tile(
                  context,
                  Icons.person_outline_rounded,
                  'My Profile',
                  () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
                _tile(
                  context,
                  Icons.shield_outlined,
                  'Privacy & Security',
                  () async {
                    final url = Uri.parse(
                      'https://www.invtechnologies.in/privacypolicy.html',
                    );
                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          _tile(context, Icons.logout_rounded, 'Logout', () async {
            final scaffoldMsg = ScaffoldMessenger.of(context);
            try {
              await ApiService.instance.logout();
              if (navigatorKey.currentState != null) {
                navigatorKey.currentState!.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            } catch (e) {
              scaffoldMsg.showSnackBar(SnackBar(content: Text(e.toString())));
            }
          }),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    Future<void> Function() onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: Colors.grey.shade700, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onTap: () {
        Navigator.of(context).pop();
        Future.microtask(() => onTap());
      },
    );
  }
}
