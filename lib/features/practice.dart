import 'package:flutter/material.dart';

import '../app.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import '../l10n/app_text.dart';

class Practice {
  const Practice({
    required this.id,
    required this.category,
    required this.title,
    required this.guideTitle,
    required this.description,
    required this.image,
    required this.stages,
  });
  final String id, category, title, guideTitle, description, image;
  final List<(String, String)> stages;
}

const welcomeMinutePractice = Practice(
  id: 'wDNf0',
  category: '1 MIN · GUÍA ESCRITA',
  title: 'Un minuto antes de empezar',
  guideTitle: 'Un minuto antes de empezar',
  description: 'Respira a tu ritmo. Si notas mareo o malestar, detente.',
  image: 'assets/images/welcome-minute.webp',
  stages: [
    (
      '01  Encuentra apoyo',
      'Busca una postura cómoda y nota el contacto con el suelo o el asiento.',
    ),
    (
      '02  Elige una intención',
      'Piensa en una tarea, una conversación o tu descanso. Si quieres, ponle una palabra.',
    ),
    (
      '03  Vuelve a tu día',
      'Mira a tu alrededor. Decide si hay algo pequeño que quieras hacer hoy.',
    ),
  ],
);

const welcomeBodyPractice = Practice(
  id: 'l5pR6h',
  category: '5 MIN · GUÍA ESCRITA',
  title: 'Notar el apoyo del cuerpo',
  guideTitle: 'Notar el apoyo del cuerpo',
  description: 'Puedes detenerte en cualquier momento si algo te incomoda.',
  image: 'assets/images/welcome-body.webp',
  stages: [
    (
      '01  Acomódate',
      'Siéntate o túmbate. Puedes cerrar los ojos. Nota dónde se apoyan tus pies.',
    ),
    (
      '02  Recorre el cuerpo',
      'Lleva la atención a las piernas, el abdomen, el pecho, las manos o la cara. Observa lo que sientes.',
    ),
    (
      '03  Regresa a tu ritmo',
      'Si te distraes, vuelve al punto de apoyo. Si cerraste los ojos, ábrelos cuando quieras.',
    ),
  ],
);

