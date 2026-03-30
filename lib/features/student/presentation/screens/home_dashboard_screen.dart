import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'profile_screen.dart';
import 'upload_asset_screen.dart';
import 'assets_screen.dart';
import '../../../../core/widgets/app_drawer.dart';
import 'text_files_screen.dart';
import 'public_timeline_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        centerTitle: true,
        title: Image.asset(
          'assets/avanthi.png',
          height: 50,
          fit: BoxFit.contain,
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PublicTimelineScreen()),
              );
            },
            icon: const Icon(Icons.public_rounded),
            tooltip: 'Public View',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const SizedBox(height: 12),
          Text(
            'Welcome to',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ).animate().fadeIn().slideY(begin: 0.2),
          const Text(
            'Avanthi Engineering College',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              color: Color(0xFFE53935),
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
          const SizedBox(height: 24),
          _PrimaryTile(
            color: const Color(0xFFFFEBEE),
            icon: Icons.cloud_upload_outlined,
            title: 'Upload Video',
            subtitle: 'Securely upload your educational media.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UploadAssetScreen()),
              );
            },
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
          const SizedBox(height: 20),
          _PrimaryTile(
            color: Colors.white,
            icon: Icons.video_library_outlined,
            title: 'My Videos',
            subtitle: 'Organize and manage your library.',
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AssetsScreen()));
            },
          ).animate().fadeIn(delay: 350.ms).slideX(begin: 0.1),
          const SizedBox(height: 20),
          _PrimaryTile(
            color: Colors.white,
            icon: Icons.text_snippet_outlined,
            title: 'My Text Files',
            subtitle: 'Access and view your documents.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TextFilesScreen()),
              );
            },
          ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),
        ],
      ),
    );
  }
}

class _PrimaryTile extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _PrimaryTile({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: color == Colors.white
                        ? const Color(0xFFFFEBEE)
                        : Colors.white,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Icon(icon, size: 28, color: const Color(0xFFE53935)),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
