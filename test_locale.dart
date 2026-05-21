import 'dart:ui';

import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  print(
    "Is ku supported? ${GlobalMaterialLocalizations.delegate.isSupported(const Locale('ku'))}",
  );
  print(
    "Is ckb supported? ${GlobalMaterialLocalizations.delegate.isSupported(const Locale('ckb'))}",
  );
}
