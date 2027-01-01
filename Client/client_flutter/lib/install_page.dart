import 'app_logo.dart';
import 'app_widgets.dart';
import 'package:flutter/material.dart';

/// Explica cómo instalar la app (PWA) desde el navegador del teléfono.
class InstallPage extends StatelessWidget {
  const InstallPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBackBar(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: AppLogo(width: 72)),
                    SizedBox(height: 8),
                    Text(
                      "¿Cómo descargar?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kAppText,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Instala la app en tu teléfono desde el navegador. Es gratis y no necesitas una tienda de aplicaciones.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: kAppText),
                    ),
                    SizedBox(height: 24),
                    InfoSection(
                      icon: Icons.open_in_browser_rounded,
                      title: "Antes de empezar",
                      paragraphs: [
                        "Si llegaste desde Instagram, TikTok u otra red social, abre fake-news-detector.com directamente en Chrome o Safari. Dentro de esas apps normalmente no se puede instalar.",
                      ],
                    ),
                    SizedBox(height: 20),
                    InfoSection(
                      icon: Icons.android_rounded,
                      title: "En Android (Chrome)",
                      numbered: true,
                      paragraphs: [
                        "Abre fake-news-detector.com en Chrome.",
                        "Toca los tres puntos de arriba a la derecha.",
                        "Elige \"Agregar a la pantalla principal\" o \"Instalar app\".",
                        "Confirma tocando \"Instalar\".",
                      ],
                    ),
                    SizedBox(height: 20),
                    InfoSection(
                      icon: Icons.phone_iphone_rounded,
                      title: "En iPhone (Safari)",
                      numbered: true,
                      paragraphs: [
                        "Abre fake-news-detector.com en Safari.",
                        "Toca el botón Compartir (el cuadrado con una flecha hacia arriba). Si no lo ves, toca primero los tres puntos.",
                        "Baja y elige \"Agregar a inicio\".",
                        "Si aparece \"Abrir como app web\", déjalo activado.",
                        "Toca \"Agregar\".",
                      ],
                    ),
                    SizedBox(height: 20),
                    InfoSection(
                      icon: Icons.check_circle_outline_rounded,
                      title: "¡Listo!",
                      paragraphs: [
                        "El ícono quedará junto a tus otras apps y se abrirá en su propia ventana, sin la barra del navegador.",
                        "Puede que tengas que iniciar sesión de nuevo la primera vez. Necesitas internet para usarla.",
                      ],
                    ),
                    SizedBox(height: 20),
                    InfoSection(
                      icon: Icons.help_outline_rounded,
                      title: "¿No aparece la opción?",
                      paragraphs: [
                        "Actualiza tu navegador y revisa que no estés en una ventana de incógnito. Los nombres pueden cambiar un poco según tu teléfono y su idioma.",
                      ],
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
