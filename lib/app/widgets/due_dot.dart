import 'package:flutter/material.dart';

/// Very small red dot with a wave around it
class DueDot extends StatefulWidget {
  const DueDot({super.key});

  @override
  State<DueDot> createState() => _DueDotState();
}

class _DueDotState extends State<DueDot> with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: 14,
        height: 14,
        child: AnimatedBuilder(
          animation: _wave,
          builder: (_, __) => Stack(
            alignment: Alignment.center,
            children: [
              _circle(
                6 + 8 * _wave.value,
                Colors.red.withValues(alpha: 0.5 * (1 - _wave.value)),
              ),
              _circle(6, Colors.red),
            ],
          ),
        ),
      ),
    );
  }
}
