import 'package:flutter/material.dart';

import 'design.dart';

/// Datos de contenido extraídos de mandala3.pen (textos y estructuras).
class PracticeItem {
  const PracticeItem({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.narrator,
    required this.format,
    required this.art,
    this.mood = 'bienestar',
    this.frequency = '528 Hz',
    this.description = '',
  });
  final String id;
  final String title;
  final String category;
  final int minutes;
  final String narrator;
  final String format;
  final String art;
  final String mood;
  final String frequency;
  final String description;

  String get meta => '$minutes min · $narrator';
  String get detailMeta => '$minutes min · $format';
}

const practices = <PracticeItem>[
  PracticeItem(
    id: 'abrirse',
    title: 'Abrirse para recibir',
    category: 'DESTACADA',
    minutes: 8,
    narrator: 'Serena',
    format: 'Meditación guiada',
    art: 'practice_featured',
    mood: 'abundancia',
    frequency: 'Theta · 528 Hz',
    description:
        'Respira, abre las palmas y date permiso de recibir lo que ya viene.',
  ),
  PracticeItem(
    id: 'oportunidades',
    title: 'Reconocer oportunidades',
    category: 'PROSPERIDAD',
    minutes: 10,
    narrator: 'Clara',
    format: 'Visualización guiada',
    art: 'practice_1',
    mood: 'prosperidad',
    description:
        'Mira a tu alrededor con atención amable y nombra tres puertas abiertas.',
  ),
  PracticeItem(
    id: 'afirmacion',
    title: 'Afirmación de prosperidad',
    category: 'PROSPERIDAD',
    minutes: 8,
    narrator: 'Clara',
    format: 'Afirmaciones guiadas',
    art: 'practice_2',
    mood: 'prosperidad',
    description: 'Repite en voz baja una frase que sostenga tu confianza.',
  ),
  PracticeItem(
    id: 'merecimiento',
    title: 'Habitar el merecimiento',
    category: 'ABUNDANCIA',
    minutes: 12,
    narrator: 'Serena',
    format: 'Meditación guiada',
    art: 'practice_3',
    mood: 'abundancia',
    description:
        'Deja que la sensación de suficiencia baje por los hombros y la respiración.',
  ),
  PracticeItem(
    id: 'accion',
    title: 'Prosperidad en acción',
    category: 'PROSPERIDAD',
    minutes: 7,
    narrator: 'Clara',
    format: 'Visualización guiada',
    art: 'practice_4',
    mood: 'prosperidad',
    description: 'Elige un paso pequeño y concreto que puedas dar hoy.',
  ),
  PracticeItem(
    id: 'calma_ruido',
    title: 'Calma para pensamientos repetitivos',
    category: 'BIENESTAR',
    minutes: 5,
    narrator: 'Serena',
    format: 'Respiración guiada',
    art: 'plan_baja',
    mood: 'bienestar',
    description:
        'Cuenta cuatro al inhalar y seis al exhalar hasta que el ruido baje.',
  ),
  PracticeItem(
    id: 'gratitud',
    title: 'Gratitud que expande',
    category: 'BIENESTAR',
    minutes: 6,
    narrator: 'Serena',
    format: 'Meditación guiada',
    art: 'plan_1',
    mood: 'bienestar',
    description: 'Recorre tres cosas sencillas que hoy te sostuvieron.',
  ),
  PracticeItem(
    id: 'soltar_dia',
    title: 'Soltar el día para dormir',
    category: 'BIENESTAR',
    minutes: 12,
    narrator: 'Clara',
    format: 'Relajación guiada',
    art: 'plan_3',
    mood: 'bienestar',
    description: 'Suelta el cuerpo por zonas y entrega lo que quedó pendiente.',
  ),
  PracticeItem(
    id: 'despertar',
    title: 'Calma al despertar',
    category: 'BIENESTAR',
    minutes: 9,
    narrator: 'Serena',
    format: 'Meditación guiada',
    art: 'plan_1',
    mood: 'bienestar',
    description:
        'Abre los ojos despacio y estira el cuerpo antes de mirar el móvil.',
  ),
];

