import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'app_widgets.dart';
import 'parametros.dart';
import 'session.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();

  String error = "";
  bool loading = false;

  String userid = "";

  int _wrongPasswordAttempts = 0;
  static const int _maxAttempts = 5;
  static const int _lockoutSeconds = 15;
  int _lockoutSecondsLeft = 0;
  Timer? _lockoutTimer;

  bool get _isLockedOut => _lockoutSecondsLeft > 0;

  void _startLockout() {
    setState(() {
      _lockoutSecondsLeft = _lockoutSeconds;
      error = "";
    });
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() { _lockoutSecondsLeft--; });
      if (_lockoutSecondsLeft <= 0) {
        timer.cancel();
        setState(() { _wrongPasswordAttempts = 0; });
      }
    });
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController();
    String dialogError = '';
    String dialogSuccess = '';
    bool dialogLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Restablecer contraseña'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ingresa tu email y te enviaremos un enlace para cambiar tu contraseña.',
                  style: TextStyle(fontSize: 14, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                if (dialogError.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    dialogError,
                    style: const TextStyle(color: Color(0xFFEF342A), fontSize: 13),
                  ),
                ],
                if (dialogSuccess.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    dialogSuccess,
                    style: const TextStyle(color: Colors.green, fontSize: 13),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              if (dialogLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFEF342A),
                    ),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: dialogSuccess.isNotEmpty
                      ? null
                      : () async {
                          if (emailCtrl.text.trim().isEmpty) {
                            setDialogState(() => dialogError = 'Por favor, ingresa tu email.');
                            return;
                          }
                          setDialogState(() {
                            dialogLoading = true;
                            dialogError = '';
                          });
                          try {
                            final response = await http
                                .post(
                                  Uri.parse('$API_BASE_URL/forgot-password'),
                                  headers: {'Content-Type': 'application/json'},
                                  body: jsonEncode({'email': emailCtrl.text.trim()}),
                                )
                                .timeout(const Duration(seconds: 60));
                            final data = jsonDecode(response.body);
                            // El usuario pudo cerrar el diálogo durante la espera.
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              dialogLoading = false;
                              dialogSuccess = data['status'];
                            });
                          } catch (_) {
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              dialogLoading = false;
                              dialogError = 'No se pudo conectar al servidor.';
                            });
                          }
                        },
                  child: const Text('Enviar'),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> login() async {
    setState(() {
      loading = true;
      error = "";
    });

    if (userController.text == '' || passController.text == ''){
      setState(() {
        loading = false;
        error = "Por favor, rellene todos los datos.";
      });
      return;
    }

    try {
      final response = await http
          .post(
            Uri.parse("$API_BASE_URL/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "username_mail": userController.text,
              "password": passController.text,
            }),
          )
          .timeout(const Duration(seconds: 60));

      final data = jsonDecode(response.body);

      // El usuario pudo salir de la pantalla durante la espera.
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      if (data["status"] == "InicioExitoso") {
        userid = data["token"].toString();
        await saveSession(userid);
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          "/home",
          (route) => false,
          arguments: userid,
        );
      } else if (data["status"] == "Contraseña incorrecta") {
        _wrongPasswordAttempts++;
        if (_wrongPasswordAttempts >= _maxAttempts) {
          _startLockout();
        } else {
          setState(() {
            error = "Contraseña incorrecta. Intento $_wrongPasswordAttempts/$_maxAttempts.";
          });
        }
      } else {
        setState(() {
          error = data["status"];
        });
      }
    } on TimeoutException catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = "El servidor tardó demasiado en responder. Intenta de nuevo.";
      });
    } on SocketException catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error =
            "No se pudo conectar al servidor. Verifica tu conexión a internet.";
      });
    } on FormatException catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = "Error en la respuesta del servidor.";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = "Error inesperado: ${e.toString()}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBackBar(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppHeader(
                    icon: Icons.shield_rounded,
                    title: "Iniciar sesión",
                  ),
                  const SizedBox(height: 32),
                  AppFormField(
                    controller: userController,
                    label: "Usuario o Email",
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  AppFormField(
                    controller: passController,
                    label: "Contraseña",
                    icon: Icons.lock_outline_rounded,
                    obscureText: true,
                  ),
                  const SizedBox(height: 24),
                  if (loading)
                    const Center(
                      child: CircularProgressIndicator(color: kAppRed),
                    )
                  else if (_isLockedOut) ...[
                    AppPillButton(
                      label: "Espera $_lockoutSecondsLeft s",
                      onPressed: null,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Demasiados intentos fallidos.\nIntenta de nuevo en unos segundos.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kAppRed,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ] else
                    AppPillButton(label: "Entrar", onPressed: login),
                  if (error.isNotEmpty && !_isLockedOut) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: kAppRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/register");
                    },
                    child: const Text("Crear cuenta"),
                  ),
                  TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: const Text("¿Olvidaste tu contraseña?"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
