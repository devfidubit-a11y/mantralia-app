import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'shell.dart';

class RitualPage extends StatelessWidget {
  const RitualPage({
    super.key,
    this.onBack,
    required this.header,
    required this.children,
    required this.action,
    this.secondary,
    this.image,
    this.imageHeight = 290,
    this.close = false,
    this.tabs,
  });
  final String header;
  final List<Widget> children;
  final Widget action;
  final Widget? secondary, tabs;
  final String? image;
  final double imageHeight;
  final bool close;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 10;
    final bar = Container(
      margin: EdgeInsets.fromLTRB(24, top, 24, 0),
      padding: const EdgeInsets.all(4),
      decoration: close
          ? null
          : BoxDecoration(
              color: M3.pill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: M3.border),
            ),
      child: Row(
        children: [
          IconButton(
            style: image == null
                ? null
                : IconButton.styleFrom(
                    backgroundColor: M3.surface,
                    minimumSize: const Size.square(44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
            tooltip: close ? 'Cerrar' : 'Volver',
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: Icon(
              close ? Icons.close : Icons.arrow_back_rounded,
              color: M3.ink,
            ),
          ),
          Expanded(
            child: Text(
              header,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: close ? 12 : 15,
                fontWeight: FontWeight.w700,
                letterSpacing: close ? 1.1 : 0,
                color: M3.ink,
              ),
            ),
          ),
          SizedBox(
            width: image == null ? 48 : 44,
            child: close ? null : const Center(child: Mark(light: true)),
          ),
        ],
      ),
    );
    return Celestial(
      tint: const Color(0xFF203535),
      safeTop: false,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (image == null)
                            bar
                          else
                            Stack(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: imageHeight * box.maxWidth / 430,
                                  child: Image.asset(
                                    'assets/m3/$image.webp',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Colors.transparent, M3.bg],
                                        stops: [0.76, 1],
                                      ),
                                    ),
                                  ),
                                ),
                                bar,
                              ],
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 12,
                              children: children,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          22,
                          24,
                          secondary == null && tabs == null ? 54 : 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 10,
                          children: [action, ?secondary],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ?tabs,
        ],
      ),
    );
  }
}

void openPage(BuildContext context, String route, [Object? args]) =>
    Navigator.pushNamed(context, route, arguments: args);

void finishAt(BuildContext context, String route) =>
    Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);

class JourneyPage extends StatelessWidget {
  const JourneyPage(
    this.header,
    this.title,
    this.subtitle, {
    super.key,
    this.art,
    this.height = 300,
    this.titleSize = 32,
    this.content = const [],
    this.button,
    this.next,
    this.secondary,
    this.back,
    this.tabs,
    this.center = false,
    this.thumbnail,
  });
  final String header, title, subtitle;
  final String? art, button, thumbnail;
  final double height, titleSize;
  final List<Widget> content;
  final VoidCallback? next, back;
  final Widget? secondary;
  final Preferences? tabs;
  final bool center;
  @override
  Widget build(BuildContext context) {
    final align = center ? TextAlign.center : TextAlign.start;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: align,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -.7,
            color: M3.ink,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            subtitle,
            textAlign: align,
            style: const TextStyle(color: M3.body, fontSize: 15, height: 1.35),
          ),
        ],
      ],
    );
    return RitualPage(
      key: ValueKey(title),
      header: header,
      image: art,
      imageHeight: height,
      onBack: back,
      close: center,
      tabs: tabs == null
          ? null
          : TabBarM3(
              index: 1,
              onSelect: (i) => finishAt(
                context,
                const ['/home', '/practices', '/signals', '/profile'][i],
              ),
              onQuick: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: M3.surface,
                builder: (_) => QuickSheet(preferences: tabs!),
              ),
            ),
      action: button == null
          ? const SizedBox.shrink()
          : JourneyButton(button!, next),
      secondary: secondary,
      children: [
        if (center) const SizedBox(height: 60),
        if (thumbnail == null)
          heading
        else
          Row(
            children: [
              Expanded(child: heading),
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  'assets/m3/$thumbnail.webp',
                  width: 86,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        if (art == null) const SizedBox(height: 14),
        ...content,
      ],
    );
  }
}

