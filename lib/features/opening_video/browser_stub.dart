import 'package:flutter/widgets.dart';

class BrowserVideo {
  BrowserVideo(Uri uri) {
    throw UnsupportedError('La reproducción web requiere un navegador.');
  }
}

class BrowserVideoScreen extends StatelessWidget {
  const BrowserVideoScreen(
    BrowserVideo video, {
    required VoidCallback onContinue,
    super.key,
  });

  @override
  Widget build(BuildContext context) =>
      throw UnsupportedError('La reproducción web requiere un navegador.');
}
