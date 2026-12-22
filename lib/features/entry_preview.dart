import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'first_practice.dart';
import 'wellness/status_preview.dart';

const entryPreviewEnabled = bool.fromEnvironment('MANTRALIA_WEB_PREVIEW');

const _groups = <(String, List<(String, String)>)>[
  (
    'Lanzamiento',
    [
      ('Lanzamiento · n83qzJ', '/launch'),
      ('Apertura · G3e0z', '/intro'),
      ('Video de apertura', '/intro-video'),
    ],
  ),
  (
    'Bienvenida',
    [
      ('Principal · Xl2fh', '/welcome'),
      ('Horas espejo · it24W', '/welcome/umbral'),
      ('Afirmaciones · U3Bz19', '/welcome/intencion'),
      ('Meditación · XQbUT', '/welcome/paisaje'),
    ],
  ),
  (
    'Personalización',
    [
      ('Estado actual · M14s0', '/onboarding'),
      ('Energía · pcLA6', '/checkin/energy'),
      ('Patrones · V2Gh0Z', '/checkin/patterns'),
      ('Apoyo · XDAtm', '/checkin/support'),
      ('Rutina · UX19b', '/checkin/routine'),
      ('Mi plan · c2PkF', '/checkin/plan'),
    ],
  ),
  (
    'Acceso',
    [
      ('Iniciar sesión · mV6mG', '/login'),
      ('Crear cuenta · yegCO', '/register'),
      ('Recuperar acceso · HteV1', '/recover'),
      ('Revisar correo · Y1pPxj', '/recover/check'),
      ('Nueva contraseña · e6F0A', '/recover/new-password'),
      ('Confirmación · q7lvM', '/recover/confirm'),
      ('Enlace vencido · M6M6Me', '/recover/expired'),
    ],
  ),
  (
    'Ofertas y compra',
    [
      ('Selección de plan · o4Fqeo', '/paywall'),
      ('Plan anual A · esYkT', '/paywall/anual-a'),
      ('Detalle anual A · Encl0', '/paywall/anual'),
      ('Mensual · LpCNO', '/paywall/mensual'),
      ('Pago único · sFOKH', '/paywall/unico'),
      ('Plan anual B · z6CvnN', '/paywall/anual-b'),
      ('Detalle anual B · lI4Vn', '/paywall/anual-b/detalle'),
      ('Oferta de regreso · V14pNj', '/paywall/regreso'),
    ],
  ),
  (
    'Primera práctica y regreso',
    [
      ('Inicio · Compra confirmada · IjUSI', '/entrada/primera'),
      ('Sesión de hoy · tfeR6', '/first-practice/session'),
      ('Sesión completada · eWZ9u', '/first-practice/completed'),
      ('Inicio · Práctica guardada · VuxWj', '/entrada/guardada'),
      ('Inicio · Sesión interrumpida · B1wz6Z', '/entrada/pausa'),
      ('Inicio · Día siguiente · yzXWT', '/entrada/siguiente'),
    ],
  ),
  (
    'Bienestar en Bogotá',
    [
      ('Catálogo de Bienestar', '/bienestar'),
      ('Solicitud pendiente · UT5zS', '/entrada/bienestar/solicitud'),
      ('Horario aprobado · DfMxs', '/entrada/bienestar/aprobada'),
      ('Reserva confirmada · P6UqxY', '/entrada/bienestar/reserva'),
      ('Entrada confirmada · tpnF8', '/entrada/bienestar/entrada'),
    ],
  ),
  (
    'Estados de compra · vista previa',
    [
      ('Pendiente · i11VY', '/entrada/compra-pendiente'),
      ('Cancelada · MwS40', '/entrada/compra-cancelada'),
      ('Sin conexión · yBsmJ', '/entrada/sin-conexion'),
      ('Acceso restaurado · VG3VD', '/entrada/restaurada'),
    ],
  ),
];

final entryPreviewRoutes = {
  '/entrada',
  for (final group in _groups)
    for (final (_, route) in group.$2)
      if (route.startsWith('/entrada/')) route,
};

