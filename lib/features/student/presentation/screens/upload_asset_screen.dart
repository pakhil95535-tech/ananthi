import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/network/api_service.dart';
import 'upload_text_screen.dart'; // Added import
import 'dart:io' show File;
import 'package:file_picker/file_picker.dart';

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

  bool _isImage(String? fileName) {
    if (fileName == null) return false;
    final ext = fileName.toLowerCase().split('.').last;
    return ['jpg', 'png', 'jpeg', 'webp', 'gif'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        centerTitle: true,
        title: Image.asset(
          'assets/avanthi.png',
          height: 120,
          fit: BoxFit.contain,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
            child: InkWell(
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
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: const [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 48,
                      color: Color(0xFFE53935),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Upload a local file',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Select an image or video to upload',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // New "Upload Text" button
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UploadTextScreen()),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: const [
                    Icon(
                      Icons.text_fields_outlined,
                      size: 48,
                      color: Color(0xFF1E88E5),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Upload Text',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Create and upload text content',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Or select a file above and enter a title:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (v) => setState(() => title = v),
            decoration: const InputDecoration(
              labelText: 'File title',
              hintText: 'Enter file title',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (fileName != null)
            ListTile(
              leading: Icon(_isImage(fileName) ? Icons.image : Icons.videocam),
              title: Text(fileName!),
              subtitle: Text(_isImage(fileName) ? 'Image selected' : 'Video selected'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.white,
            )
          else if (selectedPreview != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(selectedPreview!, fit: BoxFit.cover),
                    Container(color: Colors.black26),
                    const Icon(
                      Icons.play_circle_fill,
                      size: 56,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            )
          else
            ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: const Text('No file selected'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.white,
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: uploading
                      ? null
                      : () async {
                          if (title == null ||
                              title!.isEmpty ||
                              (selectedFile == null && selectedBytes == null)) {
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
                              );
                            } else {
                              await ApiService.instance.uploadVideo(
                                title: title!,
                                file: selectedFile!,
                              );
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Upload Successful'),
                              ),
                            );
                            setState(() {
                              title = null;
                              selectedFile = null;
                              selectedBytes = null;
                              fileName = null;
                            });
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          } finally {
                            if (mounted) setState(() => uploading = false);
                          }
                        },
                  child: uploading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Upload'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
