import 'package:flutter/material.dart';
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
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          primary.withValues(alpha: 0.12),
                          const Color(0xFFFFEBEE),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        'assets/avanthi.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Avanthi Engineering College',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _tile(context, Icons.home_outlined, 'Home Screen', () async {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
                (route) => false,
              );
            }),
            _tile(
              context,
              Icons.cloud_upload_outlined,
              'Upload Files',
              () async {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UploadAssetScreen()),
                );
              },
            ),
            _tile(context, Icons.video_library_outlined, 'My Videos', () async {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AssetsScreen()));
            }),
            _tile(context, Icons.text_snippet_outlined, 'My Text Files', () async {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const TextFilesScreen()));
            }),
            _tile(context, Icons.person_outline, 'Profile', () async {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            }),
            const Spacer(),
            const Divider(height: 1),
            _tile(context, Icons.logout, 'Logout', () async {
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
          ],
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
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop();
        Future.microtask(() async {
          await onTap();
        });
      },
    );
  }
}
