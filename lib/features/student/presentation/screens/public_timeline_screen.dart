import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import '../../data/models/video.dart';
import '../../data/models/text_model.dart';
import '../../../../core/network/api_service.dart';

class PublicTimelineScreen extends StatefulWidget {
  const PublicTimelineScreen({super.key});

  @override
  State<PublicTimelineScreen> createState() => _PublicTimelineScreenState();
}

class _PublicTimelineScreenState extends State<PublicTimelineScreen> {
  List<dynamic> _items = []; // Can hold Video or TextModel
  int _currentIndex = 0;
  bool _loading = true;
  String? _error;
  Timer? _timer;
  VideoPlayerController? _videoPlayerController;
  VideoPlayerController? _nextVideoController;
  String? _nextVideoUrl;

  @override
  void initState() {
    super.initState();
    _fetchMedia();
  }

  Future<void> _fetchMedia() async {
    try {
      final videos = await ApiService.instance.getPublicVideos();
      final textsData = await ApiService.instance.getAllTexts();
      final List<TextModel> texts = (textsData).map((e) => TextModel.fromJson(e)).toList();

      // Filter videos and images
      final List<Video> onlyVideos = videos.where((v) => !v.isImage).toList();
      final List<Video> onlyImages = videos.where((v) => v.isImage).toList();

      if (mounted) {
        setState(() {
          // Playback sequence: 1. TextFiles, 2. Images, 3. Videos
          _items = [...texts, ...onlyImages, ...onlyVideos];
          _loading = false;
          if (_items.isNotEmpty) {
            _playCurrent();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "Failed to load public timeline content.";
          _loading = false;
        });
      }
    }
  }

  void _playCurrent() {
    if (_items.isEmpty) return;

    final current = _items[_currentIndex];

    _timer?.cancel();
    _timer = null;

    if (current is TextModel) {
      _videoPlayerController?.dispose();
      _videoPlayerController = null;
      _timer = Timer(const Duration(seconds: 10), _next);
    } else if (current is Video) {
      if (current.isImage) {
        _videoPlayerController?.dispose();
        _videoPlayerController = null;
        _timer = Timer(const Duration(seconds: 7), _next);
      } else {
        // Play video
        if (_nextVideoController != null && _nextVideoUrl == current.url) {
          _videoPlayerController?.dispose();
          _videoPlayerController = _nextVideoController;
          _nextVideoController = null;
          _nextVideoUrl = null;

          if (_videoPlayerController!.value.isInitialized) {
            _videoPlayerController!.play();
          } else {
            Timer(const Duration(seconds: 15), () {
              if (mounted && _videoPlayerController != null && !_videoPlayerController!.value.isInitialized) {
                _next();
              }
            });
            _videoPlayerController!.initialize().then((_) {
              if (mounted) setState(() => _videoPlayerController!.play());
            }).catchError((_) {
              _next();
              return null;
            });
          }
        } else {
          _videoPlayerController?.dispose();
          _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(current.url));

          Timer(const Duration(seconds: 15), () {
            if (mounted && _videoPlayerController != null && !_videoPlayerController!.value.isInitialized) {
              _next();
            }
          });

          _videoPlayerController!.initialize().then((_) {
            if (mounted) setState(() => _videoPlayerController!.play());
          }).catchError((e) {
            _next();
            return null;
          });
        }

        final controller = _videoPlayerController!;
        controller.removeListener(_videoListener);
        controller.addListener(_videoListener);
      }
    }

    _preloadNext();
    setState(() {});
  }

  void _videoListener() {
    final controller = _videoPlayerController;
    if (mounted && controller != null && controller.value.isInitialized) {
      if (controller.value.position >= controller.value.duration) {
        _next();
      }
    }
  }

  void _preloadNext() {
    if (_items.isEmpty) return;

    final nextIndex = (_currentIndex + 1) % _items.length;
    final nextItem = _items[nextIndex];

    if (nextItem is Video) {
      if (!nextItem.isImage) {
        if (_nextVideoUrl != nextItem.url) {
          _nextVideoController?.dispose();
          _nextVideoUrl = nextItem.url;
          _nextVideoController = VideoPlayerController.networkUrl(Uri.parse(nextItem.url))
            ..initialize().catchError((_) {});
        }
      } else {
        precacheImage(NetworkImage(nextItem.url), context);
        _nextVideoController?.dispose();
        _nextVideoController = null;
        _nextVideoUrl = null;
      }
    } else {
      _nextVideoController?.dispose();
      _nextVideoController = null;
      _nextVideoUrl = null;
    }
  }

  void _next() {
    if (!mounted || _items.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % _items.length;
      _playCurrent();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _videoPlayerController?.dispose();
    _nextVideoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Media content with animations
          Center(
            key: ValueKey(_currentIndex),
            child: _buildMediaContent()
                .animate()
                .fadeIn(duration: 800.ms)
                .scale(begin: const Offset(1.05, 1.05), end: const Offset(1, 1), curve: Curves.easeOut),
          ),
          
          // Modern Overlay - Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              child: Row(
                children: [
                   Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                  const SizedBox(width: 16),
                  const Text(
                    'Public Timeline',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.2),
                ],
              ),
            ),
          ),

          // Progress indicators at top
          if (_items.isNotEmpty && !_loading)
            Positioned(
              top: 45,
              left: 20,
              right: 20,
              child: Row(
                children: List.generate(_items.length, (index) {
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index == _currentIndex
                            ? Colors.white
                            : index < _currentIndex
                                ? Colors.white.withValues(alpha: 0.5)
                                : Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }),
              ),
            ).animate().fadeIn(delay: 500.ms),

          // Loading/Error indicators
          if (_loading)
            const Center(child: CircularProgressIndicator(color: Colors.white70)),
          if (_error != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(32),
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.white30, size: 64),
                    const SizedBox(height: 24),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                      onPressed: _fetchMedia,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMediaContent() {
    if (_items.isEmpty) return const SizedBox();
    final current = _items[_currentIndex];

    if (current is TextModel) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: _parseColor(current.backgroundColor),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 100),
        alignment: Alignment.center,
        child: _DynamicScaledText(
          text: current.content,
          style: TextStyle(
            color: _parseColor(current.textColor),
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
      );
    } else if (current is Video) {
      if (current.isImage) {
        return Image.network(
          current.url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white24, size: 64),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const CircularProgressIndicator(color: Colors.white24);
          },
        );
      } else {
        if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
          return AspectRatio(
            aspectRatio: _videoPlayerController!.value.aspectRatio,
            child: VideoPlayer(_videoPlayerController!),
          );
        } else {
          return const CircularProgressIndicator(color: Colors.white24);
        }
      }
    }
    return const SizedBox();
  }

  Color _parseColor(String colorHex) {
    try {
      String hex = colorHex.replaceAll('#', '').toUpperCase();
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return colorHex.toLowerCase().contains('text') ? Colors.black : Colors.white;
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
        double maxFontSize = 120;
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
        ).animate().scale(begin: const Offset(0.9, 0.9), duration: 1000.ms, curve: Curves.easeOutBack);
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
