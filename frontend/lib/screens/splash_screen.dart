import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

const _logoAsset = 'assets/images/LOGO AGRIHIRE.jpeg';
const _animationAsset = 'assets/videos/ANIMATION.mp4';

// The logo drawn by the video is complete here, so the still logo takes over.
const _logoRevealAt = Duration(seconds: 7);
const _revealDuration = Duration(milliseconds: 550);
const _logoHold = Duration(seconds: 1);
const _exitDuration = Duration(milliseconds: 500);
// Longest wait for playback to start or advance, and for the whole video phase.
const _stallTimeout = Duration(seconds: 3);
const _videoTimeout = Duration(seconds: 12);

const _videoBackground = Color(0xFFF2EFDE);
const _welcomeBackground = Color(0xFFF7F9F4);
// How far the video may grow past fitting entirely on screen. Only its empty
// margins are cropped at this size, never the logo.
const _maxVideoZoom = 1.08;

/// Shows the splash above [child] and fades it away once it finishes.
class SplashTransition extends StatelessWidget {
  const SplashTransition({
    required this.showSplash,
    required this.onFinished,
    required this.child,
    super.key,
  });

  static const _splashKey = ValueKey('splash');

  final bool showSplash;
  final VoidCallback onFinished;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _exitDuration,
      // The next screen stays opaque underneath while only the splash fades.
      transitionBuilder: (child, animation) => child.key == _splashKey
          ? FadeTransition(opacity: animation, child: child)
          : child,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [?current, ...previous]),
      child: showSplash
          ? SplashScreen(key: _splashKey, onFinished: onFinished)
          : child,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: _revealDuration,
  );
  // Staggered so the video's logo and the logo card are never both solid.
  late final Animation<double> _videoOut = _reveal.drive(
    CurveTween(curve: const Interval(0, 0.65, curve: Curves.easeOut)),
  );
  late final Animation<double> _logoIn = _reveal.drive(
    CurveTween(curve: const Interval(0.35, 1, curve: Curves.easeInOut)),
  );
  VideoPlayerController? _video;
  Timer? _stallTimer;
  Timer? _videoTimer;
  Timer? _finishTimer;
  Duration _position = Duration.zero;
  bool _started = false;
  bool _videoReady = false;
  bool _revealingLogo = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
      return;
    }
    _restartStallTimer();
    _videoTimer = Timer(_videoTimeout, _revealLogo);
    final video = VideoPlayerController.asset(_animationAsset);
    _video = video;
    unawaited(_playVideo(video));
  }

  Future<void> _playVideo(VideoPlayerController video) async {
    try {
      await video.initialize();
      if (!mounted || _revealingLogo || _finished) return;
      // Muted playback is what lets browsers autoplay.
      await video.setVolume(0);
      if (!mounted) return;
      video.addListener(_handleVideoProgress);
      setState(() => _videoReady = true);
      _restartStallTimer();
      await video.play();
    } on Object {
      // Any playback failure falls back to the logo.
      _revealLogo();
    }
  }

  void _restartStallTimer() {
    _stallTimer?.cancel();
    _stallTimer = Timer(_stallTimeout, _revealLogo);
  }

  void _handleVideoProgress() {
    if (_revealingLogo || _finished) return;
    final value = _video!.value;
    if (value.hasError ||
        value.isCompleted ||
        value.position >= _logoRevealAt) {
      _revealLogo();
    } else if (value.position > _position) {
      _position = value.position;
      _restartStallTimer();
    }
  }

  void _revealLogo() {
    if (!mounted || _revealingLogo || _finished) return;
    _revealingLogo = true;
    _stallTimer?.cancel();
    _videoTimer?.cancel();
    _reveal.forward();
    _finishTimer = Timer(_revealDuration + _logoHold, _finish);
  }

  void _finish() {
    if (!mounted || _finished) return;
    _finished = true;
    _cancelTimers();
    unawaited(_video?.pause());
    widget.onFinished();
  }

  void _cancelTimers() {
    _stallTimer?.cancel();
    _videoTimer?.cancel();
    _finishTimer?.cancel();
  }

  @override
  void dispose() {
    _cancelTimers();
    _video?.removeListener(_handleVideoProgress);
    unawaited(_video?.dispose());
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _reveal,
            builder: (context, _) => ColoredBox(
              color: Color.lerp(
                _videoBackground,
                _welcomeBackground,
                _reveal.value,
              )!,
            ),
          ),
          if (_videoReady)
            FadeTransition(
              opacity: ReverseAnimation(_videoOut),
              child: ScaleTransition(
                scale: Tween<double>(begin: 1, end: 0.92).animate(_videoOut),
                child: _SplashVideo(_video!),
              ),
            ),
          Center(
            child: FadeTransition(
              opacity: _logoIn,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1).animate(_logoIn),
                child: _buildLogoCard(context),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.85),
                    foregroundColor: const Color(0xFF245C35),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Skip'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoCard(BuildContext context) {
    final logoSize = (MediaQuery.sizeOf(context).shortestSide - 48).clamp(
      0.0,
      320.0,
    );
    return Container(
      key: const ValueKey('splash-logo'),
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
    );
  }
}

/// Covers the screen as far as it can without cutting off the video's logo,
/// blending any remaining edges into the background.
class _SplashVideo extends StatelessWidget {
  const _SplashVideo(this.controller);

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        final source = controller.value.size;
        if (source.isEmpty) return const SizedBox.shrink();
        final widthScale = screen.width / source.width;
        final heightScale = screen.height / source.height;
        final size =
            source *
            math.min(
              math.max(widthScale, heightScale),
              math.min(widthScale, heightScale) * _maxVideoZoom,
            );
        return ClipRect(
          child: OverflowBox(
            minWidth: size.width,
            maxWidth: size.width,
            minHeight: size.height,
            maxHeight: size.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoPlayer(controller),
                if (size.height < screen.height - 1) ...[
                  _edgeBlend(Alignment.topCenter),
                  _edgeBlend(Alignment.bottomCenter),
                ],
                if (size.width < screen.width - 1) ...[
                  _edgeBlend(Alignment.centerLeft),
                  _edgeBlend(Alignment.centerRight),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _edgeBlend(Alignment edge) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: edge,
          end: -edge,
          colors: [_videoBackground, _videoBackground.withValues(alpha: 0)],
          stops: const [0, 0.12],
        ),
      ),
    );
  }
}
