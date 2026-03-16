import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/text_provider.dart';
import 'text_viewer_screen.dart';
import '../../../../core/widgets/app_drawer.dart';

class TextFilesScreen extends StatefulWidget {
  const TextFilesScreen({super.key});

  @override
  State<TextFilesScreen> createState() => _TextFilesScreenState();
}

class _TextFilesScreenState extends State<TextFilesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!context.mounted) return;
      Provider.of<TextProvider>(context, listen: false).fetchTexts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Text Files'),
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      body: Consumer<TextProvider>(
        builder: (context, textProvider, child) {
          if (textProvider.isLoading && textProvider.texts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (textProvider.texts.isEmpty) {
            return const Center(child: Text('No text files found'));
          }

          return RefreshIndicator(
            onRefresh: () => textProvider.fetchTexts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: textProvider.texts.length,
              itemBuilder: (context, index) {
                final textFile = textProvider.texts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEBEE),
                      child: Icon(Icons.text_snippet_outlined, color: Color(0xFFE53935)),
                    ),
                    title: const Text(
                      'Text File',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      textFile.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Text'),
                            content: const Text('Are you sure you want to delete this text?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await textProvider.deleteText(textFile.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Text file deleted successfully')),
                            );
                          }
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TextViewerScreen(text: textFile),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
