import 'app_logo.dart';
import 'app_widgets.dart';
import 'package:flutter/material.dart';

/// Explica cómo agregar la app (PWA) al inicio del teléfono, como
/// un atajo al sitio web.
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
                      "Crea un atajo en tu teléfono",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kAppText,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Agrega Fake News Detector a tu pantalla de inicio y ábrelo con un toque, sin escribir la dirección cada vez.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: kAppText),
                    ),
                    SizedBox(height: 24),
                    InfoSection(
                      icon: Icons.open_in_browser_rounded,
                      title: "¿Vienes de una red social?",
                      paragraphs: [
                        "Si abriste esta página desde Instagram, TikTok u otra app, entra a fake-news-detector.com directamente en Chrome o Safari. Desde esas apps normalmente no se puede crear el atajo.",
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
                        "Confirma tocando \"Instalar\" o \"Agregar\". Chrome puede llamarlo instalar, pero es este mismo sitio web con su propio ícono.",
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
                        "El atajo quedará junto a tus otras apps y abrirá este mismo sitio web a pantalla completa, sin la barra del navegador.",
                        "Puede que tengas que iniciar sesión de nuevo la primera vez. Si ya no lo quieres, puedes eliminarlo como cualquier otra app.",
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
