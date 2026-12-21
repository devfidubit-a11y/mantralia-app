import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'continue_overlay.dart';

class BrowserVideo {
  BrowserVideo(Uri uri)
    : element = (web.HTMLVideoElement()
        ..src = uri.toString()
        ..preload = 'auto'
        ..playsInline = true
        ..controls = true
        ..muted = false
        ..volume = 1) {
    element.style
      ..width = '100%'
      ..height = '100%'
      ..objectFit = 'contain';
    // Call play during the Splash button's browser gesture, before navigation.
    firstPlay = play();
  }

  final web.HTMLVideoElement element;
  late final Future<bool> firstPlay;

  Future<bool> play() async {
    try {
      await element.play().toDart;
      return true;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    element.pause();
    element.removeAttribute('src');
    element.load();
  }
}

class BrowserVideoScreen extends StatefulWidget {
  const BrowserVideoScreen(this.video, {required this.onContinue, super.key});

  final BrowserVideo video;
  final VoidCallback onContinue;

  @override
  State<BrowserVideoScreen> createState() => _BrowserVideoScreenState();
}

class _BrowserVideoScreenState extends State<BrowserVideoScreen> {
  late Future<bool> playback = widget.video.firstPlay;

  @override
  void dispose() {
    widget.video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      fit: StackFit.expand,
      children: [
        HtmlElementView.fromTagName(
          tagName: 'div',
          onElementCreated: (host) =>
              (host as web.HTMLDivElement).appendChild(widget.video.element),
        ),
        FutureBuilder<bool>(
          future: playback,
          builder: (context, snapshot) => OpeningVideoContinueOverlay(
            onContinue: () {
              widget.video.element.pause();
              widget.onContinue();
            },
            status: snapshot.data != false
                ? null
                : widget.video.element.error != null
                ? const Text(
                    'El video no está disponible en este momento.',
                    textAlign: TextAlign.center,
                  )
                : OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.black,
                    ),
                    onPressed: () {
                      final next = widget.video.play();
                      setState(() => playback = next);
                    },
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Reproducir con sonido'),
                  ),
          ),
        ),
      ],
    ),
  );
}
