import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/design.dart';
import 'opening_video/browser_stub.dart'
    if (dart.library.js_interop) 'opening_video/browser_web.dart';
import 'opening_video/continue_overlay.dart';

const _route = '/intro-video';
final _videoUri = Uri.parse(
  'https://pub-e8fb4497d3ac43faabe0a7303ff33f3f.r2.dev/miedo.mp4',
);

class _OpeningVideoArgs {
  const _OpeningVideoArgs(this.next, this.webVideo);
  final String next;
  final BrowserVideo? webVideo;
}

class _BrowserOpeningVideo extends StatefulWidget {
  const _BrowserOpeningVideo(this.args);
  final _OpeningVideoArgs args;

  @override
  State<_BrowserOpeningVideo> createState() => _BrowserOpeningVideoState();
}

class _BrowserOpeningVideoState extends State<_BrowserOpeningVideo> {
  late final video = widget.args.webVideo ?? BrowserVideo(_videoUri);

  @override
  Widget build(BuildContext context) => BrowserVideoScreen(
    video,
    onContinue: () => Navigator.pushReplacementNamed(context, widget.args.next),
  );
}

class OpeningVideoScreen extends StatefulWidget {
  const OpeningVideoScreen({super.key, required this.nextRoute});

  static void open(BuildContext context, String next) {
    final video = kIsWeb ? BrowserVideo(_videoUri) : null;
    Navigator.pushReplacementNamed(
      context,
      _route,
      arguments: _OpeningVideoArgs(next, video),
    );
  }

  static Widget forRoute(Object? arguments) {
    final args = arguments is _OpeningVideoArgs
        ? arguments
        : const _OpeningVideoArgs('/welcome', null);
    return kIsWeb
        ? _BrowserOpeningVideo(args)
        : OpeningVideoScreen(nextRoute: args.next);
  }

  final String nextRoute;

  @override
  State<OpeningVideoScreen> createState() => _OpeningVideoScreenState();
}

class _OpeningVideoScreenState extends State<OpeningVideoScreen> {
  late final player = VideoPlayerController.networkUrl(_videoUri);
  bool loadFailed = false;
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    unawaited(load());
  }

  Future<void> load() async {
    try {
      await player.initialize().timeout(const Duration(seconds: 12));
      if (mounted && !leaving) await player.play();
    } catch (_) {
      if (mounted) setState(() => loadFailed = true);
    }
  }

  Future<void> togglePlayback() async {
    try {
      if (player.value.isPlaying) {
        await player.pause();
      } else {
        if (player.value.isCompleted) await player.seekTo(Duration.zero);
        if (mounted && !leaving) await player.play();
      }
    } catch (_) {
      if (mounted) setState(() => loadFailed = true);
    }
  }

  Future<void> toggleSound() async {
    try {
      await player.setVolume(player.value.volume == 0 ? 1 : 0);
    } catch (_) {
      if (mounted) setState(() => loadFailed = true);
    }
  }

  void continueFlow() {
    if (leaving) return;
    leaving = true;
    if (player.value.isInitialized) {
      unawaited(player.pause().catchError((Object _) {}));
    }
    Navigator.pushReplacementNamed(context, widget.nextRoute);
  }

  @override
  void dispose() {
    unawaited(player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      builder: (context, value, _) {
        final failed = loadFailed || value.hasError;
        final ready = value.isInitialized && !failed;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (ready)
              Center(
                child: AspectRatio(
                  aspectRatio: value.aspectRatio,
                  child: VideoPlayer(player),
                ),
              ),
            OpeningVideoContinueOverlay(
              onContinue: continueFlow,
              status: ready
                  ? null
                  : failed
                  ? const Text(
                      'El video no está disponible en este momento.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    )
                  : const CircularProgressIndicator(
                      color: M3.accent,
                      semanticsLabel: 'Cargando video',
                    ),
            ),
            if (ready)
              Align(
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xE0000000)],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          color: Colors.white,
                          tooltip: value.isPlaying
                              ? 'Pausar video'
                              : 'Reproducir video',
                          onPressed: togglePlayback,
                          icon: Icon(
                            value.isPlaying ? Icons.pause : Icons.play_arrow,
                          ),
                        ),
                        IconButton(
                          color: Colors.white,
                          tooltip: value.volume == 0
                              ? 'Activar sonido'
                              : 'Silenciar',
                          onPressed: toggleSound,
                          icon: Icon(
                            value.volume == 0
                                ? Icons.volume_off
                                : Icons.volume_up,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
