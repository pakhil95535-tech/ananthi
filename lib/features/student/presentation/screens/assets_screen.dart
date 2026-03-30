import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/network/api_service.dart';
import '../../data/models/video.dart';
import 'media_viewer_screen.dart';

enum ViewMode { grid, list, compact }
enum SortOption { latest, oldest, alpha }

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  List<Video> videos = [];
  ViewMode _viewMode = ViewMode.grid;
  SortOption _sortOption = SortOption.latest;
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
      final fetched = await ApiService.instance.getMyVideos();
      setState(() {
        videos = fetched;
        _applySort();
      });
    } on ApiException catch (e) {
      setState(() => error = e.message);
    } catch (e) {
      setState(() => error = "Failed to load videos. Please try again.");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _applySort() {
    switch (_sortOption) {
      case SortOption.latest:
        // Assume default is latest, do nothing or re-fetch
        break;
      case SortOption.oldest:
        videos = videos.reversed.toList();
        break;
      case SortOption.alpha:
        videos.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('My Videos', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_sortOption == SortOption.alpha ? Icons.sort_by_alpha : Icons.sort),
            onPressed: _showSortMenu,
          ),
          IconButton(
            icon: Icon(_viewMode == ViewMode.grid ? Icons.grid_view_rounded : (_viewMode == ViewMode.list ? Icons.view_list_rounded : Icons.view_headline_rounded)),
            onPressed: _showViewMenu,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            FilledButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.video_library_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('No videos found', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    switch (_viewMode) {
      case ViewMode.grid:
        return _buildGrid();
      case ViewMode.list:
        return _buildList();
      case ViewMode.compact:
        return _buildCompact();
    }
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) => _VideoCard(
        video: videos[index],
        onDelete: () => _delete(index),
      ).animate().fadeIn(delay: (index * 50).ms).scale(begin: const Offset(0.95, 0.95)),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: videos.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _VideoListTile(
          video: videos[index],
          onDelete: () => _delete(index),
        ),
      ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05),
    );
  }

  Widget _buildCompact() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: videos.length,
      itemBuilder: (context, index) => _VideoCompactTile(
        video: videos[index],
        onDelete: () => _delete(index),
      ).animate().fadeIn(delay: (index * 30).ms),
    );
  }

  void _delete(int index) async {
    final video = videos[index];
    if (video.id == null) return;
    try {
      await ApiService.instance.deleteVideo(video.id!);
      setState(() => videos.removeAt(index));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
    }
  }

  void _showSortMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Sort By', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Latest'),
            selected: _sortOption == SortOption.latest,
            onTap: () {
              setState(() { _sortOption = SortOption.latest; _load(); });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.update),
            title: const Text('Oldest'),
            selected: _sortOption == SortOption.oldest,
            onTap: () {
              setState(() { _sortOption = SortOption.oldest; _load(); });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sort_by_alpha),
            title: const Text('Alphabetical'),
            selected: _sortOption == SortOption.alpha,
            onTap: () {
              setState(() { _sortOption = SortOption.alpha; _applySort(); });
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showViewMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('View Mode', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
          ListTile(
            leading: const Icon(Icons.grid_view_rounded),
            title: const Text('Grid'),
            selected: _viewMode == ViewMode.grid,
            onTap: () {
              setState(() => _viewMode = ViewMode.grid);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.view_list_rounded),
            title: const Text('List'),
            selected: _viewMode == ViewMode.list,
            onTap: () {
              setState(() => _viewMode = ViewMode.list);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.view_headline_rounded),
            title: const Text('Compact'),
            selected: _viewMode == ViewMode.compact,
            onTap: () {
              setState(() => _viewMode = ViewMode.compact);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final Video video;
  final VoidCallback onDelete;
  const _VideoCard({required this.video, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'video_${video.id}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(media: video))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: Image.network(video.url, fit: BoxFit.cover)),
                    if (!video.isImage)
                      const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(video.isImage ? 'Image' : 'Video', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                        const Spacer(),
                        InkWell(onTap: onDelete, child: Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoListTile extends StatelessWidget {
  final Video video;
  final VoidCallback onDelete;
  const _VideoListTile({required this.video, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(media: video))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 60,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey.shade100),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(child: Image.network(video.url, fit: BoxFit.cover)),
                    if (!video.isImage)
                      const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 24)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(video.isImage ? 'Image File' : 'Video File', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline, color: Colors.grey.shade400)),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoCompactTile extends StatelessWidget {
  final Video video;
  final VoidCallback onDelete;
  const _VideoCompactTile({required this.video, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(video.isImage ? Icons.image_outlined : Icons.videocam_outlined, color: const Color(0xFFE53935)),
      title: Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline, color: Colors.grey.shade300, size: 20)),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(media: video))),
    );
  }
}
