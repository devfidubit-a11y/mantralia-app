import 'package:flutter/material.dart';

import '../../core/design.dart';
import 'catalog.dart';

enum WellnessStatusSample { pending, approved, confirmed, ticket }

class WellnessStatusPreview extends StatelessWidget {
  const WellnessStatusPreview(this.sample, {super.key});
  final WellnessStatusSample sample;

  @override
  Widget build(BuildContext context) {
    final space = wellnessSpaces.first;
    final experience = wellnessExperiences.first;
    final (title, description, payment) = switch (sample) {
      WellnessStatusSample.pending => (
        'Solicitud pendiente',
        'El espacio revisa el horario antes de habilitar el pago.',
        'Sin cobrar',
      ),
      WellnessStatusSample.approved => (
        'Horario aprobado',
        'El horario aceptado queda pendiente de pago.',
        'Pendiente de pago',
      ),
      WellnessStatusSample.confirmed => (
        'Reserva confirmada',
        'La reserva queda disponible en Mis reservas.',
        'Pagado',
      ),
      WellnessStatusSample.ticket => (
        'Entrada confirmada',
        'La entrada queda disponible en Mis reservas para mostrarla al llegar.',
        'Pagado',
      ),
    };
    final ticket = sample == WellnessStatusSample.ticket;
    final paid = sample == WellnessStatusSample.confirmed || ticket;
    return Celestial(
      tint: M3.bg,
      child: ScreenScroll(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        gap: 10,
        children: [
          DetailHeader(title: ticket ? 'Mi entrada' : 'Reservar espacio'),
          const GlassPill(
            icon: 'visibility',
            label: 'VISTA PREVIA · SIN TRANSACCIÓN',
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/m3/wellness-${ticket ? experience.id : space.id}-detail.webp',
              height: (MediaQuery.sizeOf(context).height * .20)
                  .clamp(95, 164)
                  .toDouble(),
              fit: BoxFit.cover,
            ),
          ),
          PageHeader(title: title, subtitle: description),
          Panel(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                ticket ? experience.name : space.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                ticket
                    ? '${space.name} · ${space.area}, Bogotá'
                    : '${space.area}, Bogotá',
              ),
              Text(
                ticket ? experience.date : 'Mié 13 ene 2027 · 10:00 a 11:00',
              ),
              Text(
                '${wellnessPrice(ticket ? experience.priceCents : space.priceCents)} · $payment',
              ),
            ],
          ),
          if (sample == WellnessStatusSample.approved)
            PrimaryAction(
              label: 'Pagar ${wellnessPrice(space.priceCents)}',
              onPressed: null,
            ),
          if (paid)
            const OutlinedButton(
              onPressed: null,
              child: Text('Añadir al calendario'),
            ),
          TextButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/bienestar/reservas'),
            child: const Text('Ver mis reservas'),
          ),
        ],
      ),
    );
  }
}