const practices = <Practice>[
  Practice(
    id: "rwVgo",
    category: "MEDITACIÓN · CALMA",
    title: "Cuando piensas demasiado",
    guideTitle: "Cuando piensas demasiado",
    description: "Si sigues pensando en todo lo que falta, prueba esta guía de respiración y atención al cuerpo.",
    image: "assets/images/tAoeU.png",
    stages: [
      (
        "01  Llegar",
        "Siente el apoyo del cuerpo. Mira un punto frente a ti o cierra los ojos si te resulta cómodo.",
      ),
      (
        "02  Dar espacio",
        "Nota un pensamiento sin resolverlo. Deja que pase y vuelve a una respiración natural.",
      ),
      (
        "03  Volver al día",
        "Reconoce un sonido y mueve las manos. Elige una sola cosa a la que dar atención después.",
      ),
    ],
  ),
  Practice(
    id: "U4HwJ",
    category: "MEDITACIÓN · ENFOQUE",
    title: "Concéntrate en una sola cosa",
    guideTitle: "Volver a una sola cosa",
    description: "Si te distraes con facilidad, practica cómo atender a un sonido y retomar la atención.",
    image: "assets/images/LqvGQ.png",
    stages: [
      (
        "01  Elegir",
        "Escoge un sonido o el contacto de los pies como punto de atención.",
      ),
      (
        "02  Regresar",
        "Cuando notes que te distrajiste, vuelve al punto elegido. Ese regreso es parte de la práctica.",
      ),
      (
        "03  Continuar",
        "Mira tu entorno. Decide cuál será tu siguiente tarea y comienza por un gesto pequeño.",
      ),
    ],
  ),
  Practice(
    id: "cMJEo",
    category: "MEDITACIÓN · DESCANSO",
    title: "Termina el día descansando",
    guideTitle: "Soltar el día",
    description: "¿Terminó el día, pero sigues en alerta? Recorre el cuerpo y afloja la tensión a tu ritmo.",
    image: "assets/images/x5Pizz.png",
    stages: [
      (
        "01  Acomodarte",
        "Encuentra una postura que puedas sostener. Deja descansar las manos y afloja la mandíbula.",
      ),
      (
        "02  Dejar para mañana",
        "Si aparece un pendiente, reconócelo y vuelve al apoyo del cuerpo. No necesitas resolverlo ahora.",
      ),
      (
        "03  Descansar",
        "Permanece unas respiraciones más. Puedes terminar aquí, sin escribir ni mirar otra pantalla.",
      ),
    ],
  ),
  Practice(
    id: "O9NWx",
    category: "MEDITACIÓN · AMOR PROPIO",
    title: "Háblate con más cariño",
    guideTitle: "Hablarte con amabilidad",
    description: "Cuando te hablas con dureza, cuesta reconocer lo que necesitas. Ensaya una respuesta más amable.",
    image: "assets/images/xwYzs.png",
    stages: [
      (
        "01  Reconocer",
        "Nota cómo llegas a este momento. No hace falta cambiar lo que sientes.",
      ),
      (
        "02  Acompañarte",
        "Recuerda una dificultad pequeña. Háblate como lo harías con alguien a quien quieres.",
      ),
      (
        "03  Cuidarte",
        "Elige un gesto posible: descansar, pedir ayuda o darte más tiempo. Llévalo a tu día.",
      ),
    ],
  ),
  Practice(
    id: "EWUiK",
    category: "ORIENTACIÓN · A TU RITMO",
    title: "Volver a lo que está aquí",
    guideTitle: "Volver a lo que está aquí",
    description: "Lee cada etapa y practica a tu ritmo.",
    image: "assets/images/PTcqU.png",
    stages: [
      (
        "01  Orientarte",
        "Mira a tu alrededor y reconoce tres cosas que ves, sin prisa.",
      ),
      (
        "02  Tomar distancia",
        "Nombra la preocupación en pocas palabras. Luego siente el contacto de tus pies con el suelo.",
      ),
      (
        "03  Volver",
        "Distingue lo que puedes atender hoy. Elige un paso pequeño o decide retomarlo después.",
      ),
    ],
  ),
  Practice(
    id: "YF6gI",
    category: "SOBRECARGA · DESCANSO",
    title: "Una cosa cada vez",
    guideTitle: "Una cosa cada vez",
    description: "Lee cada etapa y practica a tu ritmo.",
    image: "assets/images/iWgjB.png",
    stages: [
      (
        "01  Parar",
        "Deja lo que tienes en las manos y encuentra una postura cómoda.",
      ),
      (
        "02  Simplificar",
        "Nombra lo que ocupa tu atención. Elige una sola cosa que necesite tu próximo paso.",
      ),
      (
        "03  Reanudar",
        "Decide una acción breve. Todo lo demás puede esperar mientras la empiezas.",
      ),
    ],
  ),
  Practice(
    id: "bPpnA",
    category: "ATENCIÓN · PRÁCTICA",
    title: "Dar un lugar a tu atención",
    guideTitle: "Dar un lugar a tu atención",
    description: "Lee cada etapa y practica a tu ritmo.",
    image: "assets/images/FKsN7.png",
    stages: [
      (
        "01  Preparar",
        "Elige una tarea pequeña y aparta una distracción que puedas mover.",
      ),
      (
        "02  Atender",
        "Dedica unas respiraciones a observar un punto. Si tu atención se va, vuelve con suavidad.",
      ),
      (
        "03  Empezar",
        "Haz el primer gesto de la tarea. Puedes continuar solo unos minutos y revisar cómo te resulta.",
      ),
    ],
  ),
  Practice(
    id: "dA0v0",
    category: "ÁNIMO · A TU RITMO",
    title: "Un gesto amable para hoy",
    guideTitle: "Un gesto amable para hoy",
    description: "Lee cada etapa y practica a tu ritmo.",
    image: "assets/images/IIhYU.png",
    stages: [
      (
        "01  Encontrar apoyo",
        "Nota el asiento y el suelo. Puedes mantener los ojos abiertos y observar el lugar donde estás.",
      ),
      (
        "02  Hacerlo pequeño",
        "Reconoce lo que necesitas sin exigirte sentirte distinto. Piensa en un gesto de cuidado posible.",
      ),
      (
        "03  Elegir",
        "Bebe agua, cambia de postura o busca compañía. Quédate con una opción que te resulte accesible.",
      ),
    ],
  ),
];

Practice practiceById(String id) => practices.firstWhere((p) => p.id == id);

