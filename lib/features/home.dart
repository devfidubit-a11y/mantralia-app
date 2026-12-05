import 'package:flutter/material.dart';

import '../app.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'practice.dart';

const emotions = [
  ('En calma', Icons.spa_outlined),
  ('Con energía', Icons.wb_sunny_outlined),
  ('Con estrés', Icons.bolt_outlined),
  ('Triste', Icons.water_drop_outlined),
  ('Con cansancio', Icons.bedtime_outlined),
  ('No sé aún', Icons.more_horiz_rounded),
];

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  String? emotion;
  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          'Ver prácticas para mí',
          onPressed: emotion == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Recommendations(
                      emotion: emotion!,
                      preferences: widget.preferences,
                    ),
                  ),
                ),
        ),
        SecondaryButton(
          'Explorar por mi cuenta',
          onPressed: () => openMain(context, '/home', clearHistory: true),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          onBack: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(context, '/home'),
        ),
        const SizedBox(height: 24),
        const Heading('¿Cómo te\nsientes hoy?'),
        const SizedBox(height: 16),
        const Text(
          'No tienes que sentirte de cierta manera.\nElige lo que más se parece a hoy.',
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) {
              return Column(
                children: [
                  for (final item in emotions)
                    ChoiceTile(
                      item.$1,
                      icon: item.$2,
                      selected: emotion == item.$1,
                      onTap: () => setState(() => emotion = item.$1),
                    ),
                ],
              );
            }
            final width = constraints.maxWidth;
            const positions = [
              Alignment(0, -.95),
              Alignment(.95, -.45),
              Alignment(.95, .45),
              Alignment(0, .95),
              Alignment(-.95, .45),
              Alignment(-.95, -.45),
            ];
            return SizedBox(
              height: width,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final factor in [.76, .56])
                    Container(
                      width: width * factor,
                      height: width * factor,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accent.withValues(alpha: .2)),
                      ),
                    ),
                  Container(
                    width: width * .34,
                    height: width * .34,
                    decoration: BoxDecoration(
                      color: raisedSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: surface, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        emotion ?? 'Hoy me\nsiento…',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: ink, fontSize: 16),
                      ),
                    ),
                  ),
                  for (var index = 0; index < emotions.length; index++)
                    Align(
                      alignment: positions[index],
                      child: Semantics(
                        selected: emotion == emotions[index].$1,
                        child: SizedBox(
                          width: 110,
                          child: TextButton(
                            onPressed: () =>
                                setState(() => emotion = emotions[index].$1),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: emotion == emotions[index].$1
                                          ? accent
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: Icon(
                                    emotions[index].$2,
                                    color: accent,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  emotions[index].$1,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ink,
                                    fontWeight: emotion == emotions[index].$1
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          emotion == null
              ? 'Elige una emoción para ver tus prácticas.'
              : 'Hoy: $emotion',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    ),
  );
}

class Recommendations extends StatelessWidget {
  const Recommendations({
    super.key,
    required this.emotion,
    required this.preferences,
  });
  final String emotion;
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: SecondaryButton(
      'Ver todas las prácticas →',
      onPressed: () => Navigator.pushNamed(context, '/meditations'),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: 'PRÁCTICAS PARA TI',
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        const Heading('Una práctica para hoy'),
        const SizedBox(height: 12),
        Text('Hoy: $emotion'),
        const SizedBox(height: 12),
        const Text(
          'Elige una guía breve para acompañar tu emoción.\nPuedes empezar con un minuto.',
        ),
        const SizedBox(height: 24),
        for (final item in const [
          (
            'Notar mi entorno',
            'Observa tres colores y escucha dos sonidos.',
            '2 min · Guía breve',
            'assets/images/xuTVw.png',
            'EWUiK',
          ),
          (
            'Soltar la tensión',
            'Suelta la tensión de tus manos y hombros.',
            '3 min · Guía breve',
            'assets/images/AhuFw.png',
            'YF6gI',
          ),
          (
            'Una sola cosa',
            'Dedica tu atención a un solo objeto.',
            '1 min · Guía breve',
            'assets/images/d3cNyS.png',
            'bPpnA',
          ),
          (
            'Hablarme con cariño',
            'Elige una frase amable para acompañarte.',
            '3 min · Guía breve',
            'assets/images/ccHWG.png',
            'dA0v0',
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: PhotoCard(
              asset: item.$4,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => WrittenGuide(
                    practice: practiceById(item.$5),
                    preferences: preferences,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Heading(item.$1, size: 24, color: Colors.white),
                  const SizedBox(height: 10),
                  Text(item.$2, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(
                    item.$3,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
