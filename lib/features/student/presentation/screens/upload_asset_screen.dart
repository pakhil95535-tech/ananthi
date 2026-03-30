import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/network/api_service.dart';
import 'upload_text_screen.dart';
import 'dart:io' show File;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

class UploadAssetScreen extends StatefulWidget {
  const UploadAssetScreen({super.key});

  @override
  State<UploadAssetScreen> createState() => _UploadAssetScreenState();
}

class _UploadAssetScreenState extends State<UploadAssetScreen> {
  String? title;
  String? selectedPreview;
  File? selectedFile;
  Uint8List? selectedBytes;
  String? fileName;
  bool uploading = false;
  double _uploadProgress = 0.0;

  bool _isImage(String? fileName) {
    if (fileName == null) return false;
    final ext = fileName.toLowerCase().split('.').last;
    return ['jpg', 'png', 'jpeg', 'webp', 'gif'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        centerTitle: true,
        title: Image.asset(
          'assets/avanthi.png',
          height: 50,
          fit: BoxFit.contain,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          const Text(
            'Upload Content',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ).animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 8),
          Text(
            'Share your media or thoughts with the college',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
          const SizedBox(height: 32),
          Row(
                children: [
                  Expanded(
                    child: _UploadTypeCard(
                      icon: Icons.cloud_upload_rounded,
                      title: 'Local File',
                      subtitle: 'Video or Image',
                      color: const Color(0xFFE53935),
                      onTap: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: [
                            'jpg',
                            'png',
                            'jpeg',
                            'webp',
                            'gif',
                            'mp4',
                            'mov',
                            'mkv',
                          ],
                          withData: kIsWeb,
                        );
                        if (result != null) {
                          setState(() {
                            fileName = result.files.single.name;
                            if (kIsWeb) {
                              selectedBytes = result.files.single.bytes;
                            } else if (result.files.single.path != null) {
                              selectedFile = File(result.files.single.path!);
                            }
                            selectedPreview = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _UploadTypeCard(
                      icon: Icons.text_fields_rounded,
                      title: 'Text Content',
                      subtitle: 'Write something',
                      color: const Color(0xFF1E88E5),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UploadTextScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )
              .animate()
              .fadeIn(delay: 200.ms)
              .scale(begin: const Offset(0.95, 0.95)),
          const SizedBox(height: 32),
          TextField(
            onChanged: (v) => setState(() => title = v),
            decoration: const InputDecoration(
              labelText: 'Display Title',
              hintText: 'Something catchy...',
              prefixIcon: Icon(Icons.title_rounded),
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
          const SizedBox(height: 24),
          if (fileName != null)
            _buildFilePreview(
              icon: _isImage(fileName)
                  ? Icons.image_rounded
                  : Icons.videocam_rounded,
              name: fileName!,
              type: _isImage(fileName) ? 'Image' : 'Video',
              color: _isImage(fileName) ? Colors.orange : Colors.purple,
            ).animate().fadeIn().scale(begin: const Offset(0.98, 0.98))
          else if (selectedPreview != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(selectedPreview!, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black45],
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      size: 64,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9))
          else
            _buildFilePreview(
              icon: Icons.insert_drive_file_outlined,
              name: 'No file selected',
              type: 'Please pick a file to continue',
              color: Colors.grey,
            ).animate().fadeIn(delay: 400.ms),
          if (uploading)
            Container(
              margin: const EdgeInsets.only(top: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _uploadProgress,
                      minHeight: 12,
                      backgroundColor: Colors.white,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ).animate().fadeIn().scaleX(begin: 0.8),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Uploading...',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 2000.ms),
                      Text(
                        '${(_uploadProgress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          uploading = false;
                          _uploadProgress = 0.0;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Upload cancelled')),
                        );
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Cancel Upload'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.2)
          else
            Column(
              children: [
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: FilledButton(
                          onPressed: () async {
                            if (title == null ||
                                title!.isEmpty ||
                                (selectedFile == null &&
                                    selectedBytes == null)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Select a file and enter a title',
                                  ),
                                ),
                              );
                              return;
                            }
                            setState(() => uploading = true);
                            try {
                              if (kIsWeb) {
                                await ApiService.instance.uploadVideoWeb(
                                  title: title!,
                                  bytes: selectedBytes!,
                                  fileName: fileName ?? 'video.mp4',
                                  onProgress: (p) =>
                                      setState(() => _uploadProgress = p),
                                );
                              } else {
                                await ApiService.instance.uploadVideo(
                                  title: title!,
                                  file: selectedFile!,
                                  onProgress: (p) =>
                                      setState(() => _uploadProgress = p),
                                );
                              }
                              if (!mounted) return;
                              _showSuccessDialog();
                              setState(() {
                                title = null;
                                selectedFile = null;
                                selectedBytes = null;
                                fileName = null;
                              });
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            } finally {
                              if (mounted) setState(() => uploading = false);
                            }
                          },
                          child: const Text(
                            'Confirm Upload',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
        ],
      ),
    );
  }

  Widget _buildFilePreview({
    required IconData icon,
    required String name,
    required String type,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 60),
            const SizedBox(height: 20),
            const Text(
              'Upload Successful',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'Your media has been published to the student portal.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Great'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _UploadTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: color.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
