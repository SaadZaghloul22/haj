import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/content.dart';
import '../l10n/lang.dart';
import '../state/hajj_state.dart';
import '../widgets/language_picker.dart';
import 'counter_screen.dart';
import 'guide_screen.dart';
import 'reference_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HajjController>();
    void open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    final c = content;
    final umrah = c.umrah, hajj = c.hajj;
    final tiles = <_Tile>[
      _Tile(t('umrah_tile'), Icons.mosque_outlined, t('steps_n', [s.doneIn(umrah.steps.map((e) => e.id)), umrah.steps.length]),
          () => open(GuideScreen(umrah))),
      _Tile(t('hajj_tile'), Icons.terrain_outlined, t('stages_n', [s.doneIn(hajj.steps.map((e) => e.id)), hajj.steps.length]),
          () => open(GuideScreen(hajj))),
      _Tile(t('counter_tile'), Icons.timelapse, t('counter_sub'), () => open(const CounterScreen())),
      _Tile(t('duas_tile'), Icons.auto_awesome_outlined, t('duas_sub', [c.allDuas.length]), () => open(const DuasScreen())),
      _Tile(t('mawaqit_tile'), Icons.place_outlined, t('mawaqit_sub'), () => open(const MawaqitScreen())),
      _Tile(t('restr_tile'), Icons.block, t('restr_sub', [c.restrictions.length]), () => open(const RestrictionsScreen())),
      _Tile(t('pillars_tile'), Icons.rule, t('pillars_sub'), () => open(const PillarsScreen())),
      _Tile(t('check_tile'), Icons.luggage_outlined, '${s.checkedCount}/${c.checklist.length}', () => open(const ChecklistScreen())),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(t('app_name')),
        actions: [
          IconButton(
            key: const Key('lang'),
            tooltip: t('language'),
            icon: const Icon(Icons.translate),
            onPressed: () => showLanguagePicker(context),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'about' ? open(const AboutScreen()) : s.setThemeMode(int.parse(v)),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(value: '0', checked: s.themeMode == 0, child: Text(t('theme_system'))),
              CheckedPopupMenuItem(value: '1', checked: s.themeMode == 1, child: Text(t('theme_light'))),
              CheckedPopupMenuItem(value: '2', checked: s.themeMode == 2, child: Text(t('theme_dark'))),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'about', child: Text(t('about_menu'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _SeasonCard(season: s.season()),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [for (final t in tiles) _TileCard(t)],
          ),
        ],
      ),
    );
  }
}

class _Tile {
  const _Tile(this.title, this.icon, this.sub, this.onTap);
  final String title;
  final IconData icon;
  final String sub;
  final VoidCallback onTap;
}

class _TileCard extends StatelessWidget {
  const _TileCard(this.t);
  final _Tile t;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: t.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: scheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
              child: Icon(t.icon, color: scheme.primary),
            ),
            const Spacer(),
            Text(t.title, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, height: 1.3)),
            Text(t.sub, style: TextStyle(fontSize: 12, color: scheme.onSurface.withValues(alpha: .6))),
          ]),
        ),
      ),
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.season});
  final HajjSeason season;

  static const _stepIds = ['h8', 'h9', 'h10', 'h11', 'h11', 'h11'];

  @override
  Widget build(BuildContext context) {
    final idx = season.hajjDayIndex;
    final d = season.daysToArafah;
    final fmt = DateFormat('EEEE d MMMM yyyy', L.current);
    const white = Colors.white;
    final muted = Colors.white.withValues(alpha: .8);
    return Container(
      key: const Key('season'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [HajjColors.tealMid, HajjColors.teal],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('season', [season.hYear]), style: TextStyle(color: muted, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        if (idx != null) ...[
          Text(t('today_is', [t('day_$idx')]), style: const TextStyle(color: white, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () {
              final hajj = content.hajj;
              final i = hajj.steps.indexWhere((e) => e.id == _stepIds[idx]);
              Navigator.push(context, MaterialPageRoute(builder: (_) => StepScreen(guide: hajj, index: i)));
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(t('today_acts')),
          ),
        ] else ...[
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('$d', style: const TextStyle(color: white, fontSize: 44, fontWeight: FontWeight.w800, height: 1)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(d == 1 ? t('days_1') : (d <= 10 ? t('days_few') : t('days_many')),
                  style: const TextStyle(color: white, fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(t('arafah_on', [fmt.format(season.arafah)]), style: TextStyle(color: muted)),
          Text(t('eid_on', [fmt.format(season.eid)]), style: TextStyle(color: muted)),
        ],
        const SizedBox(height: 6),
        Text(t('umm_alqura'), style: TextStyle(color: muted, fontSize: 11)),
      ]),
    );
  }
}
