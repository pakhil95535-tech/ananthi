import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/text_provider.dart';
import 'text_viewer_screen.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../data/models/text_model.dart';

enum ViewMode { grid, list, compact }
enum SortOption { latest, oldest, alpha }

class TextFilesScreen extends StatefulWidget {
  const TextFilesScreen({super.key});

  @override
  State<TextFilesScreen> createState() => _TextFilesScreenState();
}

class _TextFilesScreenState extends State<TextFilesScreen> {
  ViewMode _viewMode = ViewMode.list; // Default for text is list
  SortOption _sortOption = SortOption.latest;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    Future.microtask(() {
      if (!context.mounted) return;
      Provider.of<TextProvider>(context, listen: false).fetchTexts();
    });
  }

  List<TextModel> _getProcessedTexts(List<TextModel> texts) {
    List<TextModel> processed = List.from(texts);
    switch (_sortOption) {
      case SortOption.latest:
        // Already latest from provider/API
        break;
      case SortOption.oldest:
        processed = processed.reversed.toList();
        break;
      case SortOption.alpha:
        processed.sort((a, b) => a.content.toLowerCase().compareTo(b.content.toLowerCase()));
        break;
    }
    return processed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Text Files', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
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
      drawer: const AppDrawer(),
      body: Consumer<TextProvider>(
        builder: (context, textProvider, child) {
          if (textProvider.isLoading && textProvider.texts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final texts = _getProcessedTexts(textProvider.texts);
          if (texts.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.description_outlined, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('No text files found', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => textProvider.fetchTexts(),
            child: _buildBody(texts),
          );
        },
      ),
    );
  }

  Widget _buildBody(List<TextModel> texts) {
    switch (_viewMode) {
      case ViewMode.grid:
        return _buildGrid(texts);
      case ViewMode.list:
        return _buildList(texts);
      case ViewMode.compact:
        return _buildCompact(texts);
    }
  }

  Widget _buildGrid(List<TextModel> texts) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemCount: texts.length,
      itemBuilder: (context, index) => _TextCard(
        text: texts[index],
        onDelete: () => _delete(texts[index]),
      ).animate().fadeIn(delay: (index * 50).ms).scale(begin: const Offset(0.95, 0.95)),
    );
  }

  Widget _buildList(List<TextModel> texts) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: texts.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _TextListTile(
          text: texts[index],
          onDelete: () => _delete(texts[index]),
        ),
      ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05),
    );
  }

  Widget _buildCompact(List<TextModel> texts) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: texts.length,
      itemBuilder: (context, index) => _TextCompactTile(
        text: texts[index],
        onDelete: () => _delete(texts[index]),
      ).animate().fadeIn(delay: (index * 30).ms),
    );
  }

  void _delete(TextModel text) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Text'),
        content: const Text('Are you sure you want to delete this text?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      Provider.of<TextProvider>(context, listen: false).deleteText(text.id);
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
              setState(() => _sortOption = SortOption.latest);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.update),
            title: const Text('Oldest'),
            selected: _sortOption == SortOption.oldest,
            onTap: () {
              setState(() => _sortOption = SortOption.oldest);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sort_by_alpha),
            title: const Text('Alphabetical'),
            selected: _sortOption == SortOption.alpha,
            onTap: () {
              setState(() => _sortOption = SortOption.alpha);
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

class _TextCard extends StatelessWidget {
  final TextModel text;
  final VoidCallback onDelete;
  const _TextCard({required this.text, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TextViewerScreen(text: text))),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFFFEBEE),
                child: const Icon(Icons.article_outlined, size: 40, color: Color(0xFFE53935)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(text.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  InkWell(onTap: onDelete, child: Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 18)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextListTile extends StatelessWidget {
  final TextModel text;
  final VoidCallback onDelete;
  const _TextListTile({required this.text, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TextViewerScreen(text: text))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color(0xFFFFEBEE)),
                child: const Icon(Icons.description_outlined, color: Color(0xFFE53935)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Text Document', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(text.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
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

class _TextCompactTile extends StatelessWidget {
  final TextModel text;
  final VoidCallback onDelete;
  const _TextCompactTile({required this.text, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.article_outlined, color: Color(0xFFE53935)),
      title: Text(text.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline, color: Colors.grey.shade300, size: 20)),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TextViewerScreen(text: text))),
    );
  }
}
