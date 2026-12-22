// Contenido visible de mandala3.pen, páginas 2 y Tao.
const taoGuides = [
  (
    label: "Wu wei  ·  5 min",
    title: "Empezar sin forzar",
    question: "¿Qué estás dejando para después?",
    steps: [
      "Elige una tarea pendiente.",
      "Deja el resultado para después.",
      "Prepara lo necesario. ¿Quieres seguir?",
    ],
  ),
  (
    label: "Ziran  ·  4 min",
    title: "Encontrar tu ritmo",
    question: "¿En qué momento te aceleras?",
    steps: [
      "Elige un gesto que haces con prisa.",
      "Repítelo a un ritmo cómodo.",
      "Decide cuándo volver a ese ritmo.",
    ],
  ),
  (
    label: "Pu  ·  3 min",
    title: "Volver a lo esencial",
    question: "¿Qué podrías quitar de en medio?",
    steps: [
      "Elige una tarea que complicaste.",
      "Deja solo una herramienta a mano.",
      "Úsala un minuto. ¿Te basta?",
    ],
  ),
  (
    label: "Como el agua  ·  5 min",
    title: "Cambiar de camino",
    question: "¿Qué se interpuso en tu plan?",
    steps: [
      "Recuerda lo que querías lograr.",
      "Imagina dos rutas distintas.",
      "Prueba la más sencilla.",
    ],
  ),
  (
    label: "Quietud  ·  4 min",
    title: "Escuchar primero",
    question: "¿Qué escuchas ahora?",
    steps: [
      "Deja que tu respiración fluya.",
      "Busca un sonido cerca y otro lejos.",
      "Al conversar, escucha hasta el final.",
    ],
  ),
];
const actionsGuides = [
  (
    label: "Práctica  ·  3 min",
    title: "Reconocer tu fuerza",
    question: "¿Cómo resolviste algo difícil?",
    steps: [
      "Recuerda una dificultad concreta.",
      "Nombra lo que hiciste.",
      "Completa: «Ahí usé mi capacidad de…»",
    ],
  ),
  (
    label: "Práctica  ·  3 min",
    title: "Hablarte con respeto",
    question: "¿Qué le dirías a un amigo?",
    steps: [
      "Recuerda una crítica que te hiciste.",
      "Cambia el reproche por un consejo.",
      "Prueba un cambio pequeño.",
    ],
  ),
  (
    label: "Práctica  ·  5 min",
    title: "Empezar una tarea",
    question: "¿Y si el primer borrador fuera suficiente?",
    steps: [
      "Abre un archivo o un cuaderno.",
      "Escribe tres ideas sin corregirlas.",
      "Señala por dónde seguirás.",
    ],
  ),
  (
    label: "Práctica  ·  4 min",
    title: "Ensayar una petición",
    question: "Prueba en voz alta, sin enviar nada.",
    steps: [
      "Completa: «Necesito…».",
      "Propón algo: «¿Podríamos…?».",
      "Di las dos frases en voz alta.",
    ],
  ),
  (
    label: "Práctica  ·  10 min",
    title: "Practicar una habilidad",
    question: "¿Qué te gustaría probar otra vez?",
    steps: [
      "Prepara un ejercicio breve.",
      "Haz un primer intento.",
      "Repite cambiando una sola cosa.",
    ],
  ),
  (
    label: "Práctica  ·  2 min",
    title: "Hacer una pausa",
    question: "¿Qué necesita tu cuerpo ahora?",
    steps: [
      "Deja lo que tienes en las manos.",
      "Estírate o bebe un poco de agua.",
      "Date un minuto antes de volver.",
    ],
  ),
  (
    label: "Práctica  ·  3 min",
    title: "Valorar lo que aportas",
    question: "¿A quién le hiciste el día más fácil?",
    steps: [
      "Recuerda algo que hiciste por alguien.",
      "Identifica qué cambió con tu ayuda.",
      "Escribe una frase sobre tu aporte.",
    ],
  ),
];
const pauses = {
  'stress': (
    label: "Respirar · Estrés",
    minutes: 3,
    title: "Soltar la tensión",
    intro: "Apoya los pies y deja descansar los brazos. No hace falta llenar los pulmones.",
    steps: [
      "Afloja la mandíbula y baja los hombros.",
      "Inhala y exhala sin forzar el ritmo.",
    ],
    footer: "Si te mareas, para y respira con normalidad.",
    cue: "Suelta el aire",
    guide:
        "Deja que el aire salga suavemente. No necesitas contar ni retenerlo.",
    question: "¿Cómo están tus hombros?",
    prompt: "Observa si ha cambiado algo desde el inicio. También está bien si los notas igual.",
    choices: ["Más sueltos", "Igual que antes", "Aún tensos"],
  ),
  'anxiety': (
    label: "Respirar · Ansiedad",
    minutes: 4,
    title: "Volver al presente",
    intro: "Busca un lugar cómodo. Mantén los ojos abiertos y elige un punto fijo a tu alrededor.",
    steps: [
      "Siente el contacto de los pies con el suelo.",
      "Deja que el aire entre y salga a su ritmo.",
    ],
    footer: "Si te mareas, para y respira con normalidad.",
    cue: "Siente tus pies",
    guide: "Nota el peso de tu cuerpo. Si atender al aire te incomoda, vuelve a mirar ese punto.",
    question: "¿Qué te ayudó a volver?",
    prompt: "Elige una referencia que puedas reconocer la próxima vez que necesites una pausa.",
    choices: ["Sentir el suelo", "Mirar un objeto", "Escuchar el entorno"],
  ),
  'reconnect': (
    label: "Horas espejo",
    minutes: 2,
    title: "18:18 · Reconectar",
    intro: "Usa la coincidencia de la hora como recordatorio para pensar en alguien que te importa.",
    steps: [
      "Recuerda un momento que compartieron.",
      "Elige una frase sencilla para esa persona.",
    ],
    footer: "Puedes pausar la guía cuando quieras.",
    cue: "Trae su voz a la mente",
    guide: "Recuerda cómo te saluda. ¿Qué te gustaría que supiera hoy?",
    question: "Una frase para enviar",
    prompt: "Puedes guardar este mensaje en tu diario y decidir más tarde si quieres compartirlo.",
    choices: [
      "Hoy me acordé de ti.",
      "Gracias por escucharme.",
      "¿Cómo va tu día?",
    ],
  ),
  'water': (
    label: "Tao",
    minutes: 5,
    title: "El curso del agua",
    intro: "Explora el wu wei, la idea de actuar sin forzar. Piensa en una decisión que estás acelerando.",
    steps: [
      "Identifica lo que intentas controlar.",
      "Deja abierta una respuesta por un momento.",
    ],
    footer: "Puedes pausar la guía cuando quieras.",
    cue: "Observa el cauce",
    guide: "Imagina que el agua rodea una roca. ¿Dónde podrías hacer menos esfuerzo?",
    question: "¿Qué puedes soltar?",
    prompt: "Elige un gesto de hoy que te permita actuar sin empujar las cosas antes de tiempo.",
    choices: [
      "Escuchar antes de responder",
      "Dejar una decisión para mañana",
      "Pedir ayuda con una tarea",
    ],
  ),
  'ikigai': (
    label: "Ikigai",
    minutes: 6,
    title: "Lo que te da vida",
    intro: "¿Qué actividad esperabas con ilusión?",
    steps: [
      "Recuerda la última vez que la disfrutaste.",
      "Elige un detalle que quieras repetir.",
    ],
    footer: "Puedes pausar la guía cuando quieras.",
    cue: "Vuelve a ese instante",
    guide: "¿Qué disfrutaste más: el sonido, la compañía o lo que hacías?",
    question: "Hazle sitio en tu día",
    prompt: "¿Qué te gustaría repetir mañana?",
    choices: [
      "Cuidar mis plantas al despertar",
      "Dibujar durante diez minutos",
      "Compartir el desayuno",
    ],
  ),
};