class JourneyButton extends StatelessWidget {
  const JourneyButton(
    this.label,
    this.onPressed, {
    super.key,
    this.emphasis = false,
  });
  final bool emphasis;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: M3.accent,
      foregroundColor: M3.bg,
    ),
    onPressed: onPressed,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: emphasis ? 22 : 16,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class Tile extends StatelessWidget {
  const Tile(
    this.title, {
    super.key,
    this.detail = '',
    this.tap,
    this.active = false,
    this.number,
    this.thumb,
    this.large = false,
    this.leading,
  });
  final String title, detail;
  final String? thumb;
  final VoidCallback? tap;
  final int? number;
  final Widget? leading;
  final bool active, large;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: active,
    button: tap != null,
    child: Material(
      color: active ? M3.accentSoft : M3.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: active ? M3.accent : M3.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tap,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 124 : 70),
          padding: large && thumb != null
              ? const EdgeInsets.only(left: 20)
              : EdgeInsets.all(thumb == null ? 14 : 9),
          child: Row(
            spacing: 10,
            children: [
              ?leading,
              if (thumb != null && !large)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/m3/$thumb.webp',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                  ),
                ),
              if (number != null)
                SizedBox(
                  width: 30,
                  child: Text(
                    '$number',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: M3.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: M3.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: large ? 20 : 16,
                        height: 1.2,
                      ),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        style: const TextStyle(
                          color: M3.body,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                  ],
                ),
              ),
              if (thumb != null && large)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/m3/$thumb.webp',
                    width:
                        MediaQuery.sizeOf(context).width.clamp(280, 430) * .28,
                    height: 128,
                    fit: BoxFit.cover,
                  ),
                )
              else if (thumb != null)
                const Icon(Icons.chevron_right, size: 18, color: M3.muted),
            ],
          ),
        ),
      ),
    ),
  );
}

class Choices extends StatelessWidget {
  const Choices(
    this.labels,
    this.index,
    this.select, {
    super.key,
    this.hint = '',
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> select;
  final String hint;
  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      for (final (i, label) in labels.indexed)
        Tile(
          label,
          number: i + 1,
          detail: i == index ? hint : '',
          active: i == index,
          tap: () => select(i),
        ),
    ],
  );
}

class NoteField extends StatelessWidget {
  const NoteField(
    this.label,
    this.value,
    this.change, {
    super.key,
    this.hint,
    this.lines = 2,
    this.error,
  });
  final String label, value;
  final String? hint, error;
  final int lines;
  final ValueChanged<String> change;
  @override
  Widget build(BuildContext context) => TextFormField(
    key: ValueKey(label),
    initialValue: value,
    onChanged: change,
    minLines: lines,
    maxLines: lines + 2,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelText: label,
      errorText: error,
      errorMaxLines: 3,
      hintText: hint,
      hintMaxLines: 3,
      filled: true,
      fillColor: M3.surface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: M3.border),
      ),
    ),
  );
}

class TileGrid extends StatelessWidget {
  const TileGrid(this.items, {super.key, this.columns = 2});
  final List<Widget> items;
  final int columns;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final count = (box.maxWidth / MediaQuery.textScalerOf(context).scale(105))
          .floor()
          .clamp(1, columns);
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final item in items)
            SizedBox(width: (box.maxWidth + 10) / count - 10, child: item),
        ],
      );
    },
  );
}

List<Map<String, dynamic>> notes(Preferences p, String key) {
  final data = p.journey[key];
  return data is List ? data.whereType<Map<String, dynamic>>().toList() : [];
}

mixin JourneySave<T extends StatefulWidget> on State<T> {
  bool saving = false;
  Future<void> save(
    Preferences p,
    String key,
    Map<String, Object>? entry, {
    required VoidCallback then,
    Map<String, Object?> extra = const {},
  }) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await p.saveJourney({
        ...extra,
        if (entry != null)
          key: [
            {'at': DateTime.now().toIso8601String(), ...entry},
            ...notes(p, key),
          ],
      });
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar. Vuelve a intentarlo.'),
          ),
        );
      }
      return;
    }
    if (mounted) {
      setState(() => saving = false);
      then();
    }
  }
}

class StepView extends StatelessWidget {
  const StepView({
    super.key,
    required this.first,
    required this.back,
    required this.child,
  });
  final bool first;
  final VoidCallback back;
  final Widget child;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: first,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && !first) back();
    },
    child: child,
  );
}
