import 'package:flutter/material.dart';

import '../core/design.dart';
import 'paywall.dart';
import '../core/preferences.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool annual = true;

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF444770),
    child: ScreenScroll(
      gap: 18,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        DetailHeader(
          title: 'Suscripción',
          actionIcon: 'close',
          onAction: () => Navigator.pop(context),
        ),
        Cover(
          image: 'sub_hero',
          height: 200,
          padding: const EdgeInsets.all(15),
          borderColor: M3.gold,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PLANES MANTRALIA',
                style: TextStyle(
                  color: Color(0xFFFFFAF4),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Tu práctica, a tu ritmo.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.04,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Consulta las opciones de acceso.',
                style: const TextStyle(
                  color: Color(0xFFEFF5F4),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _benefit('Biblioteca', 'Prácticas guiadas', 'sub_b1'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _benefit('Método Silva', 'Pantalla visual', 'sub_b2'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _benefit('Horas espejo', 'Rituales a medida', 'sub_b3'),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _planCard(
                name: 'MENSUAL',
                amount: '\$9.99 USD',
                period: 'por mes',
                note: 'Flexible',
                active: !annual,
                onTap: () => setState(() => annual = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _planCard(
                name: 'ANUAL',
                amount: '\$49.99 USD',
                period: 'al año · \$4.17 USD/mes',
                note: 'Ahorras \$69.89 USD al año',
                active: annual,
                onTap: () => setState(() => annual = true),
              ),
            ),
          ],
        ),
        PrimaryAction(
          label: annual ? 'Ver detalle anual' : 'Ver detalle mensual',
          icon: 'arrow_forward',
          onPressed: () => Navigator.pushNamed(
            context,
            annual ? '/paywall/anual' : '/paywall/mensual',
          ),
        ),
        const Text(
          'Puedes comparar los planes. Las compras no están disponibles en esta versión.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.body,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _benefit(String title, String meta, String image) => Container(
    constraints: const BoxConstraints(minHeight: 118),
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 4 : 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: M3.border),
      image: DecorationImage(
        image: AssetImage('assets/m3/$image.jpg'),
        fit: BoxFit.cover,
      ),
      color: M3.card,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x3E101013), Color(0xCE101013)],
          stops: [0.15, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: M3.ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              meta,
              style: const TextStyle(
                color: M3.body,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _planCard({
    required String name,
    required String amount,
    required String period,
    required String note,
    required bool active,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    selected: active,
    label: '$name, $amount $period, $note',
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 132),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2A433C) : M3.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? const Color(0xFFC4E4BD) : M3.border,
            width: 1.4,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: Color(0xFFC4CFD0),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? const Color(0xFFC4E4BD)
                        : Colors.transparent,
                    border: Border.all(
                      color: const Color(0xFFC4CFD0),
                      width: 1.6,
                    ),
                  ),
                  child: active
                      ? const Glyph('check', size: 12, color: Color(0xFF142C23))
                      : null,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: const TextStyle(
                    color: Color(0xFFF7F8F5),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  period,
                  style: const TextStyle(
                    color: Color(0xFFC4CFD0),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  note,
                  style: const TextStyle(
                    color: Color(0xFFC4CFD0),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, required this.preferences});
  final Preferences preferences;

  static const options = [
    ('es', 'Español', 'España', 'flag_es', 'Seleccionado'),
    ('pt', 'Português (Brasil)', 'Brasil', 'flag_br', 'Idioma actual'),
    ('en', 'Inglés', 'Estados Unidos', 'flag_us', 'Estados Unidos'),
  ];

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF444770),
    child: ScreenScroll(
      gap: 16,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        DetailHeader(title: 'Idioma', actionIcon: 'close', onAction: () => Navigator.pop(context)),
        Cover(
          image: 'language_bg',
          height: 200,
          radius: 0,
          padding: EdgeInsets.zero,
          child: const SizedBox.expand(),
        ),
        const Text('IDIOMA', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
        const Text('Elige tu idioma', style: TextStyle(color: M3.ink, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
        const Text(
          'Elige el idioma de los controles del sistema. Las prácticas están en español.',
          style: TextStyle(color: M3.body, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
        ),
        for (final (code, name, region, flag, _) in options)
          Semantics(
            button: true,
            selected: preferences.language == code,
            label: '$name, $region',
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => preferences.setLanguage(code),
              child: Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: preferences.language == code ? M3.accentSoft : M3.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: M3.border, width: preferences.language == code ? 1.5 : 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: M3.surface, shape: BoxShape.circle, border: Border.all(color: M3.border)),
                      child: ClipOval(child: Image.asset('assets/m3/$flag.jpg', fit: BoxFit.cover)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(color: M3.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(preferences.language == code ? 'Seleccionado' : region, style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    Glyph(
                      preferences.language == code ? 'check_circle' : 'radio_button_unchecked',
                      color: preferences.language == code ? M3.accent : M3.muted,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: M3.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: M3.border)),
          child: const Row(
            children: [
              IconBadge(icon: 'lock', size: 40, iconSize: 20),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Preferencia de este dispositivo', style: TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('Tu elección se guarda en este dispositivo.', style: TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        PrimaryAction(
          label: 'Volver al perfil',
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
    ),
  );
}

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => PaywallOfferScreen(preferences: preferences);
}
