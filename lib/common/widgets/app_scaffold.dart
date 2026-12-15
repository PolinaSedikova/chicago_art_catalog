import 'package:flutter/material.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/common/widgets/locale_toggle_button.dart';
import 'package:chicago_art_catalog/common/widgets/theme_toggle_button.dart';

/// Общая шапка приложения: одинаковый набор переключателей на всех экранах.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
  });

  final Widget body;
  final Widget? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: title ?? Text(context.l10n.catalogTitle),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          ...actions,
          const LocaleToggleButton(),
          const ThemeToggleButton(),
        ],
      ),
      body: body,
    );
  }
}
