import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/common/l10n/locale_cubit.dart';

class LocaleToggleButton extends StatelessWidget {
  const LocaleToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.switchLocaleTooltip,
      icon: const Icon(Icons.language),
      onPressed: () => context.read<LocaleCubit>().toggleLocale(),
    );
  }
}