PracticeItem practiceById(String id) =>
    practices.firstWhere((p) => p.id == id, orElse: () => practices.first);

final queueItems = <PracticeItem>[
  practices[0],
  practices[1],
  practices[2],
  practices[5],
  practices[6],
  practices[7],
];

class MirrorHour {
  const MirrorHour(
    this.time,
    this.theme,
    this.headline,
    this.code,
    this.affirmation,
    this.gesture,
  );
  final String time;
  final String theme;
  final String headline;
  final String code;
  final String affirmation;
  final String gesture;
}

const mirrorHours = <MirrorHour>[
  MirrorHour('00:00', 'Duelos y Paz', 'Hora de soltarlo todo',
      'Código sagrado 000 · 432 Hz', 'YO SOY paz profunda. Dejo ir el día con amor y me entrego a un descanso sagrado y reparador.', 'Cierra los ojos, exhala todo el aire largo por la boca y siente cómo tu cuerpo se afloja.'),
  MirrorHour('01:01', 'Salud y Bienestar', 'Si aún estás despierto...',
      'Código sagrado 111 · 528 Hz', 'YO SOY mi propio refugio. Mi cuerpo sabe cómo sanar y renovar cada célula en el silencio de la noche.', 'Apoya suavemente tu mano derecha sobre el pecho y siente el calor reconfortante de tu propia palma.'),
  MirrorHour('02:02', 'Salud y Bienestar', 'Deja de luchar',
      'Código sagrado 222 · 174 Hz', 'YO SOY serenidad absoluta. Confío en los ritmos naturales de mi vida y suelto toda necesidad de control.', 'Separa los dientes, suelta la lengua del paladar y deja caer el peso de la cabeza en la almohada.'),
  MirrorHour('03:03', 'Salud y Bienestar', 'Calma en la sombra',
      'Código sagrado 333 · 396 Hz', 'YO SOY calma en medio de la noche. Mi mente se aquieta y mi ser descansa en absoluta protección.', 'Inhala despacio en 4 segundos, retén 2 segundos y exhala con un suave suspiro de alivio.'),
  MirrorHour('04:04', 'Desbloqueo y Poder', 'Tu fuerza intacta',
      'Código sagrado 444 · 432 Hz', 'YO SOY fortaleza silenciosa. Nada de lo que he vivido me quita la capacidad de florecer con nueva luz.', 'Rota suavemente los hombros hacia atrás una vez y siente la fortaleza en tu columna.'),
  MirrorHour('05:05', 'Desbloqueo y Poder', 'Página en blanco',
      'Código sagrado 555 · 528 Hz', 'YO SOY vida, luz y vitalidad. Hoy elijo mirarme con compasión y avanzar seguro.', 'Estira los brazos hacia los lados como abriendo las puertas a un nuevo día lleno de bien.'),
  MirrorHour('06:06', 'Amor y Relaciones', 'Antes de la prisa...',
      'Código sagrado 666 · 639 Hz', 'YO SOY el dueño de mi paz. Camino por este día a mi propio ritmo, centrado, lúcido y en armonía.', 'Toma dos respiraciones profundas por la nariz y sonríe agradeciendo un nuevo amanecer.'),
  MirrorHour('07:07', 'Prosperidad y Creación', 'Vas a brillar a tu manera',
      'Código sagrado 777 · 528 Hz', 'YO SOY claridad y certeza. Mis decisiones de hoy nacen de mi sabiduría y me abren caminos de bien.', 'Eleva la mirada suavemente 45 grados por 5 segundos y estira el cuello con serenidad.'),
  MirrorHour('08:08', 'Prosperidad y Creación', 'Recuerda tu valor',
      'Código sagrado 888 · 888 Hz', 'YO SOY abundancia en gratitud. Merezco lo bueno, creo cosas valiosas y la vida me sostiene con generosidad.', 'Abre las palmas de tus manos hacia arriba sobre tus rodillas y siente la disposición de recibir.'),
  MirrorHour('09:09', 'Desbloqueo y Poder', 'Una cosa a la vez',
      'Código sagrado 999 · 741 Hz', 'YO SOY presencia lúcida. Dedico mi atención a lo que construye mi bienestar y corto toda dispersión.', 'Une suavemente la yema del pulgar con el índice de tu mano dominante y siente tu centro.'),
  MirrorHour('10:10', 'Salud y Bienestar', 'No te creas todo el ruido',
      'Código sagrado 1010 · 528 Hz', 'YO SOY la calma que observa mis pensamientos. Elijo creer en mi capacidad y en mi fuerza interior.', 'Inhala profundo expandiendo el abdomen y siente cómo te enraízas con firmeza en el presente.'),
  MirrorHour('11:11', 'Prosperidad y Creación', 'El universo te sonríe',
      'Código sagrado 1111 · 528 Hz', 'YO SOY merecedor de todo lo bueno. Mi corazón está abierto y la vida me bendice.', 'Pon tu mano derecha en el centro de tu pecho, sonríe con gratitud y siente la emoción en tu corazón.'),
  MirrorHour('12:12', 'Amor y Relaciones', 'Pausa de mediodía',
      'Código sagrado 1212 · 639 Hz', 'YO SOY equilibrio constante. En medio del ajetreo del día, elijo habitar mi propia serenidad.', 'Despega la espalda del respaldo, alinea tu columna erguida y suelta el aire despacio.'),
  MirrorHour('13:13', 'Desbloqueo y Poder', 'No cargues de más',
      'Código sagrado 1313 · 417 Hz', 'YO SOY libre de resentimientos. Transformo cualquier molestia en aprendizaje y sigo ligero de equipaje.', 'Haz un bostezo suave o gira el cuello en círculos lentos para liberar la carga acumulada.'),
  MirrorHour('14:14', 'Prosperidad y Creación', 'Lo estás haciendo bien',
      'Código sagrado 1414 · 528 Hz', 'YO SOY perseverancia y confianza. Cada pequeño paso que doy con amor da grandes frutos a su tiempo.', 'Apoya ambos pies firmes sobre el piso y siente el apoyo seguro de la tierra bajo de ti.'),
  MirrorHour('15:15', 'Salud y Bienestar', 'Tu cuerpo pide un respiro',
      'Código sagrado 1515 · 432 Hz', 'YO SOY descanso y bienestar. Escucho a mi cuerpo, le doy pausa y recargo mi energía con amor.', 'Inhala dos veces seguidas por la nariz (una honda + una corta) y suelta todo el aire por la boca de golpe.'),
  MirrorHour('16:16', 'Duelos y Paz', 'Esto también pasará',
      'Código sagrado 1616 · 639 Hz', 'YO SOY paciencia y sabiduría. Confío en que las dificultades de hoy son la base de mi crecimiento de mañana.', 'Pasa suavemente las yemas de tus dedos por tu frente y siente cómo se suavizan los gestos de tu cara.'),
  MirrorHour('17:17', 'Prosperidad y Creación', 'Ya hiciste suficiente',
      'Código sagrado 1717 · 528 Hz', 'YO SOY suficiente. Agradezco lo que pude lograr hoy y me doy permiso de cerrar mis labores en paz.', 'Abraza tus propios brazos unos segundos en señal de gratitud y reconocimiento hacia ti mismo.'),
  MirrorHour('18:18', 'Amor y Relaciones', 'Es hora de volver a ti',
      'Código sagrado 1818 · 432 Hz', 'YO SOY amor y calidez en mi hogar. Dejo atrás las exigencias del día y habito mi refugio de paz.', 'Quítate los zapatos, siente el piso bajo tus pies descalzos y respira profundo agradeciendo tu hogar.'),
  MirrorHour('19:19', 'Amor y Relaciones', '¿Por qué darías gracias?',
      'Código sagrado 1919 · 639 Hz', 'YO SOY un corazón agradecido. Encontrar la belleza en lo simple llena mi vida de verdadera riqueza.', 'Cierra los ojos y revive mentalmente el momento más bonito o tranquilo que tuviste hoy.'),
  MirrorHour('20:20', 'Salud y Bienestar', 'Empieza a apagar el ruido',
      'Código sagrado 2020 · 432 Hz', 'YO SOY quietud que abraza mi noche. Desacelero mis pensamientos y preparo mi ser para el descanso.', 'Bebe un sorbo de agua despacio, sintiendo la calma que entra en tu cuerpo.'),
  MirrorHour('21:21', 'Duelos y Paz', 'No te duermas con enojo',
      'Código sagrado 2121 · 396 Hz', 'YO SOY perdón y libertad. Suelto el peso de los juicios y me quedo solo con el amor y la paz.', 'Exhala largamente con un suspiro profundo y siente cómo se abre el centro de tu pecho.'),
  MirrorHour('22:22', 'Duelos y Paz', 'Ya hiciste todo lo posible',
      'Código sagrado 2222 · 528 Hz', 'YO SOY paz infinita. Suelto el control de todo lo que existe y me entrego a un sueño bendecido y profundo.', 'Acuéstate en la cama, cierra los ojos y siente cómo la gravedad sostiene tu peso sin esfuerzo.'),
  MirrorHour('23:23', 'Salud y Bienestar', 'Buenas noches, alma valiente',
      'Código sagrado 2323 · 174 Hz', 'YO SOY protegido, amado y restaurado en mi descanso. Duermo en profunda paz para despertar renovado.', 'Cruza tus manos suavemente sobre tu pecho y siente tu respiración arrullándote hacia el sueño.'),
];

