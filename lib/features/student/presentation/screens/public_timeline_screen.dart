import 'dart:async';
import 'package:flutter/material.dart';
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
          // Playback sequence: 1. TextFiles, 2. Videos, 3. Images
          _items = [...texts, ...onlyVideos, ...onlyImages];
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
            // Add a timeout for preloaded initialization
            Timer(const Duration(seconds: 15), () {
              if (mounted && _videoPlayerController != null && !_videoPlayerController!.value.isInitialized) {
                _next();
              }
            });
            _videoPlayerController!.initialize().then((_) {
              if (mounted) setState(() => _videoPlayerController!.play());
            }).catchError((_) {
              _next();
            });
          }
        } else {
          _videoPlayerController?.dispose();
          _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(current.url));
          
          // Play immediately when ready, but add a timeout to skip if stuck
          Timer(const Duration(seconds: 15), () {
             if (mounted && _videoPlayerController != null && !_videoPlayerController!.value.isInitialized) {
                _next();
             }
          });

          _videoPlayerController!.initialize().then((_) {
            if (mounted) setState(() => _videoPlayerController!.play());
          }).catchError((e) {
            _next();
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
    if (mounted && 
        controller != null && 
        controller.value.isInitialized) {
      
      // Skip if position reaches duration
      if (controller.value.position >= controller.value.duration) {
        _next();
      }
      
      // Auto-skip if buffering for too long (e.g. 20 seconds of no movement while supposed to play)
      // This is handled by initialization timeout for now, but could be enhanced
    }
  }

  void _preloadNext() {
    if (_items.isEmpty) return;
    
    final nextIndex = (_currentIndex + 1) % _items.length;
    final nextItem = _items[nextIndex];

    if (nextItem is Video) {
      if (!nextItem.isImage) {
        // Preload video
        if (_nextVideoUrl != nextItem.url) {
          _nextVideoController?.dispose();
          _nextVideoUrl = nextItem.url;
          _nextVideoController = VideoPlayerController.networkUrl(Uri.parse(nextItem.url))
            ..initialize().catchError((_) {});
        }
      } else {
        // Pre-cache image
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
          // Media content
          Center(
            child: _buildMediaContent(),
          ),
          // Back button
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          // Progress bar at bottom
          if (_items.isNotEmpty && !_loading)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _items.length,
                backgroundColor: Colors.white.withValues(alpha: 0.21),
                color: Theme.of(context).primaryColor,
                minHeight: 4,
              ),
            ),
          // Error/Loading states
          if (_loading)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _fetchMedia,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          if (!_loading && _error == null && _items.isEmpty)
            const Center(
              child: Text(
                'No media available in public timeline',
                style: TextStyle(color: Colors.white),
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
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        alignment: Alignment.topCenter,
        child: _DynamicScaledText(
          text: current.content,
          style: TextStyle(
            color: _parseColor(current.textColor),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (current is Video) {
      if (current.isImage) {
        return Image.network(
          current.url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.broken_image,
            color: Colors.white,
            size: 64,
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const CircularProgressIndicator(color: Colors.white);
          },
        );
      } else {
        if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
          return AspectRatio(
            aspectRatio: _videoPlayerController!.value.aspectRatio,
            child: VideoPlayer(_videoPlayerController!),
          );
        } else {
          return const CircularProgressIndicator(color: Colors.white);
        }
      }
    }
    return const SizedBox();
  }

  Color _parseColor(String colorHex) {
    try {
      String hex = colorHex.replaceAll('#', '').toUpperCase();
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      // Return contrasting defaults if parsing fails
      return colorHex.toLowerCase().contains('text') ? Colors.black : Colors.white;
    }
  }
}

class _DynamicScaledText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _DynamicScaledText({
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double minFontSize = 4;
        double maxFontSize = 100; // Capping max font size for better readability
        double fontSize = minFontSize;

        // Binary search for the best font size with higher precision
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
          style: style.copyWith(fontSize: fontSize, height: 1.2),
          textAlign: TextAlign.center,
        );
      },
    );
  }

  bool _checkIfFits(double fontSize, BoxConstraints constraints) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style.copyWith(fontSize: fontSize, height: 1.2)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout(maxWidth: constraints.maxWidth);
    // Add a small safety buffer (5px) to ensure no clipping
    return textPainter.height <= (constraints.maxHeight - 5);
  }
}