class MeditationLibrary extends StatelessWidget {
  const MeditationLibrary({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: Text(
      context.t('SIN PRISA · ELIGE LA QUE TE SIRVA'),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11, letterSpacing: .8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: 'MEDITACIÓN · GUÍA ESCRITA',
          onBack: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(context, '/home'),
        ),
        const SizedBox(height: 26),
        const Heading('Una meditación para este momento'),
        const SizedBox(height: 16),
        Text(
          context.t(
            'Toca una sesión para ver sus pasos. Puedes ir directo a la práctica.',
          ),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Material(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => PracticeDetail(
                      practice: practices[i],
                      preferences: preferences,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              const [
                                'Calmar mi mente',
                                'Recuperar enfoque',
                                'Descansar mejor',
                                'Hablarme con amabilidad',
                              ][i],
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              const [
                                'Respirar y volver al cuerpo',
                                'Atender una cosa a la vez',
                                'Soltar el día antes de dormir',
                                'Practicar una voz más amable',
                              ][i],
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          practices[i].image,
                          width: 70,
                          height: 80,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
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
}

class PracticeDetail extends StatelessWidget {
  const PracticeDetail({
    super.key,
    required this.practice,
    required this.preferences,
  });
  final Practice practice;
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: PrimaryButton(
      'Comenzar mi práctica',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              WrittenGuide(practice: practice, preferences: preferences),
        ),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: practice.category.replaceFirst('MEDITACIÓN · ', ''),
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 26),
        Heading(practice.title),
        const SizedBox(height: 16),
        Text(practice.description),
        const SizedBox(height: 28),
        PhotoCard(
          asset: practice.image,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 120),
              Heading(practice.title, size: 26, color: Colors.white),
              const SizedBox(height: 14),
              Text(
                context.t('Guía escrita · Puedes pausar'),
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < practice.stages.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: raisedSurface,
                  child: Text(
                    context.t('${i + 1}'),
                    style: const TextStyle(fontSize: 13, color: accent),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    practice.stages[i].$1.substring(4),
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class WrittenGuide extends StatefulWidget {
  const WrittenGuide({
    super.key,
    required this.practice,
    required this.preferences,
  });
  final Practice practice;
  final Preferences preferences;
  @override
  State<WrittenGuide> createState() => _WrittenGuideState();
}

class _WrittenGuideState extends State<WrittenGuide> {
  late final String sessionId =
      'guide-${DateTime.now().microsecondsSinceEpoch}';
  bool saving = false;
  Practice get practice => widget.practice;
  Preferences get preferences => widget.preferences;

  Future<void> finishPractice() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await preferences.actions.completePractice(sessionId, practice.id);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                PracticeClose(preferences: preferences, practice: practice),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t(
                'No pudimos registrar la práctica. Puedes reintentar sin perder tu guía.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    color: practiceBackground,
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          'Terminé mi práctica',
          light: true,
          busy: saving,
          onPressed: saving ? null : finishPractice,
        ),
        const SizedBox(height: 20),
        Text(
          context.t('GUÍA ESCRITA · SIN PRISA'),
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 11, letterSpacing: 1),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: practice.category,
          light: true,
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 1.8,
            child: Image.asset(
              practice.image,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Heading(practice.guideTitle),
        const SizedBox(height: 24),
        for (final stage in practice.stages) ...[
          Text(
            stage.$1,
            style: const TextStyle(
              color: Color(0xFFC4B9FF),
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(stage.$2, style: const TextStyle(color: ink, height: 1.6)),
          const SizedBox(height: 28),
        ],
      ],
    ),
  );
}

class PracticeClose extends StatefulWidget {
  const PracticeClose({super.key, required this.preferences, this.practice});
  final Preferences preferences;
  final Practice? practice;
  @override
  State<PracticeClose> createState() => _PracticeCloseState();
}

class _PracticeCloseState extends State<PracticeClose> {
  String? feeling;
  final note = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() => saving = true);
    final now = DateTime.now();
    try {
      await widget.preferences.saveEntry(
        JournalEntry(
          id: '${now.microsecondsSinceEpoch}',
          practice: (widget.practice ?? practices.first).guideTitle,
          note: note.text.trim(),
          createdAt: now,
          feeling: feeling,
        ),
      );
      if (mounted) {
        openMain(context, '/home', clearHistory: true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t(
                'No pudimos guardar tu nota. Tu texto sigue aquí; puedes volver a intentarlo.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton('Guardar en mi diario', onPressed: save, busy: saving),
        SecondaryButton(
          'Terminar sin registrar',
          onPressed: () => openMain(context, '/home', clearHistory: true),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: 'CIERRE DE MEDITACIÓN',
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        const Heading('Llévate esta pausa\na tu día.'),
        const SizedBox(height: 16),
        Text(
          context.t(
            'Una palabra, una nota o simplemente continuar. El registro es opcional.',
          ),
        ),
        const SizedBox(height: 28),
        for (final option in [
          'Me siento más tranquilo',
          'Me siento igual',
          'Fue difícil hoy',
        ])
          ChoiceTile(
            option,
            selected: feeling == option,
            onTap: () =>
                setState(() => feeling = feeling == option ? null : option),
          ),
        const SizedBox(height: 20),
        Text(
          context.t('Un paso para después'),
          style: TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: note,
          minLines: 4,
          maxLines: 8,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: 'Una idea que quieras recordar…',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.t('Solo para ti. Se guarda en este dispositivo.'),
          style: TextStyle(fontSize: 13),
        ),
      ],
    ),
  );
}
