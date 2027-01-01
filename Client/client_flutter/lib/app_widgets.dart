import 'app_logo.dart';
import 'package:flutter/material.dart';

const Color kAppRed = Color(0xFFEF342A);
const Color kAppBackground = Color(0xFFE4E4D8);
const Color kAppText = Color(0xFF1D1D1B);
const Color kAppTextMuted = Color(0xFF6C6C66);

/// Botón circular de las esquinas (menú, cerrar, volver).
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: 26,
      style: IconButton.styleFrom(
        fixedSize: const Size(48, 48),
        foregroundColor: kAppText,
        backgroundColor:
            backgroundColor ?? Colors.black.withValues(alpha: 0.12),
      ),
      onPressed: onPressed,
    );
  }
}

/// Barra superior con título opcional y el botón circular para volver.
/// Si no hay una página anterior, no muestra el botón.
PreferredSizeWidget appBackBar(BuildContext context, {String? title}) {
  final canPop = Navigator.of(context).canPop();
  return AppBar(
    automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
    toolbarHeight: 72,
    leadingWidth: 72,
    titleSpacing: canPop ? 4 : 20,
    title: title != null
        ? Text(
            title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: kAppText,
            ),
          )
        : null,
    leading: canPop
        ? Center(
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: "Volver",
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          )
        : null,
  );
}

/// Encabezado centrado: logo de la app (o [icon], si se indica), título y
/// subtítulo opcional.
class AppHeader extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;

  const AppHeader({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 60, color: kAppRed)
        else
          const AppLogo(),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: kAppText,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 210),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.45,
                color: kAppText,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Campo de texto blanco y redondeado para los formularios.
class AppFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const AppFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 22, color: kAppRed),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: _border(BorderSide.none),
          enabledBorder: _border(BorderSide.none),
          focusedBorder: _border(
            const BorderSide(color: kAppRed, width: 1.5),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: side,
    );
  }
}

/// Botón principal de los formularios, con forma de píldora.
class AppPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        elevation: 0,
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

/// Sección con ícono rojo, título y párrafos, con viñetas o numerados si se
/// indica.
class InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> paragraphs;
  final bool bulleted;
  final bool numbered;

  const InfoSection({
    super.key,
    required this.icon,
    required this.title,
    required this.paragraphs,
    this.bulleted = false,
    this.numbered = false,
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
              for (final (index, paragraph) in paragraphs.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: bulleted || numbered
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              numbered ? "${index + 1}.  " : "•  ",
                              style: bodyStyle,
                            ),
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