MirrorHour mirrorHourFor(String time) =>
    mirrorHours.firstWhere((h) => h.time == time, orElse: () => mirrorHours[11]);

class MethodRoute {
  const MethodRoute(
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.minutes, [
    this.note = '',
  ]);
  final String title;
  final String subtitle;
  final String icon;
  final Color color;
  final int minutes;
  final String note;
}

const chakraRoutes = [
  MethodRoute('Raíz', 'Seguridad · 396 Hz', 'spa', M3.rose, 8),
  MethodRoute('Sacro', 'Creatividad · 417 Hz', 'water_drop', M3.gold, 8),
  MethodRoute('Plexo solar', 'Confianza · 528 Hz', 'wb_sunny', M3.gold, 10),
  MethodRoute('Corazón', 'Apertura · 639 Hz', 'favorite', M3.mint, 10),
  MethodRoute('Garganta', 'Expresión · 741 Hz', 'chat_bubble', M3.accent, 8),
  MethodRoute('Tercer ojo', 'Claridad · 852 Hz', 'visibility', M3.accent, 9),
  MethodRoute('Corona', 'Propósito · 963 Hz', 'workspace_premium', M3.gold, 12),
];

const frequencyRoutes = [
  MethodRoute(
    '432 Hz',
    'Calma y presencia · 12 min',
    'graphic_eq',
    M3.accent,
    12,
  ),
  MethodRoute(
    '528 Hz',
    'Gratitud y expansión · 10 min',
    'waves',
    M3.gold,
    10,
  ),
  MethodRoute(
    'Theta',
    'Visualización profunda · 18 min',
    'neurology',
    M3.mint,
    18,
  ),
  MethodRoute(
    'Delta',
    'Descanso y sueño · 30 min',
    'bedtime',
    M3.rose,
    30,
  ),
];

