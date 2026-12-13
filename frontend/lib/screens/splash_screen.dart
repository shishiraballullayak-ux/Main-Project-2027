import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

const _logoAsset = 'assets/images/LOGO AGRIHIRE.jpeg';
const _animationAsset = 'assets/videos/ANIMATION.mp4';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VideoPlayerController _videoController;
  late final Future<void> _videoInitialization;
  bool _videoListenerAttached = false;
  bool _hasFinished = false;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(_animationAsset);
    _videoInitialization = _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    await _videoController.initialize();
    await _videoController.setLooping(false);
    await _videoController.setVolume(0);
    _videoController.addListener(_handleVideoProgress);
    _videoListenerAttached = true;
    await _videoController.play();
  }

  void _handleVideoProgress() {
    if (_videoController.value.isCompleted) _finish();
  }

  void _finish() {
    if (!mounted || _hasFinished) return;
    _hasFinished = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    if (_videoListenerAttached) {
      _videoController.removeListener(_handleVideoProgress);
    }
    unawaited(_videoController.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF2),
      body: FutureBuilder<void>(
        future: _videoInitialization,
        builder: (context, snapshot) {
          final videoReady =
              snapshot.connectionState == ConnectionState.done &&
              !snapshot.hasError &&
              _videoController.value.isInitialized;
          final logoSize = (MediaQuery.sizeOf(context).width - 48).clamp(
            0.0,
            320.0,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              if (videoReady)
                _buildVideoBackground()
              else
                const ColoredBox(color: Color(0xFFFFFCF2)),
              if (videoReady)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x22000000),
                        Color(0x55000000),
                        Color(0x33000000),
                      ],
                    ),
                  ),
                ),
              Center(
                child: Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFCF2),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    _logoAsset,
                    width: logoSize,
                    height: logoSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              if (snapshot.hasError)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 40,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'The intro animation could not be played.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF18251B)),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _finish,
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVideoBackground() {
    final size = _videoController.value.size;
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: VideoPlayer(_videoController),
      ),
    );
  }
}
