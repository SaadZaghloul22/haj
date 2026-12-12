import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hajj_guide/services/store_prompts.dart';
import 'package:hajj_guide/data/content.dart';
import 'package:hajj_guide/data/guide.dart';
import 'package:hajj_guide/l10n/lang.dart';
import 'package:hajj_guide/l10n/strings.dart';
import 'package:hajj_guide/main.dart';
import 'package:hajj_guide/state/hajj_state.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('season', () {
    test('Hajj 1448: Arafah falls in May 2027 (Umm al-Qura)', () {
      final s = HajjSeason.of(DateTime(2026, 11, 25));
      expect(s.hYear, 1448);
      expect(s.arafah.year, 2027);
      expect(s.arafah.month, 5);
      expect(s.eid.difference(s.arafah).inDays, 1);
      expect(s.hajjDayIndex, isNull);
      expect(s.daysToArafah, greaterThan(150));
    });

    test('during Hajj days the step index follows the day', () {
      final base = HajjSeason.of(DateTime(2026, 11, 25));
      final arafah = HajjSeason.of(base.arafah.add(const Duration(hours: 10)));
      expect(arafah.hYear, 1448);
      expect(arafah.hajjDayIndex, 1);
      expect(arafah.daysToArafah, 0);
      final after = HajjSeason.of(base.lastTashreeq.add(const Duration(days: 1)));
      expect(after.hYear, 1449);
    });

    test('offset shifts the dates', () {
      final a = HajjSeason.of(DateTime(2026, 11, 25));
      final b = HajjSeason.of(DateTime(2026, 11, 25), offset: 1);
      expect(b.arafah.difference(a.arafah).inDays, 1);
    });
  });

  group('content', () {
    test('ids unique, every step has points, every dua has a source', () {
      final ids = [for (final g in guides) ...g.steps.map((s) => s.id)];
      expect(ids.toSet().length, ids.length);
      for (final g in guides) {
        for (final s in g.steps) {
          expect(s.points, isNotEmpty, reason: s.id);
        }
      }
      for (final d in allDuas) {
        expect(d.source.trim(), isNotEmpty, reason: d.title);
        expect(d.text.trim(), isNotEmpty, reason: d.title);
      }
      expect(umrah.steps.length, 8);
      expect(mawaqit.length, 5);
      expect(checklist.map((c) => c.$1).toSet().length, checklist.length);
    });

    test('Umrah order: ihram, tawaf, sai, shaving', () {
      final t = umrah.steps.map((s) => s.title).toList();
      int at(String w) => t.indexWhere((x) => x.contains(w));
      expect(at('الإحرام من الميقات') < at('الطواف'), isTrue);
      expect(at('الطواف') < at('السعي'), isTrue);
      expect(at('السعي') < at('الحلق'), isTrue);
    });
  });

  group('state', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('progress, checklist and counters persist', () async {
      final prefs = await SharedPreferences.getInstance();
      final c = HajjController(prefs);
      await c.setDone('u1', true);
      await c.setChecked('doc1', true);
      await c.setCount('tawaf', 9);
      final again = HajjController(prefs);
      expect(again.isDone('u1'), isTrue);
      expect(again.doneIn(['u1', 'u2']), 1);
      expect(again.isChecked('doc1'), isTrue);
      expect(again.count('tawaf'), 7);
      await again.resetDone(['u1']);
      expect(again.isDone('u1'), isFalse);
    });
  });

  group('languages', () {
    test('every language has every UI string with the same placeholders', () {
      final keys = texts['ar']!.keys.toSet();
      for (final code in L.codes) {
        expect(texts[code]!.keys.toSet(), keys, reason: code);
        for (final k in keys) {
          final want = RegExp(r'\{\d\}').allMatches(texts['ar']![k]!).map((m) => m[0]).toSet();
          final got = RegExp(r'\{\d\}').allMatches(texts[code]![k]!).map((m) => m[0]).toSet();
          expect(got, want, reason: '$code/$k');
        }
      }
    });

    test('every translation covers the whole guide', () {
      for (final entry in Content.translations.entries) {
        final tr = entry.value, code = entry.key;
        for (final g in [umrah, hajj]) {
          expect(tr.guides[g.id], hasLength(2), reason: '$code ${g.id}');
          for (final st in g.steps) {
            final x = tr.steps[st.id];
            expect(x, isNotNull, reason: '$code ${st.id}');
            expect(x!.points.length, st.points.length, reason: '$code ${st.id} points');
            expect(x.tip != null, st.tip != null, reason: '$code ${st.id} tip');
          }
        }
        for (final d in allDuas) {
          final x = tr.duas[d.key];
          expect(x, isNotNull, reason: '$code ${d.key}');
          expect(x!.note != null, d.note != null, reason: '$code ${d.key} note');
          expect(x.meaning.trim(), isNotEmpty);
          if (tr.translit) expect(duaTranslit[d.key], isNotNull, reason: d.key);
        }
        expect(tr.mawaqit.length, mawaqit.length, reason: code);
        expect(tr.mawaqitNotes.length, mawaqitNotes.length, reason: code);
        expect(tr.restrictions.length, restrictions.length, reason: code);
        expect(tr.restrictionNotes.length, restrictionNotes.length, reason: code);
        expect(tr.pillars.length, pillars.length, reason: code);
        for (var i = 0; i < pillars.length; i++) {
          expect(tr.pillars[i].$2.length, pillars[i].$2.length, reason: '$code pillars $i');
        }
        expect(tr.pillarNotes.length, pillarNotes.length, reason: code);
        expect(tr.checklist.keys.toSet(), checklist.map((c) => c.$1).toSet(), reason: code);
        expect(tr.groups.keys.toSet(), checklist.map((c) => c.$3).toSet(), reason: code);
        expect(tr.grades.keys.toSet(), Grade.values.map((g) => g.name).toSet(), reason: code);
      }
    });

    test('translated content keeps the Arabic supplications and step ids', () {
      final en = Content.of('en');
      expect(en.umrah.title, 'Umrah step by step');
      expect(en.umrah.steps.map((s) => s.id), umrah.steps.map((s) => s.id));
      expect(en.umrah.steps[3].counter, 'tawaf');
      final t = en.allDuas.firstWhere((d) => d.key == 'talbiya');
      expect(t.text, talbiya.text);
      expect(t.translit, startsWith('Labbayka'));
      expect(Content.of('ur').allDuas.first.translit, isNull);
      expect(Content.of('ar').umrah, same(umrah));
      expect(Content.of('id').checklist.first.$3, 'Dokumen');
    });
  });

  testWidgets('home renders and opens the counter', (tester) async {
    await initializeDateFormatting('ar');
    SharedPreferences.setMockInitialValues({'app_lang': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ChangeNotifierProvider(create: (_) => HajjController(prefs), child: const HajjApp()));
    await tester.pumpAndSettle();
    expect(find.text('العمرة خطوة بخطوة'), findsOneWidget);
    await tester.ensureVisible(find.text('عداد الطواف والسعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عداد الطواف والسعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('counter-tap')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.textContaining('الشوط 2'), findsOneWidget);
  });

  testWidgets('English: language picker, translated steps and transliteration', (tester) async {
    for (final c in L.codes) {
      await initializeDateFormatting(c);
    }
    SharedPreferences.setMockInitialValues({'app_lang': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ChangeNotifierProvider(create: (_) => HajjController(prefs), child: const HajjApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lang')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pumpAndSettle();
    expect(prefs.getString('app_lang'), 'en');
    expect(find.text('Umrah step by step'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Umrah step by step'))), TextDirection.ltr);
    await tester.tap(find.text('Umrah step by step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entering ihram at the miqat'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('translit-talbiya')), 300, scrollable: find.byType(Scrollable).last);
    expect(find.byKey(const Key('meaning-talbiya')), findsOneWidget);
    // back to Arabic for the other tests
    L.current = 'ar';
  });

  test('a fresh install follows the device language; an old install stays Arabic', () async {
    SharedPreferences.setMockInitialValues({'done_steps': <String>['u1']});
    final prefs = await SharedPreferences.getInstance();
    HajjController(prefs, existing: true);
    expect(prefs.getString('app_lang'), 'ar');
    SharedPreferences.setMockInitialValues({});
    final fresh = await SharedPreferences.getInstance();
    HajjController(fresh);
    expect(L.codes, contains(fresh.getString('app_lang')));
    L.current = 'ar';
  });

  test('review prompt waits for real use', () {
    final now = DateTime(2027, 1, 10);
    expect(StorePrompts.reviewAllowed(launches: 5, first: now.subtract(const Duration(days: 4)), now: now), isTrue);
    expect(StorePrompts.reviewAllowed(launches: 5, first: now, now: now), isFalse);
  });
}
