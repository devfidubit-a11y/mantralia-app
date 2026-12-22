import 'package:flutter/material.dart';

import '../../core/design.dart';
import 'catalog.dart';

enum _Category { spaces, experiences, teachers }

typedef _Filters = ({String? area, int capacity, int? maxPriceCents});

const _Filters _defaultFilters = (area: null, capacity: 1, maxPriceCents: null);

class WellnessHomeLink extends StatelessWidget {
  const WellnessHomeLink({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 5,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Bienestar en Bogotá'),
      CompactLinkTile(
        icon: 'spa',
        title: 'Espacios y experiencias',
        subtitle: 'Explora salas, clases y maestros',
        showArrow: true,
        onTap: () => Navigator.pushNamed(context, '/bienestar'),
      ),
    ],
  );
}

class WellnessCatalog extends StatefulWidget {
  const WellnessCatalog({super.key});

  @override
  State<WellnessCatalog> createState() => _WellnessCatalogState();
}

class _WellnessCatalogState extends State<WellnessCatalog> {
  _Category category = _Category.spaces;
  _Filters filters = _defaultFilters;

  void open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  Iterable<WellnessSpace> get spaces => wellnessSpaces.where(
    (item) =>
        (filters.area == null || filters.area == item.area) &&
        item.capacity >= filters.capacity &&
        (filters.maxPriceCents == null ||
            item.priceCents <= filters.maxPriceCents!),
  );

  Future<void> filter() async {
    final selection = await showModalBottomSheet<_Filters>(
      context: context,
      backgroundColor: M3.surface,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _SpaceFilters(initial: filters),
    );
    if (selection != null && mounted) setState(() => filters = selection);
  }

