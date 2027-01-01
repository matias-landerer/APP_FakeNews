import 'app_widgets.dart';
import 'package:flutter/material.dart';

// Widgets del resultado de un análisis, compartidos por home e historial.

const Color _colorFalso = Color(0xFFFF0000); // 0%
const Color _colorDudoso = Color(0xFFFFD400); // 50%
const Color _colorReal = Color(0xFF3FFF00); // 100%

const TextStyle kAnalysisBoldStyle = TextStyle(
  fontSize: 16,
  height: 1.45,
  fontWeight: FontWeight.w700,
  color: kAppText,
);

/// Extrae el porcentaje de un score como "90%", "87,5 %" o "90".
/// Retorna null si el texto no contiene un porcentaje reconocible.
double? parsePorcentaje(String score) {
  final match = RegExp(r'(\d+(?:[.,]\d+)?)\s*%').firstMatch(score);
  final numero = (match?.group(1) ?? score.trim()).replaceAll(',', '.');
  final valor = double.tryParse(numero);
  if (valor == null || !valor.isFinite) return null;
  return valor.clamp(0.0, 100.0).toDouble();
}

/// Interpola linealmente rojo (0%) -> amarillo (50%) -> verde (100%).
Color _colorPorPorcentaje(double porcentaje) {
  if (porcentaje <= 50) {
    return Color.lerp(_colorFalso, _colorDudoso, porcentaje / 50)!;
  }
  return Color.lerp(_colorDudoso, _colorReal, (porcentaje - 50) / 50)!;
}

/// Círculo de color según el porcentaje.
class ScoreCircle extends StatelessWidget {
  final double porcentaje;

  /// Borde blanco, para que se distinga sobre un fondo rojo.
  final bool conBorde;

  const ScoreCircle({
    super.key,
    required this.porcentaje,
    this.conBorde = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _colorPorPorcentaje(porcentaje),
        boxShadow: [
          if (conBorde) const BoxShadow(color: Colors.white, spreadRadius: 2),
        ],
      ),
    );
  }
}

/// Columna centrada y con scroll donde se muestra un análisis.
class AnalysisScroll extends StatelessWidget {
  final List<Widget> children;

  const AnalysisScroll({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Titular consultado, separado del resto por una línea.
class AnalysisTitular extends StatelessWidget {
  final String titular;

  const AnalysisTitular({super.key, required this.titular});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          titular,
          style: const TextStyle(
            fontSize: 18,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: kAppText,
          ),
        ),
        const SizedBox(height: 18),
        Divider(height: 1, color: Colors.black.withValues(alpha: 0.15)),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Veredicto con su círculo de color y la explicación.
class AnalysisVerdict extends StatelessWidget {
  final String score;
  final String label;

  const AnalysisVerdict({super.key, required this.score, required this.label});

  @override
  Widget build(BuildContext context) {
    final porcentaje = parsePorcentaje(score);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                "La noticia es $score real",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: kAppText,
                ),
              ),
            ),
            if (porcentaje != null) ...[
              const SizedBox(width: 16),
              ScoreCircle(porcentaje: porcentaje),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 16, height: 1.55, color: kAppText),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
