import 'package:flutter/material.dart';
import '../theme/colors.dart';

class XendLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const XendLogo({super.key, this.size = 32, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _XMark(size: size),
        if (showWordmark) ...[
          const SizedBox(width: 8),
          Text(
            'xend',
            style: TextStyle(
              fontSize: size * 0.6,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              letterSpacing: 2,
            ),
          ),
        ],
      ],
    );
  }
}

class _XMark extends StatelessWidget {
  final double size;
  const _XMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _XMarkPainter(),
    );
  }
}

class _XMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = size.width * 0.22
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    final pad = size.width * 0.08;
    canvas.drawLine(Offset(pad, pad), Offset(size.width - pad, size.height - pad), paint);
    canvas.drawLine(Offset(size.width - pad, pad), Offset(pad, size.height - pad), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
