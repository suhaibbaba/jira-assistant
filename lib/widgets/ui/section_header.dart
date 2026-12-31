import 'package:flutter/widgets.dart';
import 'package:triage/theme/desk_theme.dart';
import 'package:triage/widgets/ui/glass_surface.dart';

/// A large heading with a count, above a list of cards.
class SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const SectionHeader({super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Row(
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(title, style: t.heading),
          ),
        ),
        const SizedBox(width: 8),
        GlassSurface(
          borderRadius: BorderRadius.circular(t.pillHeight / 2),
          child: Container(
            constraints: BoxConstraints(
                minHeight: t.pillHeight, minWidth: t.pillHeight + 8),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text('$count', style: t.pill),
            ),
          ),
        ),
      ],
    );
  }
}
