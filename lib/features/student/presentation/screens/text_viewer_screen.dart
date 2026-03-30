import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../data/models/text_model.dart';
import '../providers/text_provider.dart';

class TextViewerScreen extends StatelessWidget {
  final TextModel text;
  const TextViewerScreen({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _parseColor(text.backgroundColor),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: _parseColor(text.textColor).withValues(alpha: 0.8)),
        title: Text(
          'Text Content',
          style: TextStyle(
            color: _parseColor(text.textColor),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: _parseColor(text.textColor).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              onPressed: () => _showDeleteDialog(context),
            ),
          ).animate().fadeIn(delay: 400.ms).scale(),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
          child: _DynamicScaledText(
            text: text.content,
            style: TextStyle(
              color: _parseColor(text.textColor),
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.9, 0.9)),
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Delete content?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('This action cannot be undone. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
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
          const SnackBar(content: Text('Content deleted')),
        );
      }
    }
  }

  Color _parseColor(String colorHex) {
    try {
      String hex = colorHex.replaceAll('#', '').toUpperCase();
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.white;
    }
  }
}

class _DynamicScaledText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _DynamicScaledText({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double minFontSize = 4;
        double maxFontSize = 100;
        double fontSize = minFontSize;

        for (int i = 0; i < 15; i++) {
          double mid = (minFontSize + maxFontSize) / 2;
          if (_checkIfFits(mid, constraints)) {
            fontSize = mid;
            minFontSize = mid;
          } else {
            maxFontSize = mid;
          }
        }

        return Text(
          text,
          style: style.copyWith(fontSize: fontSize, height: 1.1),
          textAlign: TextAlign.center,
        );
      },
    );
  }

  bool _checkIfFits(double fontSize, BoxConstraints constraints) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style.copyWith(fontSize: fontSize, height: 1.1)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout(maxWidth: constraints.maxWidth);
    return textPainter.height <= (constraints.maxHeight - 20);
  }
}
