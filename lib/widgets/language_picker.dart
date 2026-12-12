import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/lang.dart';
import '../state/hajj_state.dart';

/// Bottom sheet listing the app languages; the app rebuilds in the chosen one.
Future<void> showLanguagePicker(BuildContext context) {
  final s = context.read<HajjController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t('language'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        for (final code in L.codes)
          ListTile(
            key: Key('lang-$code'),
            title: Text(L.names[code]!, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: code == L.current ? Icon(Icons.check_circle, color: Theme.of(c).colorScheme.primary) : null,
            onTap: () {
              Navigator.pop(c);
              s.setLang(code);
            },
          ),
        const SizedBox(height: 8),
      ]),
    ),
  );
}
