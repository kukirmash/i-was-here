import 'package:flutter/material.dart';

import '../agate/agate_view.dart';
import '../agate/genome.dart';
import '../agate/rarity.dart';
import '../i18n/app_strings.dart';
import '../theme/app_palette.dart';
import '../widgets/rarity_frame.dart';

/// Справочник: из чего складывается камень и какие у него бывают мутации.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  /// Декоративный образец: тот же генератор, но без привязки к пользователю.
  /// 2026-05-17T13:40Z.
  static const int _sampleMs = 1779025200000;

  /// Моменты, у камней которых ровно одна конкретная мутация.
  static const Map<String, int> _mutationSamples = <String, int>{
    MutationId.kintsugi: 1577838024680,
    MutationId.doubleGeode: 1577838943190,
    MutationId.mossDendrites: 1577837106170,
    MutationId.iridescence: 1577843719442,
    MutationId.eyeAgate: 1577858476836,
    MutationId.albino: 1577840290338,
    MutationId.obsidian: 1577836800000,
    MutationId.inclusion: 1577841453784,
  };

  /// Моменты для дорожки уровней редкости — по одному на ступень.
  static const List<int> _raritySamples = <int>[
    1577838024680,
    1577837106170,
    1577843719442,
    1577836800000,
    1577841453784,
    1577857129688,
    1577847087312,
    1577847454716,
    1577856823518,
    1578315894816,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
            children: <Widget>[
              Text(s.reference, style: theme.textTheme.labelSmall),
              const SizedBox(height: 16),
              Text(s.howStoneWorks, style: theme.textTheme.displaySmall),
              const SizedBox(height: 18),
              Text(
                s.infoIntro,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 36),
              const Center(
                child: AgateView(
                  createdAtMs: _sampleMs,
                  size: 190,
                  points: 110,
                  interactive: false,
                ),
              ),
              const SizedBox(height: 44),
              const Divider(),
              const SizedBox(height: 24),
              Text(s.sectionBase, style: theme.textTheme.labelSmall),
              const SizedBox(height: 12),
              _Row(label: s.timeOfDay, value: s.baseTimeOfDayRow),
              _Row(label: s.season, value: s.baseSeasonRow),
              _Row(label: s.ageLabel, value: s.baseAgeRow),
              _Row(label: s.moon, value: s.baseMoonRow),
              const Divider(),
              const SizedBox(height: 24),
              Text(s.sectionMutations, style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              Text(
                s.mutationsChanceNote,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 16),
              ...mutationCatalog.map((m) => _MutationRow(info: m)),
              const Divider(),
              const SizedBox(height: 24),
              Text(s.sectionRarity, style: theme.textTheme.labelSmall),
              const SizedBox(height: 12),
              Text(s.rarityNote, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 18,
                children: <Widget>[
                  for (final ms in _raritySamples) _RaritySample(createdAtMs: ms),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                s.levelsNote,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 128,
            child: Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _MutationRow extends StatelessWidget {
  const _MutationRow({required this.info});

  final MutationInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final s = AppStrings.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: <Widget>[
          AgateView(
            createdAtMs: InfoScreen._mutationSamples[info.id]!,
            size: 72,
            points: 60,
            interactive: false,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(s.mutationTitle(info.id), style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  s.mutationDescription(info.id),
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                s.oneIn((1 / info.chance).round()),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 2),
              Text(s.percent(info.chance), style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _RaritySample extends StatelessWidget {
  const _RaritySample({required this.createdAtMs});

  final int createdAtMs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final passport = AgateGenome.fromTimestamp(createdAtMs).passport();
    final level = rarityLevel(passport);

    return SizedBox(
      width: 116,
      child: Column(
        children: <Widget>[
          RarityFrame(
            level: level,
            child: AgateView(
              createdAtMs: createdAtMs,
              size: 86,
              points: 72,
              interactive: false,
            ),
          ),
          const SizedBox(height: 8),
          Text(s.rarityLabel(passport), style: theme.textTheme.labelSmall),
          Text(
            s.levelLabel(level),
            style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}