  @override
  Widget build(BuildContext context) {
    final activeFilters =
        (filters.area == null ? 0 : 1) +
        (filters.capacity > 1 ? 1 : 0) +
        (filters.maxPriceCents == null ? 0 : 1);
    final visible = spaces.toList();
    return _WellnessPage(
      title: 'Bienestar',
      action: TextButton(
        onPressed: () => open(const WellnessReservations()),
        child: const Text('Mis reservas'),
      ),
      children: [
        Row(
          children: [
            const Expanded(child: Text('Bogotá · Catálogo de muestra')),
            if (category == _Category.spaces)
              TextButton.icon(
                onPressed: filter,
                icon: const Glyph('tune', size: 17),
                label: Text(
                  activeFilters == 0 ? 'Filtros' : 'Filtros ($activeFilters)',
                ),
              ),
          ],
        ),
        Panel(
          padding: const EdgeInsets.all(4),
          children: [
            Row(
              children: [
                for (final (value, label) in [
                  (_Category.spaces, 'Espacios'),
                  (_Category.experiences, 'Experiencias'),
                  (_Category.teachers, 'Maestros'),
                ])
                  Expanded(
                    child: Semantics(
                      selected: category == value,
                      child: ChoiceChipM3(
                        label: label,
                        height: MediaQuery.textScalerOf(context)
                            .scale(35)
                            .clamp(48.0, 90.0),
                        selected: category == value,
                        onTap: () => setState(() => category = value),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (category == _Category.spaces) ...[
          Text(
            visible.length == 1
                ? '1 espacio · Precio por hora'
                : '${visible.length} espacios · Precio por hora',
          ),
          for (final item in visible)
            _CatalogCard(
              id: item.id,
              title: item.name,
              details: [
                '${item.area} · ${item.capacity} personas',
                item.use,
                '${wellnessPrice(item.priceCents)} / hora',
              ],
              action: 'Ver horarios',
              onTap: () => open(_SpaceDetail(space: item)),
            ),
          if (visible.isEmpty)
            const Text(
              'No hay espacios para estos filtros. Ajusta la zona, capacidad o tarifa.',
            ),
          if (activeFilters > 0)
            TextButton(
              onPressed: () => setState(() => filters = _defaultFilters),
              child: const Text('Quitar filtros'),
            ),
        ],
        if (category == _Category.experiences)
          for (final (index, item) in wellnessExperiences.indexed)
            _CatalogCard(
              id: item.id,
              title: item.name,
              details: [
                wellnessTeachers[index].name,
                '${item.date} · ${item.duration} min',
                '${wellnessPrice(item.priceCents)} / persona',
              ],
              action: 'Ver cupos',
              onTap: () => open(_ExperienceDetail(index: index)),
            ),
        if (category == _Category.teachers)
          for (final (index, item) in wellnessTeachers.indexed)
            _CatalogCard(
              id: item.id,
              title: item.name,
              details: [item.specialty, wellnessExperiences[index].name],
              action: 'Ver perfil',
              onTap: () => open(_TeacherDetail(index: index)),
            ),
      ],
    );
  }
}

class _WellnessPage extends StatelessWidget {
  const _WellnessPage({
    required this.title,
    required this.children,
    this.action,
    this.footer,
  });

  final String title;
  final List<Widget> children;
  final Widget? action, footer;

  @override
  Widget build(BuildContext context) => Celestial(
    tint: M3.bg,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
          child: Row(
            children: [
              BackButton(onPressed: () => Navigator.maybePop(context)),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
        Expanded(
          child: ScreenScroll(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            gap: 10,
            children: children,
          ),
        ),
        if (footer case final item?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: item,
          ),
      ],
    ),
  );
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.id,
    required this.title,
    required this.details,
    required this.action,
    required this.onTap,
  });

  final String id, title, action;
  final List<String> details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: MediaQuery.sizeOf(context).width < 360 ? 78 : 108,
              child: Image.asset(
                'assets/m3/wellness-$id.webp',
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 8, 9, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (final detail in details)
                      Text(
                        detail,
                        style: const TextStyle(
                          color: M3.body,
                          fontSize: 13,
                          height: 1.15,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            action,
                            style: const TextStyle(
                              color: M3.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Glyph(
                          'arrow_forward',
                          size: 16,
                          color: M3.accent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SpaceFilters extends StatefulWidget {
  const _SpaceFilters({required this.initial});
  final _Filters initial;

  @override
  State<_SpaceFilters> createState() => _SpaceFiltersState();
}

class _SpaceFiltersState extends State<_SpaceFilters> {
  late _Filters value = widget.initial;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle('Filtrar espacios')),
              TextButton(
                onPressed: () => setState(() => value = _defaultFilters),
                child: const Text('Limpiar'),
              ),
            ],
          ),
          const Text('Zona de Bogotá'),
          Wrap(
            spacing: 7,
            children: [
              for (final area in <String?>[
                null,
                ...wellnessSpaces.map((item) => item.area),
              ])
                ChoiceChip(
                  label: Text(area ?? 'Todas'),
                  selected: value.area == area,
                  onSelected: (_) => setState(
                    () => value = (
                      area: area,
                      capacity: value.capacity,
                      maxPriceCents: value.maxPriceCents,
                    ),
                  ),
                ),
            ],
          ),
          Row(
            children: [
              const Expanded(child: Text('Capacidad mínima')),
              _Quantity(
                amount: value.capacity,
                limit: 24,
                onChanged: (capacity) => setState(
                  () => value = (
                    area: value.area,
                    capacity: capacity,
                    maxPriceCents: value.maxPriceCents,
                  ),
                ),
              ),
            ],
          ),
          const Text('Tarifa máxima por hora'),
          Wrap(
            spacing: 7,
            children: [
              for (final price in <int?>[2000, 2500, 3000, null])
                ChoiceChip(
                  label: Text(
                    price == null ? 'Sin límite' : wellnessPrice(price),
                  ),
                  selected: value.maxPriceCents == price,
                  onSelected: (_) => setState(
                    () => value = (
                      area: value.area,
                      capacity: value.capacity,
                      maxPriceCents: price,
                    ),
                  ),
                ),
            ],
          ),
          PrimaryAction(
            label: 'Ver espacios',
            onPressed: () => Navigator.pop(context, value),
          ),
        ],
      ),
    ),
  );
}

class _Quantity extends StatelessWidget {
  const _Quantity({
    required this.amount,
    required this.limit,
    required this.onChanged,
  });
  final int amount, limit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Quitar una persona',
        onPressed: amount > 1 ? () => onChanged(amount - 1) : null,
        icon: const Icon(Icons.remove),
      ),
      Semantics(liveRegion: true, child: Text('$amount')),
      IconButton(
        tooltip: 'Añadir una persona',
        onPressed: amount < limit ? () => onChanged(amount + 1) : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}

class _DetailImage extends StatelessWidget {
  const _DetailImage(this.id);
  final String id;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: Image.asset(
      'assets/m3/wellness-$id-detail.webp',
      height: (MediaQuery.sizeOf(context).height * .20)
          .clamp(95, 170)
          .toDouble(),
      fit: BoxFit.cover,
    ),
  );
}

class _SpaceDetail extends StatefulWidget {
  const _SpaceDetail({required this.space});
  final WellnessSpace space;

  @override
  State<_SpaceDetail> createState() => _SpaceDetailState();
}

class _SpaceDetailState extends State<_SpaceDetail> {
  int date = 13;
  int hour = 10;

  String formattedHour(int value) => '${value.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final item = widget.space;
    return _WellnessPage(
      title: 'Reservar espacio',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Text(
            '$date ene 2027 · ${formattedHour(hour)} a ${formattedHour(hour + 1)} · ${wellnessPrice(item.priceCents)}',
          ),
          const Text(
            'La solicitud requiere aprobación del espacio. La reserva en línea todavía no está habilitada.',
          ),
          const PrimaryAction(
            label: 'Solicitar sin pagar ahora',
            onPressed: null,
          ),
        ],
      ),
      children: [
        _DetailImage(item.id),
        PageHeader(
          title: item.name,
          subtitle: '${item.area}, Bogotá · ${item.capacity} personas',
        ),
        Text(item.description),
        const SectionTitle('Horarios de muestra · Enero 2027'),
        Wrap(
          spacing: 7,
          children: [
            for (final day in [11, 12, 13, 14, 15, 16])
              ChoiceChip(
                label: Text('$day'),
                selected: date == day,
                onSelected: (_) => setState(() => date = day),
              ),
          ],
        ),
        Wrap(
          spacing: 7,
          children: [
            for (final slot in [8, 10, 14, 16])
              ChoiceChip(
                label: Text(formattedHour(slot)),
                selected: hour == slot,
                onSelected: (_) => setState(() => hour = slot),
              ),
          ],
        ),
      ],
    );
  }
}

