import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/content.dart';
import '../l10n/lang.dart';
import '../state/hajj_state.dart';
import '../widgets/common.dart';

const appVersion = '1.1.0';

class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('duas_tile'))),
        body: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: content.allDuas.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => i == 0
              ? InfoCard(child: Text(t('duas_intro'), style: const TextStyle(height: 1.6)))
              : DuaCard(content.allDuas[i - 1]),
        ),
      );
}

class MawaqitScreen extends StatelessWidget {
  const MawaqitScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: .65);
    return Scaffold(
      appBar: AppBar(title: Text(t('mawaqit_tile'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final m in content.mawaqit)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: HajjColors.teal.withValues(alpha: .12), shape: BoxShape.circle),
                      child: const Icon(Icons.place_outlined, color: HajjColors.tealMid),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        Text(t('known_today', [m.today]), style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(m.forWho, style: TextStyle(fontSize: 13, color: muted)),
                      ]),
                    ),
                    Text(m.distance, style: TextStyle(fontSize: 12, color: muted)),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 4),
          for (final n in content.mawaqitNotes) Bullet(n),
          Text(t('approx'), style: TextStyle(fontSize: 12, color: muted)),
        ],
      ),
    );
  }
}

class RestrictionsScreen extends StatelessWidget {
  const RestrictionsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('restr_tile'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            for (var i = 0; i < content.restrictions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: HajjColors.rukn.withValues(alpha: .12),
                      foregroundColor: HajjColors.rukn,
                      child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    title: Text(content.restrictions[i].$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(content.restrictions[i].$2, style: const TextStyle(height: 1.5)),
                  ),
                ),
              ),
            SectionTitle(t('if_violated')),
            for (final n in content.restrictionNotes) Bullet(n, color: HajjColors.rukn),
          ],
        ),
      );
}

class PillarsScreen extends StatelessWidget {
  const PillarsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t('pillars_tile'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            // pillars and obligations alternate: Hajj pillars, Hajj obligations, Umrah pillars, Umrah obligations
            for (final (i, (title, items)) in content.pillars.indexed) ...[
              SectionTitle(title),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 2),
                  child: Column(children: [
                    for (final x in items) Bullet(x, color: i.isEven ? HajjColors.rukn : HajjColors.wajib),
                  ]),
                ),
              ),
            ],
            SectionTitle(t('difference')),
            for (final n in content.pillarNotes) Bullet(n),
          ],
        ),
      );
}

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<HajjController>();
    final groups = <String, List<(String, String, String)>>{};
    final checklist = content.checklist;
    for (final c in checklist) {
      groups.putIfAbsent(c.$3, () => []).add(c);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(t('checklist_title', [s.checkedCount, checklist.length])),
        actions: [
          IconButton(tooltip: t('clear_marks'), icon: const Icon(Icons.restart_alt), onPressed: s.checkedCount == 0 ? null : s.clearChecklist),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final g in groups.entries) ...[
            SectionTitle(g.key),
            Card(
              child: Column(children: [
                for (final c in g.value)
                  CheckboxListTile(
                    value: s.isChecked(c.$1),
                    onChanged: (v) => s.setChecked(c.$1, v ?? false),
                    title: Text(
                      c.$2,
                      style: TextStyle(
                        decoration: s.isChecked(c.$1) ? TextDecoration.lineThrough : null,
                        color: s.isChecked(c.$1) ? Theme.of(context).colorScheme.onSurface.withValues(alpha: .5) : null,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<HajjController>();
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: .7);
    return Scaffold(
      appBar: AppBar(title: Text(t('about'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(t('app_name'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(t('version_line', [appVersion]), style: TextStyle(color: muted, height: 1.6)),
          SectionTitle(t('sources')),
          Text(content.sourcesNote, style: TextStyle(color: muted, height: 1.7)),
          SectionTitle(t('hijri_fix')),
          Text(t('hijri_fix_body'),
              style: TextStyle(color: muted, height: 1.6)),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: -1, label: Text(t('minus_day'))),
              ButtonSegment(value: 0, label: Text(t('none'))),
              ButtonSegment(value: 1, label: Text(t('plus_day'))),
            ],
            selected: {s.hijriOffset.clamp(-1, 1)},
            onSelectionChanged: (v) => s.setHijriOffset(v.first),
          ),
        ],
      ),
    );
  }
}
