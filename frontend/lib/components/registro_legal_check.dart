import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'textos_legales.dart';

/// Checkbox + texto con enlaces a Términos y Política de Privacidad.
class RegistroLegalCheck extends StatelessWidget {
  const RegistroLegalCheck({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final link = TextStyle(
      color: Colors.lightBlueAccent,
      decoration: TextDecoration.underline,
      decorationColor: Colors.lightBlueAccent,
      fontSize: 12,
      height: 1.35,
    );
    final normal = const TextStyle(
      color: Colors.white70,
      fontSize: 12,
      height: 1.35,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFC62828),
            side: const BorderSide(color: Colors.white54),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: normal,
              children: [
                const TextSpan(
                  text: 'Al registrarme, acepto los ',
                ),
                TextSpan(
                  text: 'Términos y Condiciones',
                  style: link,
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      TextosLegales.mostrar(
                        context,
                        titulo: TextosLegales.terminosTitulo,
                        cuerpo: TextosLegales.terminosCuerpo,
                      );
                    },
                ),
                const TextSpan(
                  text: ' y autorizo el tratamiento de mis datos personales '
                      'conforme a la ',
                ),
                TextSpan(
                  text: 'Política de Privacidad',
                  style: link,
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      TextosLegales.mostrar(
                        context,
                        titulo: TextosLegales.privacidadTitulo,
                        cuerpo: TextosLegales.privacidadCuerpo,
                      );
                    },
                ),
                const TextSpan(
                  text: ' de El Rincón de Adri (Ley 1581 de 2012).',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
