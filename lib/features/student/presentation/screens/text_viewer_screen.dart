import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/text_model.dart';
import '../providers/text_provider.dart';

class TextViewerScreen extends StatelessWidget {
  final TextModel text;
  const TextViewerScreen({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Uploaded Text Content'),
        actions: [
          IconButton(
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
                if (!context.mounted) return;
                final textProvider = Provider.of<TextProvider>(context, listen: false);
                await textProvider.deleteText(text.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Text deleted successfully')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: _parseColor(text.backgroundColor),
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth - 20,
                  ),
                  child: Text(
                    text.content,
                    style: TextStyle(
                      color: _parseColor(text.textColor),
                      fontSize: 40,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _parseColor(String colorHex) {
    try {
      String hex = colorHex.replaceAll('#', '').toUpperCase();
      if (hex.length == 6) {
        hex = 'FF\$hex'; // Add fully opaque alpha channel if missing
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.grey;
    }
  }
}
