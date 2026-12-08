import 'package:flutter/material.dart';
import 'package:mentorix_app/features/arena/presentation/arena_motion.dart';

/// Число, у которого меняющиеся цифры прокатываются (как счёт в iOS): вверх,
/// если число выросло, вниз — если упало. Подход перенесён из
/// `AppRollingNumber` Addicted Gym; цвета и шрифт — из переданного [style].
///
/// TODO(arena): заменить общим виджетом в `lib/core/widgets`, когда он появится.
class ArenaRollingNumber extends StatefulWidget {
  const ArenaRollingNumber(this.text, {super.key, required this.style});

  /// Уже отформатированное значение: разделители и единицы стоят на месте.
  final String text;
  final TextStyle style;

  @override
  State<ArenaRollingNumber> createState() => _ArenaRollingNumberState();
}

class _ArenaRollingNumberState extends State<ArenaRollingNumber> {
  bool _up = true;

  static double? _value(String text) => double.tryParse(
    text.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.'),
  );

  @override
  void didUpdateWidget(ArenaRollingNumber old) {
    super.didUpdateWidget(old);
    final before = _value(old.text);
    final now = _value(widget.text);
    if (before != null && now != null && before != now) _up = now > before;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final chars = widget.text.characters.toList();
    final duration = ArenaMotion.of(context, ArenaMotion.medium);
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          for (var i = 0; i < chars.length; i++)
            ClipRect(
              child: AnimatedSwitcher(
                key: ValueKey('digit-${chars.length - i}'),
                duration: duration,
                switchInCurve: ArenaMotion.settle,
                switchOutCurve: ArenaMotion.settle,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.center,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(chars[i]);
                  final from = Offset(0, (_up == incoming) ? 0.6 : -0.6);
                  return SlideTransition(
                    position: Tween(
                      begin: from,
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(chars[i], key: ValueKey(chars[i]), style: style),
              ),
            ),
        ],
      ),
    );
  }
}
