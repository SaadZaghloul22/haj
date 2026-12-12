import '../l10n/lang.dart';
import 'guide.dart' as ar;
import 'guide.dart' show Dua, Grade, Guide, GuideStep, Miqat;
import 'tr_en.dart';
import 'tr_id.dart';
import 'tr_ur.dart';

/// Translated text of one guide step.
class StepTr {
  const StepTr(this.title, this.when, this.points, {this.tip});
  final String title;
  final String when;
  final List<String> points;
  final String? tip;
}

/// Translated text of one supplication (the Arabic text itself never changes).
class DuaTr {
  const DuaTr(this.title, this.meaning, this.source, {this.note});
  final String title;
  final String meaning;
  final String source;
  final String? note;
}

/// All translatable content for one language.
class ContentTr {
  const ContentTr({
    required this.grades,
    required this.guides,
    required this.steps,
    required this.duas,
    required this.mawaqit,
    required this.mawaqitNotes,
    required this.restrictions,
    required this.restrictionNotes,
    required this.pillars,
    required this.pillarNotes,
    required this.checklist,
    required this.groups,
    required this.sourcesNote,
    this.translit = true,
  });

  /// rukn, wajib, sunnah, info
  final Map<String, String> grades;

  /// guide id → [title, subtitle]
  final Map<String, List<String>> guides;
  final Map<String, StepTr> steps;
  final Map<String, DuaTr> duas;

  /// [name, known today as, for whom, distance], in the order of the Arabic list
  final List<List<String>> mawaqit;
  final List<String> mawaqitNotes;

  /// [restriction, details]
  final List<List<String>> restrictions;
  final List<String> restrictionNotes;
  final List<(String, List<String>)> pillars;
  final List<String> pillarNotes;

  /// checklist id → text
  final Map<String, String> checklist;

  /// Arabic group name → translated group name
  final Map<String, String> groups;
  final String sourcesNote;

  /// Show Latin transliteration under the Arabic text (Latin-script languages).
  final bool translit;
}

/// How to read each supplication in Latin letters (English and Indonesian).
const duaTranslit = <String, String>{
  'talbiya':
      "Labbayka Allāhumma labbayk, labbayka lā sharīka laka labbayk, inna l-hamda wa n-ni'mata laka wa l-mulk, lā sharīka lak",
  'ishtirat': 'Allāhumma mahillī haythu habastanī',
  'enterMosque': 'Allāhumma ftah lī abwāba rahmatik',
  'leaveMosque': 'Allāhumma innī as\'aluka min fadlik',
  'blackStone': 'Allāhu akbar',
  'betweenCorners': 'Rabbanā ātinā fi d-dunyā hasanatan wa fi l-ākhirati hasanatan wa qinā \'adhāba n-nār',
  'maqamVerse': 'Wattakhidhū min maqāmi Ibrāhīma musallā',
  'zamzam': 'Mā\'u Zamzama limā shuriba lah',
  'safaVerse': 'Inna s-Safā wa l-Marwata min sha\'ā\'iri llāh',
  'safaMarwaDhikr':
      'Lā ilāha illa llāhu wahdahū lā sharīka lah, lahu l-mulku wa lahu l-hamdu wa huwa \'alā kulli shay\'in qadīr, lā ilāha illa llāhu wahdah, anjaza wa\'dah, wa nasara \'abdah, wa hazama l-ahzāba wahdah',
  'saiGreen': 'Rabbi ghfir warham, innaka anta l-a\'azzu l-akram',
  'arafah': 'Lā ilāha illa llāhu wahdahū lā sharīka lah, lahu l-mulku wa lahu l-hamdu wa huwa \'alā kulli shay\'in qadīr',
  'mashar': 'Allāhu akbar, lā ilāha illa llāhu wahdahū lā sharīka lah',
  'stoning': 'Allāhu akbar',
  'sacrifice': 'Bismi llāhi wallāhu akbar, Allāhumma minka wa lak',
  'takbir': 'Allāhu akbar, Allāhu akbar, lā ilāha illa llāh, wallāhu akbar, Allāhu akbar, wa lillāhi l-hamd',
  'travel':
      'Allāhu akbar, Allāhu akbar, Allāhu akbar, subhāna lladhī sakhkhara lanā hādhā wa mā kunnā lahū muqrinīn, wa innā ilā rabbinā la-munqalibūn. Allāhumma innā nas\'aluka fī safarinā hādha l-birra wa t-taqwā, wa mina l-\'amali mā tardā. Allāhumma hawwin \'alaynā safaranā hādhā watwi \'annā bu\'dah. Allāhumma anta s-sāhibu fi s-safar, wa l-khalīfatu fi l-ahl. Allāhumma innī a\'ūdhu bika min wa\'thā\'i s-safar, wa ka\'ābati l-manzar, wa sū\'i l-munqalabi fi l-māli wa l-ahl',
};