class _ExperienceDetail extends StatefulWidget {
  const _ExperienceDetail({required this.index});
  final int index;

  @override
  State<_ExperienceDetail> createState() => _ExperienceDetailState();
}

class _ExperienceDetailState extends State<_ExperienceDetail> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final item = wellnessExperiences[widget.index];
    final space = wellnessSpaces[item.space];
    final teacher = wellnessTeachers[widget.index];
    return _WellnessPage(
      title: 'Experiencia',
      footer: PrimaryAction(
        label:
            'Revisar antes de pagar · ${wellnessPrice(item.priceCents * quantity)}',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _ReviewPurchase(item: item, quantity: quantity),
          ),
        ),
      ),
      children: [
        _DetailImage(item.id),
        PageHeader(
          title: item.name,
          subtitle: '${item.date} · ${item.duration} min',
        ),
        CompactLinkTile(
          icon: 'person',
          title: 'Con ${teacher.name}',
          showArrow: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _TeacherDetail(index: widget.index),
            ),
          ),
        ),
        Text(item.description),
        Text('${space.name} · ${space.area}'),
        Panel(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Entradas\n${wellnessPrice(item.priceCents)} por persona',
                  ),
                ),
                _Quantity(
                  amount: quantity,
                  limit: item.seats,
                  onChanged: (value) => setState(() => quantity = value),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _TeacherDetail extends StatelessWidget {
  const _TeacherDetail({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final item = wellnessTeachers[index];
    final next = wellnessExperiences[index];
    return _WellnessPage(
      title: 'Maestro',
      children: [
        _DetailImage(item.id),
        PageHeader(title: item.name, subtitle: '${item.specialty} · Bogotá'),
        Text(item.bio),
        const SectionTitle('Próxima experiencia de muestra'),
        _CatalogCard(
          id: next.id,
          title: next.name,
          details: [next.date, '${wellnessPrice(next.priceCents)} por persona'],
          action: 'Ver experiencia',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _ExperienceDetail(index: index),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewPurchase extends StatelessWidget {
  const _ReviewPurchase({required this.item, required this.quantity});
  final WellnessExperience item;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final space = wellnessSpaces[item.space];
    final total = wellnessPrice(item.priceCents * quantity);
    return _WellnessPage(
      title: 'Revisar compra',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          SectionTitle('Total', trailing: total),
          const Text('Importe de muestra. Pago en línea deshabilitado.'),
          PrimaryAction(label: 'Pagar $total', onPressed: null),
        ],
      ),
      children: [
        _DetailImage(item.id),
        PageHeader(title: item.name, subtitle: '${space.name} · ${space.area}'),
        Text('${item.date} · ${item.duration} min'),
        Panel(
          padding: const EdgeInsets.all(12),
          children: [
            Text(quantity == 1 ? '1 entrada' : '$quantity entradas'),
            Text('${wellnessPrice(item.priceCents)} por persona'),
          ],
        ),
      ],
    );
  }
}

class WellnessReservations extends StatelessWidget {
  const WellnessReservations({super.key});

  @override
  Widget build(BuildContext context) => _WellnessPage(
    title: 'Mis reservas',
    children: [
      const PageHeader(
        title: 'Reservas en línea',
        subtitle: 'Las solicitudes y entradas estarán aquí cuando se habilite el servicio de reservas.',
      ),
      PrimaryAction(
        label: 'Explorar espacios y experiencias',
        onPressed: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacementNamed(context, '/bienestar');
          }
        },
      ),
    ],
  );
}
