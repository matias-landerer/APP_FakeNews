import 'app_widgets.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Logo de la app (periódico y lupa) dibujado solo con líneas.
class AppLogo extends StatelessWidget {
  final double width;
  final Color color;

  const AppLogo({super.key, this.width = 84, this.color = kAppRed});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(
        width,
        width * _AppLogoPainter.alto / _AppLogoPainter.ancho,
      ),
      painter: _AppLogoPainter(color),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  // Medidas del dibujo original; se escala al tamaño pedido.
  static const double ancho = 108;
  static const double alto = 103;

  final Color color;

  const _AppLogoPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final periodico = Path()
      // Hoja principal
      ..moveTo(28, 25)
      ..lineTo(97, 18.5)
      ..quadraticBezierTo(102.5, 18, 103, 23.5)
      ..cubicTo(104, 44, 108, 62, 111, 78)
      ..quadraticBezierTo(112.8, 88, 103, 89)
      ..lineTo(42, 95)
      ..quadraticBezierTo(33, 96, 31, 87)
      ..cubicTo(27, 64, 24.5, 48, 23.5, 30)
      ..quadraticBezierTo(23.2, 25.5, 28, 25)
      ..close()
      // Hoja de atrás
      ..moveTo(15.5, 36)
      ..cubicTo(15.5, 56, 18, 76, 22.5, 92)
      ..quadraticBezierTo(25, 101, 34, 100.5)
      // Foto
      ..moveTo(33, 35.5)
      ..lineTo(41.5, 34.7)
      ..lineTo(43, 47.5)
      ..lineTo(34.5, 48.3)
      ..close()
      // Líneas de texto
      ..moveTo(36, 59.5)
      ..lineTo(50, 58.1)
      ..moveTo(38, 70.5)
      ..lineTo(47, 69.6)
      ..moveTo(82, 69)
      ..lineTo(98, 67.4)
      ..moveTo(80, 79.5)
      ..lineTo(99.5, 77.6);

    final brillo = Path()
      ..moveTo(61.5, 29)
      ..quadraticBezierTo(63.5, 22.5, 69.5, 20.5);

    const centroLente = Offset(73, 32);
    final mango = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-5.5, 3, 11, 46),
      const Radius.circular(4.5),
    );

    void dibujarMango(Paint paint) {
      canvas.save();
      canvas.translate(64.5, 53.5);
      canvas.rotate(20 * math.pi / 180);
      canvas.drawRRect(mango, paint);
      canvas.restore();
    }

    canvas.save();
    canvas.scale(size.width / ancho);
    canvas.translate(-9, -5);

    // En una capa aparte, para borrar del periódico la zona de la lupa y
    // dejar un margen transparente alrededor de ella.
    canvas.saveLayer(const Rect.fromLTWH(9, 5, ancho, alto), Paint());
    canvas.drawPath(periodico, linea);
    canvas.drawCircle(
      centroLente,
      27.5,
      Paint()..blendMode = BlendMode.clear,
    );
    dibujarMango(Paint()..blendMode = BlendMode.clear);
    dibujarMango(
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12,
    );
    canvas.restore();

    dibujarMango(linea);
    canvas.drawCircle(centroLente, 21.5, linea);
    canvas.drawPath(brillo, linea);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AppLogoPainter oldDelegate) => oldDelegate.color != color;
}
