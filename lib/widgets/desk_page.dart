import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

/// The large title and the scrolling list under it, the same on every view.
class DeskPage extends StatelessWidget {
  final String title;
  final List<Widget> slivers;

  /// Shown instead of the list when there is nothing in it.
  final Widget? empty;

  /// Stays under the list, so that showing it does not move the rows.
  final Widget? footer;

  const DeskPage({
    super.key,
    required this.title,
    required this.slivers,
    this.empty,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final t = DeskTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(t.pageLeft, 10, t.pageRight, 16),
          child:
              Semantics(header: true, child: Text(title, style: t.pageTitle)),
        ),
        Expanded(
          child: RepaintBoundary(
            child: CustomScrollView(
              slivers: [
                ...slivers,
                if (empty != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                          t.pageLeft, 60, t.pageRight, t.pageBottom),
                      child: Center(child: empty),
                    ),
                  ),
                SliverToBoxAdapter(
                    child: SizedBox(height: t.pageBottom - t.groupGap)),
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
                t.pageLeft, t.groupGap, t.pageRight, t.pageTop),
            child: footer,
          ),
      ],
    );
  }
}
