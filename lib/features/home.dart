import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'practice.dart';
import '../l10n/app_text.dart';

const _image = Practice(
  id: "u3BrS",
  category: "5 MIN · GUÍA ESCRITA",
  title: "La imagen del día",
  guideTitle: "La imagen del día",
  description: "Describe una imagen y lo que asocias con ella.",
  image: "assets/images/mood-image.webp",
  stages: [
    (
      "01",
      "Elige una imagen que te haya llamado la atención hoy: algo que viste, un color, una cara.",
    ),
    ("02", "Descríbela con detalle, sin interpretarla."),
    (
      "03",
      "Anota qué notas al verla: una emoción, una sensación o ninguna diferencia.",
    ),
    ("04", "Quédate con la imagen, sin exigir una conclusión."),
  ],
);

const _step = Practice(
  id: "XGFJK",
  category: "5 MIN · GUÍA ESCRITA",
  title: "Primer paso de 5 minutos",
  guideTitle: "Primer paso de 5 minutos",
  description: "Cinco minutos, no el proyecto entero.",
  image: "assets/images/mood-first-step.webp",
  stages: [
    ("01", "Elige la tarea. Pon cinco minutos en el temporizador."),
    (
      "02",
      "Siéntate y empieza por lo más pequeño: abrir, escribir el título, leer la primera línea.",
    ),
    (
      "03",
      "Cuando suene el temporizador, decide si sigues o paras. Las dos opciones valen.",
    ),
    ("04", "Puedes retomarlo con un paso pequeño."),
  ],
);

const _compassion = Practice(
  id: "LryAK",
  category: "5 MIN · GUÍA ESCRITA",
  title: "Compasión breve",
  guideTitle: "Compasión breve",
  description:
      "Escribe una frase respetuosa sobre una dificultad que hayas tenido.",
  image: "assets/images/mood-compassion.webp",
  stages: [
    ("01", "Piensa en algo que te estás reprochando."),
    ("02", "Imagina que te lo cuenta alguien que quieres. ¿Qué le dirías?"),
    ("03", "Ahora dítelo a ti, con las mismas palabras."),
    ("04", "Puedes reconocer lo ocurrido y tratarte con respeto."),
    (
      "05",
      "Elige una frase que te resulte creíble, como «Puedo probar otra vez».",
    ),
  ],
);

const _writing = Practice(
  id: "G7btS",
  category: "3 MIN · GUÍA ESCRITA",
  title: "Escribir durante tres minutos",
  guideTitle: "Escribir durante tres minutos",
  description: "Escribe una frase que quieras recordar.",
  image: "assets/images/mood-writing.webp",
  stages: [
    (
      "01",
      "Escribe durante tres minutos sin parar y sin borrar. Si no sabes qué escribir, escribe «no sé qué escribir» y sigue.",
    ),
    (
      "02",
      "No necesitas encontrar una buena idea. Puedes anotar las palabras que se te ocurran.",
    ),
    (
      "03",
      "Cuando termines, subraya una frase. No la mejores: solo reconócela.",
    ),
    ("04", "Esa frase puede servirte para elegir una acción."),
  ],
);

const _close = Practice(
  id: "jiJ2T",
  category: "3 MIN · GUÍA ESCRITA",
  title: "Cerrar el día",
  guideTitle: "Cerrar el día",
  description: "Haz esta práctica antes de acostarte, en un lugar seguro.",
  image: "assets/images/mood-close.webp",
  stages: [("01", "Escribe una cosa que hiciste hoy.")],
);

const _moods = [
  ('En calma', '5 min', 'leaf', Color(0xFFCDE4D8), Color(0xFF255747), _image),
  ('Con energía', '5 min', 'sun', Color(0xFFF0E7C6), Color(0xFF66582B), _step),
  (
    'Con estrés',
    '1 min',
    'wind',
    Color(0xFFD4E6E8),
    Color(0xFF32565D),
    welcomeMinutePractice,
  ),
  (
    'Triste',
    '5 min',
    'cloud-rain',
    Color(0xFFDCE6EE),
    Color(0xFF3F596B),
    _compassion,
  ),
  (
    'Con cansancio',
    '5 min',
    'moon',
    Color(0xFFE8E2EF),
    Color(0xFF554F68),
    welcomeBodyPractice,
  ),
  (
    'No sé aún',
    '3 min',
    'circle-help',
    Color(0xFFE1EBDF),
    Color(0xFF405C47),
    _writing,
  ),
];

