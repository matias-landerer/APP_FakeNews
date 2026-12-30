import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    const secondary = Color(0xFFEF342A);
    const textColor = Color(0xFF1D1D1B);

    return Scaffold(
      appBar: AppBar(),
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
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.shield_rounded,
                      size: 34,
                      color: secondary,
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Fake News Detector",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Bienvenido/a a Fake News Detector!!\n"
                      "Como el nombre lo indica, se trata de un detector de noticias falsas.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Color(0xFF6C6C66)),
                    ),
                    SizedBox(height: 24),
                    _InfoSection(
                      icon: Icons.search_rounded,
                      title: "¿CÓMO FUNCIONA?",
                      paragraphs: [
                        "Fácil. Solamente ingresas el titular de cualquier noticia, y la app te entregará un porcentaje de veracidad, "
                            "una descripción de por qué se llegó a esa conclusión y una listas con las fuentes que se usaron.",
                      ],
                    ),
                    SizedBox(height: 20),
                    _InfoSection(
                      icon: Icons.info_outline_rounded,
                      title: "CONSIDERACIONES IMPORTANTES:",
                      bulleted: true,
                      paragraphs: [
                        "El titular debe ser descriptivo. Hay muchas noticias con titulares muy vagos. Por ejemplo,"
                            " un reportaje que estudia el indice de felicidad en Chile podría llamarse \"¿Qué tan felices somos los chilenos?\""
                            " Lo cuál claramente no es suficiente para determinar su veracidad. Titulares como \"Presidente anuncia nueva ley\" también son vagos,"
                            " pues no se aclara el país ni la ley en específico (la app no asume que se trata de Chile o cualquier otro sitio).",
                        "El análisis de veracidad es hecho por una IA, por lo que es importante siempre revisar las fuentes entregadas en lugar de creer en el resultado"
                            " ciegamente.",
                        "Esta app es un detector de noticias falsas, NO ES UN LLM, si bien está construido a partir de uno, no se comporta"
                            " como tal, por lo que la manera correcta de usarla es introducir un titular de noticia o un acontecimiento leido en redes sociales"
                            " con el fin de saber si en verdad ocurrió. No funcionará bien si se le hacen preguntas, ni tampoco reaccionará si se le pide que"
                            " haga algo que no sea analizar un titular.",
                      ],
                    ),
                    SizedBox(height: 20),
                    _InfoSection(
                      icon: Icons.monetization_on_outlined,
                      title: "SISTEMA DE CRÉDITOS:",
                      paragraphs: [
                        "La compra de créditos adicionales está deshabilitada temporalmente."
                            " Pero una vez se habilite funcionará de la siguiente manera:",
                        "Cada análisis gasta un crédito, y para conseguir más se compra"
                            " un paquete. Al crear una cuenta se incluyen 20 créditos gratuitos.",
                        "Recomendación: probar bien la app con esos 20 créditos y si"
                            " la app resulta útil, evaluar si vale la pena obtener más.",
                      ],
                    ),
                    SizedBox(height: 20),
                    _InfoSection(
                      icon: Icons.mail_outline_rounded,
                      title: "IMPORTANTE",
                      paragraphs: [
                        "Por favor, cualquier tipo de error encontrado en la app"
                            " (ya sea en la verificación del titular, en la interfaz o en la conexión al servidor) comunicar a fake.news.detector.support@gmail.com",
                      ],
                    ),
                    SizedBox(height: 24),
                    Text(
                      "MUCHAS GRACIAS POR USAR LA APP :)",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: secondary,
                      ),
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

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> paragraphs;
  final bool bulleted;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.paragraphs,
    this.bulleted = false,
  });

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(
      fontSize: 15,
      height: 1.4,
      color: Color(0xFF1D1D1B),
    );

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
              for (final paragraph in paragraphs)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: bulleted
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("•  ", style: bodyStyle),
                            Expanded(child: Text(paragraph, style: bodyStyle)),
                          ],
                        )
                      : Text(paragraph, style: bodyStyle),
                ),
            ],
          ),
        ),
      ],
    );
  }
}