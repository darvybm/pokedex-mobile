import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_natures.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/l10n/generated/app_localizations.dart';
import 'package:pokedex/presentation/battle_names.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_widgets.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/option_sheet.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Edits how one team member battles: moves, ability, item, nature, EVs.
class SetEditorScreen extends ConsumerWidget {
  const SetEditorScreen({super.key, required this.teamId, required this.pokemon});

  final int teamId;
  final PokemonSummary pokemon;

  static Future<void> open(
    BuildContext context, {
    required int teamId,
    required PokemonSummary pokemon,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SetEditorScreen(teamId: teamId, pokemon: pokemon),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (teamId, pokemon.id);
    final member = ref.watch(memberSetProvider(key));
    final species = ref.watch(battleSpeciesProvider(pokemon.id));
    final options = species.value == null ? null : ref.watch(setOptionsProvider(species.value!));

    return Scaffold(
      body: SafeArea(
        child: switch ((member, options)) {
          (AsyncData(:final value), AsyncData(value: final options)?) => _Editor(
            // A new key resets the draft when the saved set changes.
            key: ValueKey(value),
            teamId: teamId,
            pokemon: pokemon,
            initial: value.set,
            edited: value.edited,
            options: options,
          ),
          (AsyncError(:final error), _) || (_, AsyncError(:final error)?) => ErrorView(
            error: error,
            onRetry: () {
              ref.invalidate(memberSetProvider(key));
              ref.invalidate(battleSpeciesProvider(pokemon.id));
            },
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    super.key,
    required this.teamId,
    required this.pokemon,
    required this.initial,
    required this.edited,
    required this.options,
  });

  final int teamId;
  final PokemonSummary pokemon;
  final BattleSet initial;
  final bool edited;
  final SetOptions options;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late BattleSet _set = widget.initial;
  bool _saving = false;

  bool get _dirty => _set != widget.initial;

  void _update(BattleSet set) => setState(() => _set = set);

  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(battleSetsRepositoryProvider).save(widget.teamId, widget.pokemon.id, _set);
      ref.invalidate(memberSetProvider((widget.teamId, widget.pokemon.id)));
      messenger.showSnackBar(SnackBar(content: Text(l10n.setSaved)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    await ref.read(battleSetsRepositoryProvider).reset(widget.teamId, widget.pokemon.id);
    ref.invalidate(memberSetProvider((widget.teamId, widget.pokemon.id)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = Formatters.displayName(widget.pokemon.name);
    final options = widget.options;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              ScreenHeader(
                title: l10n.setEditorTitle(name),
                subtitle: widget.edited ? l10n.setEdited : l10n.setSuggested,
                trailing: PokemonAvatar(
                  id: widget.pokemon.id,
                  types: widget.pokemon.types,
                  size: 52,
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: l10n.setMoves,
                children: [
                  for (var i = 0; i < BattleSet.maxMoves; i++)
                    _MoveSlot(
                      move: i < _set.moves.length ? options.move(_set.moves[i]) : null,
                      onTap: () => _pickMove(i),
                      onRemove: i < _set.moves.length && _set.moves.length > 1
                          ? () => _update(_set.copyWith(moves: [..._set.moves]..removeAt(i)))
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: l10n.setAbility,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final ability in options.abilities)
                        _AbilityChip(
                          english: ability.name,
                          selected: ability.id == _set.ability,
                          onTap: () => _update(_set.copyWith(ability: ability.id)),
                        ),
                    ],
                  ),
                  if (options.abilities.where((a) => a.id == _set.ability).firstOrNull?.hidden ??
                      false)
                    Text(
                      l10n.setHidden,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    ),
                  if (options.megaFor(_set.item) case final mega?)
                    Row(
                      children: [
                        Text(l10n.setMegaAbility, style: _megaNoteStyle),
                        const SizedBox(width: 4),
                        Flexible(
                          child: AbilityName(
                            mega.ability,
                            style: _megaNoteStyle.copyWith(color: PopColors.ink),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: l10n.setItem,
                children: [
                  _PickerRow(
                    leading: ItemSprite(options.itemName(_set.item)),
                    label: options.itemName(_set.item) == null
                        ? Text(l10n.setNoItem, style: _rowStyle)
                        : ItemName(options.itemName(_set.item)!, style: _rowStyle),
                    onTap: _pickItem,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: l10n.setNature,
                children: [_PickerRow(label: _NatureLabel(_set.nature), onTap: _pickNature)],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: l10n.setEvs,
                subtitle: l10n.setEvsLeft(_set.evsLeft),
                children: [
                  for (final stat in BattleStat.values)
                    _EvRow(
                      label: l10n.battleStatName(stat.key),
                      value: _set.ev(stat),
                      max: (_set.ev(stat) + _set.evsLeft).clamp(0, BattleSet.maxEv),
                      nature: battleNatures[_set.nature],
                      stat: stat.key,
                      onChanged: (value) =>
                          _update(_set.copyWith(evs: {..._set.evs, stat.key: value})),
                    ),
                ],
              ),
              if (widget.edited) ...[
                const SizedBox(height: 14),
                Center(
                  child: TextButton(onPressed: _reset, child: Text(l10n.setReset)),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: PopButton(
            label: l10n.setSave,
            onPressed: _dirty && !_saving && _set.moves.isNotEmpty ? _save : null,
          ),
        ),
      ],
    );
  }

  static const _rowStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w800);
  static const _megaNoteStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: PopColors.subtle,
  );

  Future<void> _pickMove(int slot) async {
    final taken = {..._set.moves}
      ..removeWhere((id) => slot < _set.moves.length && id == _set.moves[slot]);
    final picked = await showModalBottomSheet<MoveChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _MovePicker(moves: widget.options.moves.where((m) => !taken.contains(m.id)).toList()),
    );
    if (picked == null) return;
    final moves = [..._set.moves];
    if (slot < moves.length) {
      moves[slot] = picked.id;
    } else {
      moves.add(picked.id);
    }
    _update(_set.copyWith(moves: moves));
  }

  Future<void> _pickItem() async {
    final options = widget.options;
    final items = [
      if (_set.item.isNotEmpty && !options.items.any((i) => i.id == _set.item))
        ItemChoice(id: _set.item, name: options.itemName(_set.item)!),
      ...options.items,
    ];
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => OptionSheet(
        title: context.l10n.setItem,
        children: [
          OptionTile(
            leading: const ItemSprite(null),
            label: Text(context.l10n.setNoItem, style: _rowStyle),
            selected: _set.item.isEmpty,
            onTap: () => Navigator.of(context).pop(''),
          ),
          for (final item in items)
            OptionTile(
              leading: ItemSprite(item.name),
              label: item.mega
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ItemName(item.name, style: _rowStyle),
                        Text(
                          context.l10n.setMegaStone,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: PopColors.muted,
                          ),
                        ),
                      ],
                    )
                  : ItemName(item.name, style: _rowStyle),
              selected: item.id == _set.item,
              onTap: () => Navigator.of(context).pop(item.id),
            ),
        ],
      ),
    );
    if (picked != null) _update(_set.copyWith(item: picked));
  }

  Future<void> _pickNature() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => OptionSheet(
        title: context.l10n.setNature,
        children: [
          for (final nature in battleNatures.keys)
            OptionTile(
              label: _NatureLabel(nature),
              selected: nature == _set.nature,
              onTap: () => Navigator.of(context).pop(nature),
            ),
        ],
      ),
    );
    if (picked != null) _update(_set.copyWith(nature: picked));
  }
}

class _MoveSlot extends StatelessWidget {
  const _MoveSlot({required this.move, required this.onTap, this.onRemove});

  final MoveChoice? move;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final move = this.move;
    final type = move == null ? null : BattleNames.type(move.type);
    return Material(
      color: type?.softColor ?? PopColors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                if (type != null)
                  TypeIcon(type: type, size: 28)
                else
                  const Icon(Icons.add_rounded, color: PopColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: move == null
                      ? Text(
                          l10n.setPickMove,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: PopColors.muted,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MoveName(
                              move.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              _moveFacts(l10n, move),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: PopColors.body,
                              ),
                            ),
                          ],
                        ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: l10n.setRemoveMove,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: onRemove,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _moveFacts(AppLocalizations l10n, MoveChoice move) {
  final category = switch (move.category) {
    'Physical' => l10n.damagePhysical,
    'Special' => l10n.damageSpecial,
    _ => l10n.damageStatus,
  };
  return [
    category,
    if (move.basePower > 0) '${l10n.movePower} ${move.basePower}',
    if (move.accuracy != null) '${l10n.moveAccuracy} ${move.accuracy}',
  ].join(' · ');
}

class _MovePicker extends ConsumerStatefulWidget {
  const _MovePicker({required this.moves});

  final List<MoveChoice> moves;

  @override
  ConsumerState<_MovePicker> createState() => _MovePickerState();
}

class _MovePickerState extends ConsumerState<_MovePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.trim().toLowerCase();
    final moves = query.isEmpty
        ? widget.moves
        : widget.moves
              .where(
                (m) =>
                    m.name.toLowerCase().contains(query) ||
                    MoveName.of(ref, context, m.name).toLowerCase().contains(query),
              )
              .toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.setSearchMoves,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                itemCount: moves.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final move = moves[index];
                  return _MoveSlot(move: move, onTap: () => Navigator.of(context).pop(move));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AbilityChip extends ConsumerWidget {
  const _AbilityChip({required this.english, required this.selected, required this.onTap});

  final String english;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name =
        ref
            .watch(abilityProvider((BattleNames.slug(english), context.languageCode)))
            .value
            ?.localizedName ??
        english;
    return PopChip(label: name, selected: selected, background: PopColors.white, onTap: onTap);
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.label, required this.onTap, this.leading});

  final Widget label;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PopColors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                Expanded(child: label),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NatureLabel extends StatelessWidget {
  const _NatureLabel(this.nature);

  final String nature;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final effect = battleNatures[nature];
    final raised = effect?.raised;
    final lowered = effect?.lowered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.battleNatureName(nature),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        Text(
          raised == null || lowered == null
              ? l10n.setNeutralNature
              : '${l10n.natureRaises(l10n.battleStatName(raised))} · '
                    '${l10n.natureLowers(l10n.battleStatName(lowered))}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: PopColors.body),
        ),
      ],
    );
  }
}

class _EvRow extends StatelessWidget {
  const _EvRow({
    required this.label,
    required this.value,
    required this.max,
    required this.stat,
    required this.nature,
    required this.onChanged,
  });

  final String label;
  final int value;

  /// Highest value allowed with the EVs still free.
  final int max;
  final String stat;
  final ({String? raised, String? lowered})? nature;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final marker = nature?.raised == stat
        ? '+'
        : nature?.lowered == stat
        ? '−'
        : '';
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            '$label$marker',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            max: BattleSet.maxEv.toDouble(),
            divisions: BattleSet.maxEv ~/ 4,
            label: '$value',
            semanticFormatterCallback: (v) => '$label ${v.round()}',
            onChanged: (v) => onChanged((v.round() ~/ 4 * 4).clamp(0, max)),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
