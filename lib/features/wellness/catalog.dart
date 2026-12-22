class WellnessSpace {
  const WellnessSpace(
    this.id,
    this.name,
    this.area,
    this.capacity,
    this.priceCents,
    this.use,
    this.description,
  );

  final String id, name, area, use, description;
  final int capacity, priceCents;
}

class WellnessExperience {
  const WellnessExperience(
    this.id,
    this.name,
    this.space,
    this.date,
    this.duration,
    this.seats,
    this.priceCents,
    this.description,
  );

  final String id, name, date, description;
  final int space, duration, seats, priceCents;
}

class WellnessTeacher {
  const WellnessTeacher(this.id, this.name, this.specialty, this.bio);

  final String id, name, specialty, bio;
}

// Importes de muestra en centavos de USD. La disponibilidad se verifica en el servicio de reservas.
const wellnessSpaces = [
  WellnessSpace(
    'sala-jardin',
    'Sala Jardín',
    'Chapinero',
    6,
    2000,
    'Yoga y meditación',
    'Incluye 6 tapetes, cojines y un parlante Bluetooth.',
  ),
  WellnessSpace(
    'estudio-arcilla',
    'Estudio Arcilla',
    'Teusaquillo',
    12,
    3000,
    'Clases y talleres',
    'Incluye 12 tapetes, bloques y equipo de sonido.',
  ),
  WellnessSpace(
    'casa-del-bosque',
    'Casa del Bosque',
    'Usaquén',
    8,
    2375,
    'Terraza y jardín',
    'Incluye 8 cojines y acceso a la terraza.',
  ),
];

const wellnessExperiences = [
  WellnessExperience(
    'bano-de-sonido',
    'Baño de sonido',
    0,
    'Vie 15 ene · 18:00',
    60,
    4,
    1625,
    'Escucha cuencos y campanas mientras descansas sobre un tapete.',
  ),
  WellnessExperience(
    'yoga-al-amanecer',
    'Yoga al amanecer',
    1,
    'Sáb 16 ene · 07:00',
    75,
    7,
    1125,
    'Despierta el cuerpo con estiramientos suaves. Puedes participar sin experiencia previa.',
  ),
  WellnessExperience(
    'paseo-consciente',
    'Paseo consciente',
    2,
    'Dom 17 ene · 09:00',
    90,
    3,
    1375,
    'Recorre el bosque a paso lento con pausas para escuchar y observar.',
  ),
];

const wellnessTeachers = [
  WellnessTeacher(
    'elena-rios',
    'Elena Ríos',
    'Sonoterapia',
    'Puedes recostarte o quedarte sentado mientras escuchas los matices de cada sonido.',
  ),
  WellnessTeacher(
    'mateo-leon',
    'Mateo León',
    'Yoga suave',
    'Empezamos con movimientos sencillos. Cada postura tiene variantes para tu ritmo.',
  ),
  WellnessTeacher(
    'sara-mora',
    'Sara Mora',
    'Meditación al aire libre',
    'Caminamos sin prisa y hacemos pausas para escuchar el bosque. Trae zapatos cómodos.',
  ),
];

String wellnessPrice(int cents) {
  final dollars = cents ~/ 100;
  final fraction = (cents % 100).toString().padLeft(2, '0');
  return '\$$dollars.$fraction USD';
}