const lunarRoutes = [
  MethodRoute('Luna nueva', 'Definir una intención', 'dark_mode', M3.accent, 6),
  MethodRoute(
    'Cuarto creciente',
    'Sostén una acción',
    'trending_up',
    M3.mint,
    6,
  ),
  MethodRoute(
    'Luna llena',
    'Reconoce lo que avanzó',
    'brightness_7',
    M3.gold,
    6,
  ),
  MethodRoute('Menguante', 'Suelta y ajusta', 'dark_mode', M3.rose, 6),
];

class MethodInfo {
  const MethodInfo({
    required this.id,
    required this.title,
    required this.eyebrow,
    required this.subtitle,
    required this.hero,
    required this.routes,
    required this.tint,
    this.path,
    this.badgeIcon = 'star',
  });
  final String id;
  final String title;
  final String eyebrow;
  final String subtitle;
  final String hero;
  final List<MethodRoute> routes;
  final Color tint;
  final String? path;
  final String badgeIcon;
}

const methods = <MethodInfo>[
  MethodInfo(
    id: 'chakras',
    title: 'Alinea atención, cuerpo\ny propósito.',
    eyebrow: '7 CENTROS · 7 SESIONES',
    subtitle:
        'Pausas de respiración y atención inspiradas en los siete centros.',
    hero: 'chakras_hero',
    routes: chakraRoutes,
    tint: Color(0xFF444770),
    path: '/chakras',
  ),
  MethodInfo(
    id: 'frecuencias',
    title: 'Elige la frecuencia\npara este momento.',
    eyebrow: 'SONIDO CON INTENCIÓN',
    subtitle:
        'Paisajes sonoros organizados por propósito, duración y tipo de práctica.',
    hero: 'freq_hero',
    routes: frequencyRoutes,
    tint: Color(0xFF3B6260),
    path: '/frequencies',
  ),
  MethodInfo(
    id: 'lunar',
    title: 'Observa el ciclo.\nElige tu movimiento.',
    eyebrow: 'FASES E INTENCIÓN',
    subtitle:
        'Usa cada fase como una pausa simbólica para iniciar, sostener, agradecer o soltar.',
    hero: 'lunar_hero',
    routes: lunarRoutes,
    tint: Color(0xFF684D47),
    path: '/lunar',
  ),
  MethodInfo(
    id: 'silva',
    title: 'Tu pantalla mental',
    eyebrow: 'INSPIRADO EN JOSÉ SILVA',
    subtitle: 'Sesión 6 · Visualización guiada · 12 min',
    hero: 'silva_hero',
    routes: [],
    tint: Color(0xFF3C536C),
    path: '/silva',
    badgeIcon: 'psychology',
  ),
  MethodInfo(
    id: 'sintergica',
    title: 'Observador\nsintérgico',
    eyebrow: 'TEORÍA SINTÉRGICA',
    subtitle: 'Pausas para ordenar la atención y elegir un paso posible.',
    hero: 'signals_hero',
    routes: frequencyRoutes,
    tint: Color(0xFF444770),
  ),
];

