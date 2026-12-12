import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'strings.dart';

/// App language: Arabic, English, Urdu, Indonesian.
class L {
  L._();
  static const codes = ['ar', 'en', 'ur', 'id'];
  static const names = {'ar': 'العربية', 'en': 'English', 'ur': 'اردو', 'id': 'Bahasa Indonesia'};

  static String current = 'ar';
  static bool get isAr => current == 'ar';
  static bool get isRtl => current == 'ar' || current == 'ur';
  static TextDirection get direction => isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// Device language when it is one of ours ('in' is Indonesian on old Android), else English.
  static String fromSystem() {
    final code = ui.PlatformDispatcher.instance.locale.languageCode;
    return normalize(code);
  }

  static String normalize(String? code) {
    if (code == 'in') return 'id';
    return codes.contains(code) ? code! : 'en';
  }
}

/// UI text in the current language; `{0}`, `{1}` are replaced by [args].
String t(String key, [List<Object?> args = const []]) {
  var s = texts[L.current]?[key] ?? texts['en']?[key] ?? texts['ar']?[key] ?? key;
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}
