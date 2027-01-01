import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'app_widgets.dart';
import 'parametros.dart';
import 'session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const Color _colorFalso = Color(0xFFFF0000); // 0%
const Color _colorDudoso = Color(0xFFFFD400); // 50%
const Color _colorReal = Color(0xFF3FFF00); // 100%

/// Extrae el porcentaje de un score como "90%", "87,5 %" o "90".
/// Retorna null si el texto no contiene un porcentaje reconocible.
double? _parsePorcentaje(String score) {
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

class HomePage extends StatefulWidget {
  final String? initialUserId;
  const HomePage({super.key, this.initialUserId});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  String? userId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _verifyPendingPayments().then((_) => _fetchUserInfo());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    final resolvedUserId = widget.initialUserId ?? (args is String ? args : null);
    if (resolvedUserId != null && userId != resolvedUserId) {
      userId = resolvedUserId;
      _fetchUserInfo();
    }
  }

  Future<void> _fetchUserInfo() async {
    if (userId == null) return;
    try {
      final response = await http
          .get(Uri.parse("$API_BASE_URL/user/me"),
          headers: {"Authorization": "Bearer $userId"},
          ).timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            username = data["username"] ?? "";
            creditos = data["creditos"] ?? 0;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _verifyPendingPayments() async {
    if (userId == null) return;
    try {
      await http
          .post(
            Uri.parse("$API_BASE_URL/verify-pending-payments"),
            headers: {"Authorization": "Bearer $userId"},
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {}
  }

  final controller = TextEditingController();
  String titularEnviado = ""; // El que se está analizando.
  String titularAnalizado = ""; // El del resultado en pantalla.
  String score = "";
  String label = "";
  List<Map<String, String>> fuentes = [];
  String error = "";
  bool loading = false;
  bool showOptions = false;
  String username = "";
  int creditos = 0;

  /// Muestra el error y devuelve el titular al campo para poder reintentar.
  void _mostrarError(String mensaje) {
    if (!mounted) return;
    setState(() {
      error = mensaje;
      if (controller.text.isEmpty) {
        controller.value = TextEditingValue(
          text: titularEnviado,
          selection: TextSelection.collapsed(offset: titularEnviado.length),
        );
      }
    });
  }

  Future<void> enviarTitular() async {
    final titular = controller.text.trim();
    if (titular.isEmpty) {
      setState(() {
        error = "Debe ingresar algún titular.";
      });
      return;
    }

    setState(() {
      loading = true;
      error = "";
      titularEnviado = titular;
      controller.clear();
    });

    try {
      final response = await http
          .post(
            Uri.parse("$API_BASE_URL/analyze"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $userId",
              },
            body: jsonEncode({"titular": titular}),
          )
          .timeout(const Duration(seconds: 60));

      final data = jsonDecode(response.body);

      if (response.statusCode == 401 &&
          (data["status"] as String? ?? "").contains("revocada")) {
        await clearSession();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, "/login", (r) => false);
        }
        return;
      }

      if (response.statusCode != 200) {
        _mostrarError(switch (response.statusCode) {
          402 => "Error: No tiene suficientes créditos.",
          503 => "Error: Servidor en mantenimiento. Por favor intentar más tarde.",
          _ => data["status"]?.toString() ?? "Error inesperado.",
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        titularAnalizado = titular;
        final resultado = data["resultado"] ?? {};
        score = (resultado["score"] ?? "").toString();
        label = (resultado["label"] ?? "").toString();

        final fuentesData = resultado["fuentes"];
        if (fuentesData is List) {
          fuentes = fuentesData
              .whereType<Map>()
              .map((e) => {
                    "uri": e["uri"]?.toString() ?? "",
                    "title": e["title"]?.toString() ?? "",
                  })
              .toList();
        } else {
          fuentes = [];
        }

        error = "";
      });
      _fetchUserInfo();
    } on TimeoutException catch (_) {
      _mostrarError("El servidor tardó demasiado en responder. Intenta de nuevo.");
    } on SocketException catch (_) {
      _mostrarError("No se pudo conectar al servidor. Verifica tu conexión a internet.");
    } on FormatException catch (_) {
      _mostrarError("Error en la respuesta del servidor.");
    } catch (e) {
      _mostrarError("Error inesperado: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  bool get _hayResultado =>
      score.isNotEmpty || label.isNotEmpty || fuentes.isNotEmpty;

  void _cerrarMenu() {
    setState(() {
      showOptions = false;
    });
  }

  Future<void> _abrirFuente(String uri) async {
    final url = Uri.parse(uri);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: CircleIconButton(
                      icon: Icons.more_vert_rounded,
                      tooltip: "Mostrar opciones",
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          showOptions = true;
                        });
                      },
                    ),
                  ),
                ),
                Expanded(child: _buildContenido()),
                _buildEntrada(),
              ],
            ),
          ),
          // Fondo oscurecido: al tocarlo se cierra el menú.
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !showOptions,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: showOptions ? 1 : 0,
                child: GestureDetector(
                  onTap: _cerrarMenu,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ),
          _buildMenu(),
        ],
      ),
    );
  }

  Widget _buildContenido() {
    if (loading) return _buildCargando();
    if (_hayResultado) return _buildResultado();
    return const Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: AppHeader(
          icon: Icons.shield_rounded,
          title: "Fake News Detector",
          subtitle: "Ingresa el titular para estimar si es real o falso.",
        ),
      ),
    );
  }

  /// Titular consultado, separado del resto por una línea.
  List<Widget> _buildTitular(String titular) {
    return [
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
    ];
  }

  Widget _buildScroll(List<Widget> children) {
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

  Widget _buildCargando() {
    return _buildScroll([
      ..._buildTitular(titularEnviado),
      const SizedBox(height: 20),
      const Center(child: CircularProgressIndicator(color: kAppRed)),
      const SizedBox(height: 16),
      const Text(
        "Esto podría tardar varios segundos",
        textAlign: TextAlign.center,
        style: TextStyle(color: kAppText),
      ),
    ]);
  }

  Widget _buildResultado() {
    final porcentaje = _parsePorcentaje(score);
    const textStyle = TextStyle(fontSize: 16, height: 1.55, color: kAppText);
    const boldStyle = TextStyle(
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w700,
      color: kAppText,
    );

    return _buildScroll([
      ..._buildTitular(titularAnalizado),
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
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _colorPorPorcentaje(porcentaje),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 12),
      Text(label, style: textStyle),
      const SizedBox(height: 20),
      const Text("Fuentes:", style: boldStyle),
      const SizedBox(height: 12),
      for (final fuente in fuentes) _buildFuente(fuente),
      const SizedBox(height: 12),
      const Text(
        "El análisis fue realizado por una IA, revisar las fuentes",
        style: boldStyle,
      ),
    ]);
  }

  Widget _buildFuente(Map<String, String> fuente) {
    const linkColor = Color(0xFF2196F3);
    final uri = fuente["uri"] ?? "";
    final title = fuente["title"] ?? "";

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _abrirFuente(uri),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title.isNotEmpty ? title : uri,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: kAppText,
                      decoration: TextDecoration.underline,
                      decorationColor: linkColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.arrow_outward_rounded,
                  size: 20,
                  color: linkColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Error (si hay) y tarjeta inferior para escribir el titular.
  Widget _buildEntrada() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error.isNotEmpty) ...[
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kAppRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 10, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCampoTitular(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller,
                        builder: (context, value, _) => Text(
                          "${value.text.characters.length}/280",
                          style: const TextStyle(
                            fontSize: 13,
                            color: kAppTextMuted,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.only(left: 20, right: 16),
                          elevation: 0,
                          shape: const StadiumBorder(),
                          disabledBackgroundColor: kAppRed.withValues(
                            alpha: 0.45,
                          ),
                          disabledForegroundColor: Colors.white,
                        ),
                        onPressed: loading ? null : enviarTitular,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Analizar"),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_upward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampoTitular() {
    return Focus(
      onKeyEvent: (node, event) {
        if (kIsWeb &&
            event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.enter) {
          final shiftPressed = HardwareKeyboard.instance.isShiftPressed;
          if (!shiftPressed) {
            if (!loading) enviarTitular();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: TextField(
        controller: controller,
        autofocus: kIsWeb,
        minLines: 2,
        maxLines: 6,
        maxLength: 280,
        keyboardType: TextInputType.multiline,
        style: const TextStyle(fontSize: 17, height: 1.3, color: kAppText),
        decoration: const InputDecoration(
          hintText: "Titular de la noticia",
          hintStyle: TextStyle(color: kAppTextMuted),
          counterText: "", // El contador va junto al botón.
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.only(right: 10),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildMenu() {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      top: 0,
      bottom: 0,
      right: showOptions ? 0 : -320,
      width: 292,
      child: Material(
        elevation: 10,
        color: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          left: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: "Ocultar opciones",
                    backgroundColor: kAppBackground,
                    onPressed: _cerrarMenu,
                  ),
                ),
              ),
              _MenuItem(
                icon: Icons.history_rounded,
                label: "Historial de consultas",
                onSelected: () {
                  _cerrarMenu();
                  Navigator.pushNamed(
                    context,
                    "/statistics",
                    arguments: userId,
                  );
                },
              ),
              if (PAYMENTS_ENABLED)
                _MenuItem(
                  icon: Icons.monetization_on_outlined,
                  label: "Más créditos",
                  onSelected: () {
                    _cerrarMenu();
                    Navigator.pushNamed(
                      context,
                      "/buy-credits",
                      arguments: userId,
                    );
                  },
                ),
              _MenuItem(
                icon: Icons.help_outline_rounded,
                label: "¿Cómo usar?",
                onSelected: () {
                  _cerrarMenu();
                  Navigator.pushNamed(context, "/info");
                },
              ),
              _MenuItem(
                icon: Icons.logout_rounded,
                label: "Cerrar sesión",
                onSelected: () async {
                  await clearSession();
                  if (!mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    "/login",
                    (route) => false,
                  );
                },
              ),
              const Spacer(),
              const Divider(height: 1, indent: 12, endIndent: 12),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username.isNotEmpty ? username : "...",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kAppText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "$creditos créditos",
                      style: const TextStyle(
                        fontSize: 14,
                        color: kAppTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opción del menú. Al tocarla se pinta de rojo un instante y luego
/// ejecuta la acción.
class _MenuItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onSelected;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onSelected,
  });

  @override
  State<_MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<_MenuItem> {
  bool _presionado = false;
  bool _ejecutando = false;

  Future<void> _onTap() async {
    if (_ejecutando) return;
    _ejecutando = true;
    setState(() {
      _presionado = true;
    });
    // Deja ver el color antes de cambiar de página.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    widget.onSelected();
    // Vuelve a su color cuando el menú ya se cerró.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _presionado = false;
      _ejecutando = false;
    });
  }

  void _setPresionado(bool valor) {
    if (_ejecutando) return;
    setState(() {
      _presionado = valor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: _onTap,
          onTapDown: (_) => _setPresionado(true),
          onTapCancel: () => _setPresionado(false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _presionado ? kAppRed : kAppRed.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  size: 22,
                  color: _presionado ? Colors.white : kAppRed,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _presionado ? Colors.white : kAppText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