const _activities = [
  ('Parar un momento', 'pause', welcomeMinutePractice),
  ('Empezar una tarea', 'play', _step),
  ('Anotar lo que pienso', 'pen-line', _writing),
  ('Cerrar el día', 'moon', _close),
];

class MoodScreen extends StatelessWidget {
  const MoodScreen({
    super.key,
    required this.preferences,
    this.byActivity = false,
  });
  final Preferences preferences;
  final bool byActivity;

  void _open(BuildContext context, Practice practice) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          WrittenGuide(practice: practice, preferences: preferences),
    ),
  );

  @override
  Widget build(BuildContext context) => ScreenFrame(
    color: const Color(0xFFF0F5F3),
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (byActivity)
          PrimaryButton(
            'No sé · Empezar con 1 minuto',
            onPressed: () => _open(context, welcomeMinutePractice),
          )
        else
          PrimaryButton(
            'Elegir por actividad',
            onPressed: () => Navigator.pushNamed(context, '/mood/activity'),
          ),
        SecondaryButton(
          'Ver todas las prácticas',
          onPressed: () => Navigator.pushNamed(context, '/meditations'),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: LayoutBuilder(
            builder: (context, bar) => Stack(
              alignment: Alignment.center,
              children: [
                // The mark stays pinned to the bar's center; the title and
                // the back button float around it.
                Center(
                  child: SvgPicture.asset(
                    'assets/brand/mark-light.svg',
                    width: 28,
                    height: 28,
                    excludeFromSemantics: true,
                  ),
                ),
                Positioned(
                  left: 0,
                  child: IconButton.filledTonal(
                    tooltip: 'Volver',
                    icon: _glyph('chevron-left', ink),
                    onPressed: () {
                      final nav = Navigator.of(context);
                      if (nav.canPop()) {
                        nav.pop();
                      } else {
                        nav.pushReplacementNamed('/home');
                      }
                    },
                  ),
                ),
                Positioned(
                  left: 56,
                  child: SizedBox(
                    width: (bar.maxWidth - 56 * 2 - 16).clamp(0.0, 200.0),
                    child: Text(
                      context.t('Elegir práctica'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Heading(
          byActivity ? '¿Qué quieres hacer ahora?' : '¿Cómo te sientes hoy?',
          size: 34,
        ),
        const SizedBox(height: 12),
        Text(
          byActivity ? 'Elige una opción.' : 'Elige cómo te sientes y te sugerimos una práctica. Si prefieres, puedes explorar sin responder.',
        ),
        const SizedBox(height: 16),
        if (byActivity)
          for (final (label, icon, practice) in _activities)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: surface,
                  foregroundColor: ink,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: () => _open(context, practice),
                icon: _glyph(icon, ink),
                label: Text(label, textAlign: TextAlign.center),
              ),
            )
        else
          LayoutBuilder(
            builder: (context, box) {
              final columns = MediaQuery.textScalerOf(context).scale(16) > 25
                  ? 1
                  : 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (label, duration, icon, tint, color, practice)
                      in _moods)
                    SizedBox(
                      width: (box.maxWidth - 10 * (columns - 1)) / columns,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: surface,
                          foregroundColor: ink,
                          minimumSize: const Size(0, 116),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          side: const BorderSide(color: Color(0xFFD6E2DB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => _open(context, practice),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: tint,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: _glyph(icon, color),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              duration,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    ),
  );
}

Widget _glyph(String icon, Color color) => SvgPicture.asset(
  'assets/icons/$icon.svg',
  width: 24,
  height: 24,
  excludeFromSemantics: true,
  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
);