MethodInfo methodById(String id) =>
    methods.firstWhere((m) => m.id == id, orElse: () => methods.first);

class ProgramDay {
  const ProgramDay(this.day, this.title, this.minutes);
  final int day;
  final String title;
  final int minutes;
}

class ProgramWeek {
  const ProgramWeek(
    this.number,
    this.etapa,
    this.title,
    this.description,
    this.days,
  );
  final int number;
  final String etapa;
  final String title;
  final String description;
  final List<ProgramDay> days;
}

const dispensaWeeks = <ProgramWeek>[
  ProgramWeek(
    1,
    'ETAPA 01 · INDUCCIÓN',
    'Inducción y presencia',
    'Encuentra una postura cómoda y vuelve a la respiración cuando te distraigas.',
    [
      ProgramDay(1, 'Preparar el espacio', 8),
      ProgramDay(2, 'Respiración e inducción', 14),
      ProgramDay(3, 'Volver al presente', 18),
      ProgramDay(4, 'Relajar el cuerpo', 12),
      ProgramDay(5, 'Sostener la atención', 15),
      ProgramDay(6, 'Repetir la inducción', 16),
      ProgramDay(7, 'Integrar y registrar', 7),
    ],
  ),
  ProgramWeek(
    2,
    'ETAPA 02 · RECONOCIMIENTO',
    'Reconocer y soltar',
    'Elige una reacción frecuente y observa cuándo aparece, sin tratar de corregirla todavía.',
    [
      ProgramDay(1, 'Identificar el hábito', 10),
      ProgramDay(2, 'Nombrar la emoción', 12),
      ProgramDay(3, 'Notar la tensión', 15),
      ProgramDay(4, 'Escuchar el diálogo interno', 14),
      ProgramDay(5, 'Hacer una pausa', 8),
      ProgramDay(6, 'Soltar una expectativa', 16),
      ProgramDay(7, 'Registrar lo aprendido', 9),
    ],
  ),
  ProgramWeek(
    3,
    'ETAPA 03 · ATENCIÓN',
    'Observar y redirigir',
    'Reconoce la señal que activa tu respuesta habitual y ensaya una alternativa.',
    [
      ProgramDay(1, 'Reconocer la señal', 10),
      ProgramDay(2, 'Observar el impulso', 14),
      ProgramDay(3, 'Interrumpir la rutina', 12),
      ProgramDay(4, 'Volver a los sentidos', 8),
      ProgramDay(5, 'Elegir otra respuesta', 15),
      ProgramDay(6, 'Practicar en una escena', 18),
      ProgramDay(7, 'Revisar la semana', 9),
    ],
  ),
  ProgramWeek(
    4,
    'ETAPA 04 · ENSAYO MENTAL',
    'Crear y ensayar',
    'Imagina una situación cotidiana y decide cómo quieres actuar la próxima vez.',
    [
      ProgramDay(1, 'Elegir una intención', 10),
      ProgramDay(2, 'Imaginar una escena', 15),
      ProgramDay(3, 'Ensayar la respuesta', 18),
      ProgramDay(4, 'Incluir un obstáculo', 12),
      ProgramDay(5, 'Repetir con calma', 15),
      ProgramDay(6, 'Llevarlo a la vida diaria', 14),
      ProgramDay(7, 'Integrar el recorrido', 12),
    ],
  ),
];

