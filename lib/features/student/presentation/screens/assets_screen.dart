import 'package:flutter/material.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/network/api_service.dart';
import '../../data/models/video.dart';
import '../../data/models/text_model.dart';
import 'media_viewer_screen.dart';
import 'text_viewer_screen.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  List<dynamic> items = []; // Changed to dynamic to support Video and TextModel
  String filter = 'Latest';
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final videos = await ApiService.instance.getMyVideos();
      final textsData = await ApiService.instance.getAllTexts();
      
      final texts = textsData.map((e) => TextModel.fromJson(e)).toList();

      setState(() {
        items = [...videos, ...texts];
        if (filter == 'Oldest') {
          items = items.reversed.toList();
        }
      });
    } on ApiException catch (e) {
      setState(() {
        error = e.message;
      });
    } catch (e) {
      setState(() {
        error = "Failed to load media. Please try again later.";
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: filter,
                items: const [
                  DropdownMenuItem(value: 'Latest', child: Text('Latest')),
                  DropdownMenuItem(value: 'Oldest', child: Text('Oldest')),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    filter = v;
                    items = items.reversed.toList();
                  });
                },
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      body: Padding(padding: const EdgeInsets.all(12), child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (loading) return const _AssetsSkeleton();
    if (error != null) {
      return Center(
        child: Text(error!, style: const TextStyle(color: Colors.red)),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No media found'),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _load, child: const Text('Reload')),
          ],
        ),
      );
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 16 / 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _AssetCard(
          item: item,
          onDelete: () async {
            try {
              if (item is Video) {
                if (item.id != null) await ApiService.instance.deleteVideo(item.id!);
              } else if (item is TextModel) {
                await ApiService.instance.deleteText(item.id);
              }
            } catch (_) {}
            setState(() {
              items.removeAt(index);
            });
          },
        );
      },
    );
  }
}

class _AssetsSkeleton extends StatefulWidget {
  const _AssetsSkeleton();

  @override
  State<_AssetsSkeleton> createState() => _AssetsSkeletonState();
}

class _AssetsSkeletonState extends State<_AssetsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> shimmer;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    shimmer = Tween<double>(
      begin: .85,
      end: 1,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 16 / 12,
      ),
      itemCount: 6,
      itemBuilder: (context, i) {
        return FadeTransition(
          opacity: shimmer,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AssetCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onDelete;
  const _AssetCard({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final bool isText = item is TextModel;
    final String title = isText ? 'Uploaded Text' : (item as Video).title;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (isText) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TextViewerScreen(text: item as TextModel),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MediaViewerScreen(media: item as Video),
              ),
            );
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: isText
                        ? Container(
                            color: _parseColor((item as TextModel).backgroundColor),
                            child: const Center(
                              child: Icon(
                                Icons.description_outlined,
                                color: Colors.white70,
                                size: 42,
                              ),
                            ),
                          )
                        : Image.network((item as Video).url, fit: BoxFit.cover),
                  ),
                  Positioned.fill(child: Container(color: Colors.black12)),
                  if (!isText) ...[
                    if (!(item as Video).isImage)
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 42,
                        ),
                      )
                    else
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: Icon(
                          Icons.image,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                  ] else
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        Icons.text_snippet_outlined,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.verified, size: 14, color: Color(0xFFE53935)),
                        SizedBox(width: 4),
                        Text(
                          'Safe',
                          style: TextStyle(
                            color: Color(0xFFE53935),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFB00020),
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

  Color _parseColor(String colorHex) {
    try {
      if (colorHex.startsWith('#')) {
        return Color(int.parse(colorHex.substring(1), radix: 16) + 0xFF000000);
      }
      return Color(int.parse(colorHex, radix: 16));
    } catch (e) {
      return Colors.grey;
    }
  }
}
