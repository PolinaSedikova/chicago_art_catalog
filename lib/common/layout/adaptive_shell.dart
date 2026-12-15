import 'package:flutter/material.dart';
import 'package:chicago_art_catalog/common/layout/breakpoints.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_list_screen.dart';

/// Каркас из двух панелей: список слева, текущий маршрут справа.
///
/// В узком окне отдаёт единственный экран как есть.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.child});

  final Widget child;

  static const double listWidth = 420;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return child;

    return Row(
      children: [
        const SizedBox(width: listWidth, child: ArtworkListScreen()),
        const VerticalDivider(width: 1),
        // Свой мессенджер: сообщения правой колонки не накрывают список.
        Expanded(child: ScaffoldMessenger(child: child)),
      ],
    );
  }
}