const silvaSessions = <ProgramDay>[
  ProgramDay(1, 'Relajación de tres a uno', 8),
  ProgramDay(2, 'Respirar y contar', 10),
  ProgramDay(3, 'Explorar los sentidos', 9),
  ProgramDay(4, 'Un lugar tranquilo', 12),
  ProgramDay(5, 'Visualizar un objeto', 10),
  ProgramDay(6, 'Tu pantalla mental', 12),
  ProgramDay(7, 'El espejo de la mente', 14),
  ProgramDay(8, 'La técnica de tres dedos', 8),
  ProgramDay(9, 'Ensayar una decisión', 15),
  ProgramDay(10, 'Integrar la visualización', 12),
];

/// Plan de 7 días del check-in «Meditación diaria» (mandala3.pen, 06 Plan).
class CheckinDay {
  const CheckinDay(this.label, this.title, this.minutes, this.icon);
  final String label;
  final String title;
  final int minutes;
  final String icon;
}

const checkinEnergies = <(String, String)>[
  ('Muy baja', 'Me cuesta empezar tareas pequeñas.'),
  ('Baja', 'Puedo avanzar con más pausas.'),
  ('Variable', 'Mi energía sube y baja.'),
  ('Estable', 'Mi energía se mantiene parecida.'),
  ('Alta', 'Tengo energía para empezar.'),
];

const checkinPatterns = <String>[
  'Pensamientos acelerados',
  'Tensión corporal',
  'Dificultad de foco',
  'Me desconecto',
  'Dejo el descanso',
  'No tengo certeza',
];

const checkinSupports = <(String, String)>[
  ('Bajar el ruido', 'Respirar despacio y notar cómo estás.'),
  ('Recuperar el enfoque', 'Volver a una tarea a la vez.'),
  ('Preparar el descanso', 'Bajar el ritmo antes de dormir.'),
  ('Fortalecer la confianza', 'Ensayar un paso que puedas dar.'),
];

const checkinDurations = <(int, String)>[
  (3, 'Pausa breve'),
  (8, 'Tiempo medio'),
  (15, 'Con más tiempo'),
];

const checkinMoments = <(String, String)>[
  ('Al despertar', 'wb_twilight'),
  ('Antes de trabajar', 'work'),
  ('Al hacer una pausa', 'coffee'),
  ('Antes de dormir', 'bedtime'),
];

const checkinWeekTitles = <String, List<String>>{
  'Recuperar el enfoque': [
    'Volver a una sola cosa',
    'Respirar antes de responder',
    'Claridad para empezar',
    'Soltar la tensión acumulada',
    'Cerrar ciclos abiertos',
    'Escuchar lo que necesito',
    'Registrar y elegir la semana',
  ],
  'Bajar el ruido': [
    'Respirar despacio al empezar',
    'Soltar los hombros',
    'Nombrar lo que sientes',
    'Una pausa sin pantallas',
    'Caminar con atención',
    'Escuchar el silencio',
    'Registrar y elegir la semana',
  ],
  'Preparar el descanso': [
    'Bajar el ritmo del día',
    'Soltar el cuerpo por zonas',
    'Cerrar lo que quedó abierto',
    'Respirar 4 y 6',
    'Agradecer lo sencillo',
    'Preparar la noche',
    'Registrar y elegir la semana',
  ],
  'Fortalecer la confianza': [
    'Elegir una intención',
    'Imaginar una escena',
    'Ensayar una respuesta',
    'Dar un paso pequeño',
    'Sostener la calma',
    'Reconocer lo avanzado',
    'Registrar y elegir la semana',
  ],
};

