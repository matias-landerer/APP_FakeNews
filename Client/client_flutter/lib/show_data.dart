import 'dart:convert';
import 'analysis_widgets.dart';
import 'app_widgets.dart';
import 'parametros.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class ShowDataPage extends StatefulWidget {
  final String? initialUserId;
  const ShowDataPage({super.key, this.initialUserId});
  @override
  State<ShowDataPage> createState() => _ShowDataPageState();
}

class _ShowDataPageState extends State<ShowDataPage> {
  bool loading = false;
  String error = "";
  bool autoLoaded = false;
  String? userId;
  List<List<dynamic>> rows = [];

  Future<void> showData(String userId) async {
    setState(() {
      loading = true;
      error = "";
    });

    try {
      final response = await http.get(
          Uri.parse("$API_BASE_URL/statistics"),
          headers: {"Authorization": "Bearer $userId"},
      ).timeout(const Duration(seconds: 60));

      // El usuario pudo salir de la pantalla durante la espera.
      if (!mounted) return;

      if (response.statusCode >= 400) {
        setState(() {
          loading = false;
          error = "Error ${response.statusCode} al obtener datos.";
          rows = [];
        });
        return;
      }

      final decoded = jsonDecode(response.body);
      final data = (decoded["data"] ?? []) as List<dynamic>;

      setState(() {
        rows = data.map((e) => List<dynamic>.from(e)).toList().reversed.toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = "No se pudo conectar al servidor.";
        rows = [];
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (autoLoaded) {
      return;
    }
    autoLoaded = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    final resolvedUserId = widget.initialUserId ?? (args is String ? args : null);

    if (resolvedUserId != null) {
      userId = resolvedUserId;
      showData(resolvedUserId);
    } else {
      setState(() {
        error = "No se recibió ID de usuario.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBackBar(context, title: "Historial"),
      body: SafeArea(child: _buildContenido()),
    );
  }

  Widget _buildContenido() {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: kAppRed));
    }
    if (error.isNotEmpty || rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            error.isNotEmpty ? error : "Sin datos para mostrar.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: error.isNotEmpty ? kAppRed : kAppText,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      itemCount: rows.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final row = rows[index];
        String campo(int i) => row.length > i ? (row[i]?.toString() ?? "") : "";

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _HistorialItem(
              titular: campo(0),
              score: campo(1),
              label: campo(2),
            ),
          ),
        );
      },
    );
  }
}

const double _radioCuadro = 24;
const Duration _duracionExpansion = Duration(milliseconds: 320);

/// Consulta de la lista. Al tocarla se pinta de rojo un instante y luego
/// se expande hasta llenar la pantalla.
class _HistorialItem extends StatefulWidget {
  final String titular;
  final String score;
  final String label;

  const _HistorialItem({
    required this.titular,
    required this.score,
    required this.label,
  });

  @override
  State<_HistorialItem> createState() => _HistorialItemState();
}

class _HistorialItemState extends State<_HistorialItem> {
  bool _presionado = false;
  bool _abierto = false;

  Future<void> _abrir() async {
    if (_abierto) return;
    _abierto = true;
    setState(() {
      _presionado = true;
    });
    // Deja ver el color antes de expandir.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;

    final navigator = Navigator.of(context);
    final cuadro = context.findRenderObject()! as RenderBox;
    final origen = cuadro.localToGlobal(
          Offset.zero,
          ancestor: navigator.context.findRenderObject(),
        ) &
        cuadro.size;

    // Al ser una ruta, también se cierra retrocediendo.
    final cierre = navigator.push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        transitionDuration: _duracionExpansion,
        reverseTransitionDuration: _duracionExpansion,
        pageBuilder: (context, animation, _) => _DetalleExpandido(
          animation: animation,
          origen: origen,
          titular: widget.titular,
          score: widget.score,
          label: widget.label,
        ),
      ),
    );

    // Ya quedó tapado: vuelve a blanco para cuando se cierre.
    await Future<void>.delayed(_duracionExpansion);
    if (!mounted) return;
    setState(() {
      _presionado = false;
    });
    await cierre;
    _abierto = false;
  }

  void _setPresionado(bool valor) {
    if (_abierto) return;
    setState(() {
      _presionado = valor;
    });
  }

  @override
  Widget build(BuildContext context) {
    final porcentaje = parsePorcentaje(widget.score);
    final textColor = _presionado ? Colors.white : kAppText;

    return InkWell(
      borderRadius: BorderRadius.circular(_radioCuadro),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: _abrir,
      onTapDown: (_) => _setPresionado(true),
      onTapCancel: () => _setPresionado(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: _presionado ? kAppRed : Colors.white,
          borderRadius: BorderRadius.circular(_radioCuadro),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.titular,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 19,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (porcentaje != null) ...[
              const SizedBox(width: 16),
              Text(
                "${porcentaje.toStringAsFixed(porcentaje % 1 == 0 ? 0 : 1)}%",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 10),
              ScoreCircle(porcentaje: porcentaje, conBorde: _presionado),
            ],
          ],
        ),
      ),
    );
  }
}

/// Consulta abierta: crece desde [origen], el lugar del cuadro en la lista,
/// y vuelve a él al cerrarse.
class _DetalleExpandido extends StatelessWidget {
  final Animation<double> animation;
  final Rect origen;
  final String titular;
  final String score;
  final String label;

  const _DetalleExpandido({
    required this.animation,
    required this.origen,
    required this.titular,
    required this.score,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pantalla = constraints.biggest;
            return AnimatedBuilder(
              animation: animation,
              // Ocupa siempre la pantalla completa, para que el texto no se
              // reacomode mientras el cuadro crece.
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: pantalla.width,
                maxWidth: pantalla.width,
                minHeight: pantalla.height,
                maxHeight: pantalla.height,
                child: _buildContenido(context),
              ),
              builder: (context, child) {
                final t = Curves.easeInOutCubic.transform(animation.value);
                final cerrando = animation.status == AnimationStatus.reverse;
                return Stack(
                  children: [
                    Positioned.fromRect(
                      rect: Rect.lerp(origen, Offset.zero & pantalla, t)!,
                      child: Material(
                        color: Color.lerp(
                          cerrando ? Colors.white : kAppRed,
                          kAppBackground,
                          t,
                        ),
                        borderRadius: BorderRadius.circular(
                          _radioCuadro * (1 - t),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Opacity(
                          opacity: const Interval(0.6, 1).transform(t),
                          child: child,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContenido(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: CircleIconButton(
                icon: Icons.close_rounded,
                tooltip: "Cerrar",
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          Expanded(
            child: AnalysisScroll(
              children: [
                AnalysisTitular(titular: titular),
                AnalysisVerdict(score: score, label: label),
                // Las fuentes no se guardan en la base de datos.
                const Text(
                  "El análisis fue realizado por una IA",
                  style: kAnalysisBoldStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
