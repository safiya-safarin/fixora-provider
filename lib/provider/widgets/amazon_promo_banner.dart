import 'package:flutter/material.dart';

class AmazonPromoBanner extends StatelessWidget {
  final VoidCallback? onTap;

  const AmazonPromoBanner({super.key, this.onTap});

  static const _tealColor = Color(0xFF0F766E);
  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 124),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('amazon_promo_banner'),
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.white, Color(0xFFF4FFFC), Color(0xFFD9F8F1)],
                ),
                border: Border.all(color: const Color(0xFFBDEDE3)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7FBF6),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFF9DE8D9),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.campaign_rounded,
                                  color: _tealColor,
                                  size: 12,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Sponsored',
                                  style: TextStyle(
                                    color: _tealColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text.rich(
                            TextSpan(
                              style: TextStyle(
                                color: Color(0xFF102B46),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                              children: [
                                TextSpan(text: 'Grow Your Business\nwith '),
                                TextSpan(
                                  text: 'Amazon',
                                  style: TextStyle(color: _tealColor),
                                ),
                                TextSpan(text: ' Ads'),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Reach more customers',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF64798A),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            decoration: BoxDecoration(
                              color: _tealColor,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Start Advertising',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const SizedBox(
                      width: 112,
                      height: 104,
                      child: CustomPaint(painter: _AmazonGrowthPainter()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AmazonGrowthPainter extends CustomPainter {
  const _AmazonGrowthPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 112, size.height / 104);

    canvas.drawCircle(
      const Offset(69, 49),
      47,
      Paint()..color = const Color(0xFFB8F2E7).withValues(alpha: 0.6),
    );

    const barTops = [68.0, 57.0, 46.0, 34.0, 22.0];
    for (var index = 0; index < barTops.length; index++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(13 + index * 17, barTops[index], 12, 88 - barTops[index]),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF72DCCB),
            const Color(0xFF0F9F92),
            index / 4,
          )!,
      );
    }

    final arrowPaint = Paint()
      ..color = const Color(0xFF0F9F92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final arrow = Path()
      ..moveTo(7, 42)
      ..cubicTo(32, 45, 50, 26, 91, 13);
    canvas.drawPath(arrow, arrowPaint);
    canvas.drawPath(
      Path()
        ..moveTo(80, 8)
        ..lineTo(94, 11)
        ..lineTo(91, 25),
      arrowPaint,
    );

    final front = Path()
      ..moveTo(8, 57)
      ..lineTo(70, 57)
      ..lineTo(70, 94)
      ..lineTo(8, 91)
      ..close();
    final side = Path()
      ..moveTo(70, 57)
      ..lineTo(103, 51)
      ..lineTo(103, 88)
      ..lineTo(70, 94)
      ..close();
    final top = Path()
      ..moveTo(8, 57)
      ..lineTo(42, 48)
      ..lineTo(103, 51)
      ..lineTo(70, 57)
      ..close();

    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFD88A), Color(0xFFF2B94F)],
        ).createShader(const Rect.fromLTWH(8, 48, 62, 46)),
    );
    canvas.drawPath(
      side,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFECAF45), Color(0xFFD8912E)],
        ).createShader(const Rect.fromLTWH(70, 51, 33, 43)),
    );
    canvas.drawPath(top, Paint()..color = const Color(0xFFFFE2A6));
    canvas.drawLine(
      const Offset(70, 58),
      const Offset(70, 93),
      Paint()
        ..color = const Color(0xFFD8912E)
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      const Offset(42, 49),
      const Offset(42, 58),
      Paint()
        ..color = const Color(0xFFE6A541)
        ..strokeWidth = 6,
    );

    final smilePaint = Paint()
      ..color = const Color(0xFF182B3D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(19, 73)
        ..quadraticBezierTo(38, 87, 60, 74),
      smilePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(55, 72)
        ..lineTo(62, 73)
        ..lineTo(58, 79),
      Paint()
        ..color = const Color(0xFF182B3D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AmazonGrowthPainter oldDelegate) => false;
}
