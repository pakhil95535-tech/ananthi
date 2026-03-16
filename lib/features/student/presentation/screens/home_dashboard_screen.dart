import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'upload_asset_screen.dart';
import 'assets_screen.dart';
import '../../../../core/widgets/app_drawer.dart';
import 'text_files_screen.dart';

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
          height: 100,
          fit: BoxFit.contain,
        ),
        actions: [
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SizedBox(height: 4),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Welcome to Avanthi Engineering College',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text('Access uploads and your media library using the menu.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Upload, manage and stream your videos securely with real-time progress and cloud storage.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 16),
          ),
          const SizedBox(height: 16),
          _PrimaryTile(
            color: const Color(0xFFFFEBEE),
            icon: Icons.cloud_upload_outlined,
            title: 'Upload Video',
            subtitle: 'Drag and drop or select files to upload securely.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UploadAssetScreen()),
              );
            },
          ),
          const SizedBox(height: 16),
          _PrimaryTile(
            color: const Color(0xFFFFE5E5),
            icon: Icons.video_library_outlined,
            title: 'My Videos',
            subtitle: 'Access and organize your entire video library.',
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AssetsScreen()));
            },
          ),
          const SizedBox(height: 16),
          _PrimaryTile(
            color: const Color(0xFFE3F2FD),
            icon: Icons.text_snippet_outlined,
            title: 'My Text Files',
            subtitle: 'Access and view your text documents.',
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const TextFilesScreen()));
            },
          ),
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
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, size: 30, color: Colors.black87),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
