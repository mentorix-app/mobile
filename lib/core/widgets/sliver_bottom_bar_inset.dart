import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/theme/app_bottom_bar_inset.dart';

/// Пустое место в конце прокручиваемого экрана внутри оболочки с нижней панелью:
/// последняя карточка не прячется под стекло (`AppBottomBarInset`). Экран при этом
/// берёт `SafeArea(bottom: false)`, иначе отступ удвоится.
class SliverBottomBarInset extends StatelessWidget {
  const SliverBottomBarInset({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(height: AppBottomBarInset.of(context)),
    );
  }
}
