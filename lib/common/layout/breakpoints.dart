import 'package:flutter/widgets.dart';

/// Пороги адаптивной раскладки.
///
/// Решение принимается по ширине окна, а не по платформе: широкое окно
/// браузера и узкое окно того же приложения должны выглядеть по-разному.
abstract final class Breakpoints {
  static const double expanded = 840;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expanded;
}