const _checkinWeekIcons = [
  'center_focus_strong',
  'air',
  'wb_twilight',
  'self_improvement',
  'task_alt',
  'favorite',
  'event_available',
];

const _checkinWeekDeltas = [0, -1, 1, 0, 2, 0, -2];
const _checkinLabels = ['HOY', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];

List<CheckinDay> checkinWeekFor(String support, int minutes) {
  final titles = checkinWeekTitles[support] ?? checkinWeekTitles['Recuperar el enfoque']!;
  return [
    for (var i = 0; i < 7; i++)
      CheckinDay(
        _checkinLabels[i],
        titles[i],
        (minutes + _checkinWeekDeltas[i]).clamp(3, 60),
        _checkinWeekIcons[i],
      ),
  ];
}

/// Variantes de la pantalla de bienvenida (mandala3.pen · página Bienvenida).
class WelcomeVariant {
  const WelcomeVariant({
    required this.id,
    required this.image,
    required this.accent,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.steps,
    required this.cta,
    required this.next,
  });
  final String id;
  final String image;
  final Color accent;
  final String eyebrow;
  final String title;
  final String body;
  final List<(String, String)> steps;
  final String cta;
  final String next;
}

const welcomeVariants = <WelcomeVariant>[
  WelcomeVariant(
    id: 'welcome',
    image: 'entry_welcome',
    accent: Color(0xFFC4D9AD),
    eyebrow: 'TU PRIMERA PRÁCTICA',
    title: 'Haz una pausa a tu ritmo.',
    body: 'Cuéntanos cómo te sientes y armemos una práctica que encaje en tu día.',
    steps: [
      ('psychology', 'Observa'),
      ('edit_note', 'Elige'),
      ('self_improvement', 'Practica'),
    ],
    cta: 'Preparar mi práctica',
    next: '/onboarding',
  ),
  WelcomeVariant(
    id: 'welcome/umbral',
    image: 'entry_mirror',
    accent: Color(0xFFF6CF99),
    eyebrow: 'HORAS ESPEJO',
    title: 'Una pausa a las 11:11.',
    body: 'Cuando veas una hora espejo, respira y elige qué quieres recordar.',
    steps: [
      ('schedule', 'Observa'),
      ('air', 'Respira'),
      ('explore', 'Elige'),
    ],
    cta: 'Probar el ritual de las 11:11',
    next: '/mirror/mandala',
  ),
  WelcomeVariant(
    id: 'welcome/intencion',
    image: 'entry_affirm',
    accent: Color(0xFFF5BBCD),
    eyebrow: 'AFIRMACIONES DIARIAS',
    title: 'Una frase para hoy.',
    body: 'Encuentra palabras que te acompañen en un momento concreto del día.',
    steps: [
      ('favorite', 'Elige'),
      ('edit_note', 'Escribe'),
      ('notifications', 'Recuerda'),
    ],
    cta: 'Elegir mi afirmación',
    next: '/affirmations',
  ),
  WelcomeVariant(
    id: 'welcome/paisaje',
    image: 'entry_meditate',
    accent: Color(0xFFE6C3AC),
    eyebrow: 'MEDITACIÓN GUIADA',
    title: 'Respira sin prisa.',
    body: 'Sigue una meditación guiada y elige cuánto tiempo quieres dedicarle.',
    steps: [
      ('schedule', 'Elige el tiempo'),
      ('air', 'Respira'),
      ('favorite', 'Siente'),
    ],
    cta: 'Explorar meditaciones',
    next: '/explore/meditations',
  ),
];
