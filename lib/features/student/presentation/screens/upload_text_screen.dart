import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/text_provider.dart';
import 'text_files_screen.dart';

class UploadTextScreen extends StatefulWidget {
  const UploadTextScreen({super.key});

  @override
  _UploadTextScreenState createState() => _UploadTextScreenState();
}

class _UploadTextScreenState extends State<UploadTextScreen> {
  final TextEditingController _textController = TextEditingController();
  Color _backgroundColor = Colors.white;
  Color _textColor = Colors.black;
  bool _uploading = false;

  final List<Color> _backgroundColors = [Colors.red, Colors.white, Colors.blue, Colors.green];
  final List<Color> _textColors = [Colors.red, Colors.blue, Colors.white, Colors.black];

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showColorPicker(BuildContext context, {required bool isBackgroundColor}) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 200,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
            itemCount: isBackgroundColor ? _backgroundColors.length : _textColors.length,
            itemBuilder: (context, index) {
              final color = isBackgroundColor ? _backgroundColors[index] : _textColors[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isBackgroundColor) {
                      _backgroundColor = color;
                    } else {
                      _textColor = color;
                    }
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.all(8.0),
                  color: color,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Text Content')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Enter your message',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () => _showColorPicker(context, isBackgroundColor: true),
                  child: const Text('Background Color'),
                ),
                ElevatedButton(
                  onPressed: () => _showColorPicker(context, isBackgroundColor: false),
                  child: const Text('Text Color'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Preview:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth - 20,
                          ),
                          child: Text(
                            _textController.text.isEmpty
                                ? 'Type something to see preview'
                                : _textController.text,
                            style: TextStyle(
                              color: _textColor,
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
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: _uploading || _textController.text.isEmpty
                    ? null
                    : () async {
                        setState(() => _uploading = true);
                        try {
                          final textProvider = Provider.of<TextProvider>(context, listen: false);
                          await textProvider.createText(
                            _textController.text,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Text Uploaded Successfully')),
                          );
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const TextFilesScreen()),
                            (route) => false,
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: ${e.toString()}')),
                          );
                        } finally {
                          if (mounted) setState(() => _uploading = false);
                        }
                      },
                child: _uploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Upload', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
