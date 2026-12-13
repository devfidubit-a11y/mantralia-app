import 'package:flutter/widgets.dart';

import 'pt_br.dart';

/// Traducción ligera: la clave es el texto en español ya escrito en la app,
/// así no hay que reescribir cada pantalla y el español sigue siendo el
/// original del diseño.
///
/// Las cadenas guardadas (intención, momento, temas) nunca pasan por aquí:
/// se guardan como identificadores para que cambiar de idioma no corrompa
/// los datos de la persona.
extension AppText on BuildContext {
  String t(String es) {
    if (Localizations.localeOf(this).languageCode != 'pt') return es;
    return ptBr[es] ?? es;
  }

  /// Español o portugués. Para composición de cadenas.
  String get languageCode => Localizations.localeOf(this).languageCode;
}
