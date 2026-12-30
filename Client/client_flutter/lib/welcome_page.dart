import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const secondary = Color(0xFFEF342A);
    const textColor = Color(0xFF1D1D1B);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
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
                    const Icon(
                      Icons.shield_rounded,
                      size: 34,
                      color: secondary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Fake News Detector",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Averigua si una noticia es real antes de creerla o compartirla.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Color(0xFF6C6C66)),
                    ),
                    const SizedBox(height: 24),
                    const _InfoItem(
                      icon: Icons.search_rounded,
                      title: "¿Cómo funciona?",
                      text:
                          "Ingresas el titular de una noticia y una IA busca "
                          "información en la web. Te entrega un porcentaje de "
                          "veracidad, una breve explicación y las fuentes, para "
                          "que puedas revisarlas tú mismo.",
                    ),
                    const SizedBox(height: 16),
                    const _InfoItem(
                      icon: Icons.mark_email_read_outlined,
                      title: "¿Qué necesito para usarla?",
                      text:
                          "Crear una cuenta y verificarla con el enlace que "
                          "te enviaremos por correo (si no te llega revisa en SPAM).",
                    ),
                    const SizedBox(height: 16),
                    const _InfoItem(
                      icon: Icons.card_giftcard_rounded,
                      title: "Pruébala gratis",
                      text:
                          "Crear tu cuenta es gratis y puedes revisar 20 titulares sin pagar nada. "
                    ),
                    const SizedBox(height: 16),
                    const _InfoItem(
                      icon: Icons.info_outline_rounded,
                      title: "¿Quieres saber más?",
                      text:
                          "En el menú hay una sección que explica el funcionamiento "
                          "en detalle, con consejos para obtener mejores "
                          "resultados.",
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 26),
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/info");
                          },
                          child: const Text("Ver más información"),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, "/register");
                      },
                      child: const Text("Crear cuenta"),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: secondary,
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: secondary, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, "/login");
                      },
                      child: const Text("Ya tengo cuenta"),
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

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _InfoItem({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 26, color: const Color(0xFFEF342A)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D1D1B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Color(0xFF1D1D1B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}