Widget entryPreviewPage(String route, Preferences p) => switch (route) {
  '/entrada/bienestar/solicitud' => const WellnessStatusPreview(WellnessStatusSample.pending),
  '/entrada/bienestar/aprobada' => const WellnessStatusPreview(WellnessStatusSample.approved),
  '/entrada/bienestar/reserva' => const WellnessStatusPreview(WellnessStatusSample.confirmed),
  '/entrada/bienestar/entrada' => const WellnessStatusPreview(WellnessStatusSample.ticket),
  '/entrada/primera' => FirstPracticeHome(p, preview: PracticeHomeState.first),
  '/entrada/guardada' => FirstPracticeHome(p, preview: PracticeHomeState.saved),
  '/entrada/pausa' => FirstPracticeHome(p, preview: PracticeHomeState.paused),
  '/entrada/siguiente' => FirstPracticeHome(p, preview: PracticeHomeState.next),
  '/entrada/compra-pendiente' ||
  '/entrada/compra-cancelada' ||
  '/entrada/sin-conexion' ||
  '/entrada/restaurada' => _PurchasePreview(route),
  _ => const EntryPreviewIndex(),
};

class EntryPreviewIndex extends StatelessWidget {
  const EntryPreviewIndex({super.key});

  @override
  Widget build(BuildContext context) => Celestial(
    child: ScreenScroll(
      children: [
        const PageHeader(
          title: 'Recorrido de entrada',
          subtitle: 'Pantallas de mandala3.pen para revisión.',
        ),
        for (final (section, links) in _groups) ...[
          SectionTitle(section),
          Panel(
            children: [
              for (final (name, route) in links)
                ListRow(
                  icon: 'visibility',
                  title: name,
                  subtitle: '',
                  onTap: () => Navigator.pushNamed(context, route),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _PurchasePreview extends StatelessWidget {
  const _PurchasePreview(this.route);
  final String route;

  @override
  Widget build(BuildContext context) {
    final (label, title, detail, icon, primary, secondary) = switch (route) {
      '/entrada/compra-pendiente' => (
        'COMPRA PENDIENTE',
        'Esperando la confirmación',
        'La tienda todavía está procesando tu compra. No necesitas comprar de nuevo.',
        Icons.schedule,
        'Comprobar estado',
        'Volver al inicio',
      ),
      '/entrada/compra-cancelada' => (
        'COMPRA CANCELADA',
        'Tu plan de práctica sigue aquí',
        'Cerraste la compra. Puedes volver a Inicio y seguir con las prácticas disponibles.',
        Icons.pause_circle_outline,
        'Volver al inicio',
        'Ver planes',
      ),
      '/entrada/sin-conexion' => (
        'SIN CONEXIÓN',
        'No pudimos verificar tu acceso',
        'Comprueba tu conexión. Si ya pagaste, verifica el estado antes de volver a intentarlo.',
        Icons.sync,
        'Verificar acceso',
        'Volver al inicio',
      ),
      _ => (
        'ACCESO RESTAURADO',
        'Tu Premium está activo',
        'Recuperamos el acceso de tu cuenta. Tus prácticas están en Inicio.',
        Icons.check_circle_outline,
        'Ir al inicio',
        'Ver mi suscripción',
      ),
    };
    void open(String next) => Navigator.pushNamed(context, next);
    void check() => ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Vista previa. Esta pantalla no consulta ni modifica una compra.',
        ),
      ),
    );
    return Celestial(
      tint: const Color(0xFF102123),
      child: ScreenScroll(
        gap: 22,
        children: [
          const Center(child: BrandLockup(markSize: 32)),
          const Text(
            'Vista previa de compra',
            textAlign: TextAlign.center,
            style: TextStyle(color: M3.body),
          ),
          Center(
            child: SizedBox.square(
              dimension: MediaQuery.sizeOf(context).height >= 780 ? 226 : 156,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final diameter in [.98, .80, .62])
                    FractionallySizedBox(
                      widthFactor: diameter,
                      heightFactor: diameter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: M3.border),
                        ),
                      ),
                    ),
                  Align(
                    alignment: switch (route) {
                      '/entrada/compra-pendiente' => const Alignment(.65, -.55),
                      '/entrada/compra-cancelada' => const Alignment(.65, .55),
                      '/entrada/sin-conexion' => const Alignment(-.48, .70),
                      _ => const Alignment(-.80, -.28),
                    },
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: M3.gold,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 11),
                    ),
                  ),
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: M3.accentSoft,
                    child: Icon(icon, size: 44, color: M3.accent),
                  ),
                ],
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: M3.accent,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.w800,
              height: 1.12,
            ),
          ),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: M3.body),
          ),
          PrimaryAction(
            label: primary,
            onPressed: () =>
                primary.startsWith('Verificar') ||
                    primary.startsWith('Comprobar')
                ? check()
                : open('/home'),
          ),
          TextButton(
            onPressed: () => open(switch (secondary) {
              'Ver planes' => '/paywall',
              'Ver mi suscripción' => '/subscription',
              _ => '/home',
            }),
            child: Text(secondary),
          ),
        ],
      ),
    );
  }
}