/// The guide content in the app's current language.
Content get content => Content.of(L.current);

class Content {
  Content._({
    required this.umrah,
    required this.hajj,
    required this.allDuas,
    required this.mawaqit,
    required this.mawaqitNotes,
    required this.restrictions,
    required this.restrictionNotes,
    required this.pillars,
    required this.pillarNotes,
    required this.checklist,
    required this.sourcesNote,
    required this.grades,
  });

  final Guide umrah;
  final Guide hajj;
  final List<Dua> allDuas;
  final List<Miqat> mawaqit;
  final List<String> mawaqitNotes;
  final List<(String, String)> restrictions;
  final List<String> restrictionNotes;
  final List<(String, List<String>)> pillars;
  final List<String> pillarNotes;

  /// (id, text, group)
  final List<(String, String, String)> checklist;
  final String sourcesNote;
  final Map<Grade, String> grades;

  List<Guide> get guides => [umrah, hajj];

  static final Map<String, Content> _cache = {};
  static const Map<String, ContentTr> translations = {'en': contentEn, 'ur': contentUr, 'id': contentId};

  static Content of(String lang) => _cache[lang] ??= _build(translations[lang]);

  static Content _build(ContentTr? tr) {
    final grades = {
      for (final g in Grade.values) g: tr?.grades[g.name] ?? const {'rukn': 'ركن', 'wajib': 'واجب', 'sunnah': 'سنة', 'info': 'تنبيه'}[g.name]!,
    };
    if (tr == null) {
      return Content._(
        umrah: ar.umrah,
        hajj: ar.hajj,
        allDuas: ar.allDuas,
        mawaqit: ar.mawaqit,
        mawaqitNotes: ar.mawaqitNotes,
        restrictions: ar.restrictions,
        restrictionNotes: ar.restrictionNotes,
        pillars: ar.pillars,
        pillarNotes: ar.pillarNotes,
        checklist: ar.checklist,
        sourcesNote: ar.sourcesNote,
        grades: grades,
      );
    }
    Dua dua(Dua d) {
      final x = tr.duas[d.key];
      if (x == null) return d;
      return Dua(x.title, d.text, x.source,
          key: d.key,
          note: x.note,
          repeat: d.repeat,
          quran: d.quran,
          meaning: x.meaning,
          translit: tr.translit ? duaTranslit[d.key] : null);
    }

    Guide guide(Guide g) {
      final head = tr.guides[g.id];
      return Guide(g.id, head?[0] ?? g.title, head?[1] ?? g.subtitle, [
        for (final s in g.steps)
          GuideStep(
            id: s.id,
            title: tr.steps[s.id]?.title ?? s.title,
            when: tr.steps[s.id]?.when ?? s.when,
            points: tr.steps[s.id]?.points ?? s.points,
            grade: s.grade,
            duas: [for (final d in s.duas) dua(d)],
            tip: s.tip == null ? null : (tr.steps[s.id]?.tip ?? s.tip),
            counter: s.counter,
          ),
      ]);
    }

    return Content._(
      umrah: guide(ar.umrah),
      hajj: guide(ar.hajj),
      allDuas: [for (final d in ar.allDuas) dua(d)],
      mawaqit: [
        for (var i = 0; i < ar.mawaqit.length; i++)
          i < tr.mawaqit.length ? Miqat(tr.mawaqit[i][0], tr.mawaqit[i][1], tr.mawaqit[i][2], tr.mawaqit[i][3]) : ar.mawaqit[i],
      ],
      mawaqitNotes: tr.mawaqitNotes,
      restrictions: [for (final r in tr.restrictions) (r[0], r[1])],
      restrictionNotes: tr.restrictionNotes,
      pillars: tr.pillars,
      pillarNotes: tr.pillarNotes,
      checklist: [for (final c in ar.checklist) (c.$1, tr.checklist[c.$1] ?? c.$2, tr.groups[c.$3] ?? c.$3)],
      sourcesNote: tr.sourcesNote,
      grades: grades,
    );
  }
}
