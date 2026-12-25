import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
  String score = "";
  String label = "";
  List<Map<String, String>> fuentes = [];
  String error = "";
  bool loading = false;
  bool showOptions = false;
  String username = "";
  int creditos = 0;

  Future<void> enviarTitular() async {
    setState(() {
      loading = true;
      error = "";
    });

    if (controller.text == '') {
      setState(() {
        loading = false;
        error = "Debe ingresar algún titular.";
      });
      return;
    }

    try {
      final response = await http
          .post(
            Uri.parse("$API_BASE_URL/analyze"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $userId",
              },
            body: jsonEncode({"titular": controller.text}),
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
        setState(() {
          error = switch (response.statusCode) {
            402 => "Error: No tiene suficientes créditos.",
            503 => "Error: Servidor en mantenimiento. Por favor intentar más tarde.",
            _ => data["status"]?.toString() ?? "Error inesperado.",
          };
        });
        return;
      }

      setState(() {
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
      setState(() {
        error = "El servidor tardó demasiado en responder. Intenta de nuevo.";
      });
    } on SocketException catch (_) {
      setState(() {
        error =
            "No se pudo conectar al servidor. Verifica tu conexión a internet.";
      });
    } on FormatException catch (_) {
      setState(() {
        error = "Error en la respuesta del servidor.";
      });
    } catch (e) {
      setState(() {
        error = "Error inesperado: ${e.toString()}";
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const secondary = Color(0xFFEF342A);
    final porcentaje = _parsePorcentaje(score);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: showOptions ? "Ocultar opciones" : "Mostrar opciones",
            icon: const Icon(Icons.more_vert),
            iconSize: 38,
            style: IconButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.12),
            ),
            onPressed: () {
              setState(() {
                showOptions = !showOptions;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Fake News Detector",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1D1D1B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Ingresa el titular para estimar si es real o falso.",
                          style: TextStyle(color: Color(0xFF6C6C66)),
                        ),
                        const SizedBox(height: 20),
                        Focus(
                          onKeyEvent: (node, event) {
                            if (kIsWeb &&
                                event is KeyDownEvent &&
                                event.logicalKey == LogicalKeyboardKey.enter) {
                              final shiftPressed =
                                  HardwareKeyboard.instance.isShiftPressed;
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
                            maxLines: 8,
                            maxLength: 280,
                            keyboardType: TextInputType.multiline,
                            decoration: const InputDecoration(
                              labelText: "Titular de la noticia",
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (loading) ...[
                          const Center(
                            child: CircularProgressIndicator(color: secondary),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "Esto podría tardar varios segundos",
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (!loading)
                          ElevatedButton(
                            onPressed: enviarTitular,
                            child: const Text("Analizar"),
                          ),
                        if (error.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (score.isNotEmpty ||
                            label.isNotEmpty ||
                            fuentes.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE4E4D8),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: secondary.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        "La noticia es $score real",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (porcentaje != null) ...[
                                      const SizedBox(width: 24),
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _colorPorPorcentaje(porcentaje),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(label),
                                const SizedBox(height: 10),
                                const Text(
                                  "Fuentes:",
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 8),
                                ...fuentes.map(
                                  (fuente) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Material(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        overlayColor:
                                            WidgetStateProperty.resolveWith((
                                              states,
                                            ) {
                                              if (states.contains(
                                                WidgetState.pressed,
                                              )) {
                                                return Colors.black.withValues(
                                                  alpha: 0.10,
                                                );
                                              }
                                              return null;
                                            }),
                                        onTap: () async {
                                          final url = Uri.parse(fuente["uri"]!);
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(
                                              url,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                "• ",
                                                style: TextStyle(fontSize: 16),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  fuente["title"]!.isNotEmpty ? fuente["title"]! : fuente["uri"]!,
                                                  style: const TextStyle(
                                                    color: Color(0xFF2196F3),
                                                    decoration: TextDecoration
                                                        .underline,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "El análisis fue realizado por una IA, revisar las fuentes",
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            top: 0,
            bottom: 0,
            right: showOptions ? 0 : -260,
            width: 260,
            child: Material(
              elevation: 10,
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(topLeft: Radius.circular(24)),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                left: false,
                right: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              "/statistics",
                              arguments: userId,
                            );
                          },
                          child: const Text("Historial de consultas"),
                        ),
                      ),
                      if (PAYMENTS_ENABLED) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() { showOptions = false; });
                              Navigator.pushNamed(
                                context,
                                "/buy-credits",
                                arguments: userId,
                              );
                            },
                            child: const Text("Más créditos"),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/info");
                          },
                          child: const Text("¿Cómo usar?"),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await clearSession();
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              "/login",
                              (route) => false,
                            );
                          },
                          child: const Text("Cerrar sesión"),
                        ),
                      ),
                      const Spacer(),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 18, color: Color(0xFF6C6C66)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              username.isNotEmpty ? username : "...",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.monetization_on_outlined, size: 18, color: Color(0xFF6C6C66)),
                          const SizedBox(width: 8),
                          Text(
                            "$creditos créditos",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6C6C66),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}