import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'app_widgets.dart';
import 'parametros.dart';
import 'session.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final userController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final pass2Controller = TextEditingController();

  String error = "";
  bool loading = false;

  int userid = 0;

  String invalidPasswordMsg = 'Su contraseña debe tener:\nMínimo 8 caracteres\nMínimo una minúscula\nMínimo una mayúscula\nMínimo un número\nMínimo un símbolo';


  bool isValidEmail(String email) {
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
  );
  return emailRegex.hasMatch(email);
}
  String passwordError(String password) {
  if (password.length < 8)              return invalidPasswordMsg;
  if (!RegExp(r'[a-z]').hasMatch(password)) return invalidPasswordMsg;
  if (!RegExp(r'[A-Z]').hasMatch(password)) return invalidPasswordMsg;
  if (!RegExp(r'\d').hasMatch(password))    return invalidPasswordMsg;
  if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_-]').hasMatch(password)) {
    return invalidPasswordMsg;
  }
  return "";
}

  Future<void> register() async {
    setState(() {
      loading = true;
      error = "";
    });

    if (userController.text == '' || emailController.text == '' || passController.text == '' || pass2Controller.text == ''){
      setState(() {
        loading = false;
        error = "Por favor, rellene todos los datos.";
      });
      return;
    }

    if (!isValidEmail(emailController.text)) {
      setState(() {
        loading = false;
        error = "Correo electrónico inválido.";
      });
      return;
    }

    error = passwordError(passController.text);
    if (error != ""){
      setState(() {
        loading = false;
      });
      return;
    }

    if (passController.text != pass2Controller.text){
      setState(() {
        loading = false;
        error = "Contraseñas no coinciden";
      });
      return;
    }

    try {
      final response = await http
          .post(
            Uri.parse("$API_BASE_URL/register"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "username": userController.text,
              "email": emailController.text,
              "password": passController.text,
              "pass2": pass2Controller.text,
            }),
          )
          .timeout(const Duration(seconds: 60));

      final data = jsonDecode(response.body);

      // El usuario pudo salir de la pantalla durante la espera.
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      if (data["status"] == "RegistroExitoso") {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              title: const Text("Revisa tu correo"),
              content: const Text(
                "Te enviamos un link de verificación. "
                "Abre tu email y haz click en el enlace para activar tu cuenta. "
                "Si no lo encuentras revisa en spam.",
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacementNamed(context, "/login");
                  },
                  child: const Text("Ir a iniciar sesión"),
                ),
              ],
            ),
          );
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
                    icon: Icons.person_add_alt_1_rounded,
                    title: "Crear cuenta",
                  ),
                  const SizedBox(height: 32),
                  AppFormField(
                    controller: userController,
                    label: "Usuario",
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  AppFormField(
                    controller: emailController,
                    label: "Email",
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  AppFormField(
                    controller: passController,
                    label: "Contraseña",
                    icon: Icons.lock_outline_rounded,
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  AppFormField(
                    controller: pass2Controller,
                    label: "Confirme Contraseña",
                    icon: Icons.lock_outline_rounded,
                    obscureText: true,
                  ),
                  const SizedBox(height: 24),
                  if (loading)
                    const Center(
                      child: CircularProgressIndicator(color: kAppRed),
                    )
                  else
                    AppPillButton(label: "Registrarse", onPressed: register),
                  if (error.isNotEmpty) ...[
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
                      Navigator.pushReplacementNamed(context, "/login");
                    },
                    child: const Text("Ya tengo una cuenta"),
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
