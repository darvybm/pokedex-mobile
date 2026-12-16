import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_analysis.dart';
import 'package:pokedex/domain/type_chart.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Pick Pokémon for the free slots of a team, with recommendations that
/// cover its weak spots.
class AddToTeamScreen extends ConsumerStatefulWidget {
  const AddToTeamScreen({super.key, required this.teamId});

  final int teamId;

  static Future<void> open(BuildContext context, {required Team team}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => AddToTeamScreen(teamId: team.id)));

  @override
  ConsumerState<AddToTeamScreen> createState() => _AddToTeamScreenState();
}

/// Whether a Pokémon can be picked right now.
enum _PickState { inTeam, picked, free, blocked }

class _AddToTeamScreenState extends ConsumerState<AddToTeamScreen> {
  static const _loadMoreThreshold = 600.0;

  final _search = TextEditingController();
  PokemonType? _type;
  List<PokemonSummary> _picks = const [];
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  PokemonQuery get _query => PokemonQuery(search: _search.text, type: _type);

  bool get _filtering => _search.text.trim().isNotEmpty || _type != null;

  _PickState _stateOf(Team team, PokemonSummary pokemon) {
    if (team.contains(pokemon.id)) return _PickState.inTeam;
    if (_picks.any((p) => p.id == pokemon.id)) return _PickState.picked;
    return _picks.length < team.freeSlots ? _PickState.free : _PickState.blocked;
  }

  void _toggle(PokemonSummary pokemon) => setState(() {
    _picks = _picks.any((p) => p.id == pokemon.id)
        ? _picks.where((p) => p.id != pokemon.id).toList()
        : [..._picks, pokemon];
  });

  void _clearFilters() => setState(() {
    _search.clear();
    _type = null;
  });

  Future<void> _confirm(Team team, List<PokemonType> threats) async {
    if (_picks.isEmpty || _saving) return;
    setState(() => _saving = true);
    final notifier = ref.read(teamsProvider.notifier);
    final previous = team.memberIds;
    final added = _picks;
    try {
      await notifier.setMembers(team.id, [...previous, for (final p in added) p.id]);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;

    final backToTeam = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      // Up to six avatars plus long names: let the sheet grow and scroll.
      isScrollControlled: true,
      builder: (_) =>
          _AddedSheet(added: added, size: previous.length + added.length, threats: threats),
    );
    if (!mounted) return;
    if (backToTeam ?? true) {
      Navigator.of(context).pop();
    } else {
      // "Change selection": undo the save and keep the picks to edit them.
      await notifier.setMembers(team.id, previous);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = ref.watch(teamsProvider).value?.byId(widget.teamId);
    if (team == null) {
      return const Scaffold(body: LoadingView());
    }

    final members = PokemonIds(team.memberIds);
    final summaries = ref.watch(pokemonSummariesProvider(members)).value ?? const [];
    final analysis = team.memberIds.isEmpty ? null : ref.watch(teamAnalysisProvider(members)).value;
    final threats = analysis?.threats ?? const <PokemonType>[];
    // Right after saving, the picks are already members: count them once.
    final pending = [
      for (final p in _picks)
        if (!team.contains(p.id)) p,
    ];
    final left = (team.freeSlots - pending.length).clamp(0, Team.maxSize);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenHeader(
                    title: l10n.teamAddTitle,
                    subtitle: '${team.name} · ${l10n.teamSlotsLeft(left)}',
                  ),
                  const SizedBox(height: 14),
                  _TeamRow(members: summaries, picks: pending, holes: left),
                  const SizedBox(height: 14),
                  SearchField(controller: _search, onChanged: (_) => setState(() {})),
                ],
              ),
            ),
            TypeFilterBar(selected: _type, onChanged: (type) => setState(() => _type = type)),
            const SizedBox(height: 14),
            Expanded(
              child: _PokemonList(
                query: _query,
                header: [
                  if (!_filtering && threats.isNotEmpty && !team.isFull && analysis != null)
                    _Recommendations(
                      members: members,
                      analysis: analysis,
                      stateOf: (p) => _stateOf(team, p),
                      onToggle: _toggle,
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: SectionTitle(
                      title: _filtering ? l10n.teamResults : l10n.teamAllPokemon,
                      fontSize: 17,
                    ),
                  ),
                ],
                stateOf: (p) => _stateOf(team, p),
                onToggle: _toggle,
                onClearFilters: _clearFilters,
                loadMoreThreshold: _loadMoreThreshold,
              ),
            ),
            _BottomPanel(
              picks: pending,
              threats: threats,
              slotsLeft: left,
              busy: _saving,
              onConfirm: () => _confirm(team, threats),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.members, required this.picks, required this.holes});

  final List<PokemonSummary> members;
  final List<PokemonSummary> picks;
  final int holes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: l10n.homeTeamTitle,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final m in members)
            PokemonAvatar(
              id: m.id,
              types: m.types,
              size: 50,
              label: Formatters.displayName(m.name),
            ),
          for (final p in picks)
            PokemonAvatar(
              id: p.id,
              types: p.types,
              size: 50,
              border: PopColors.ink,
              label: Formatters.displayName(p.name),
            ),
          for (var i = 0; i < holes; i++)
            DashedSlot.circle(size: 50, semanticLabel: l10n.teamFreeSlot),
        ],
      ),
    );
  }
}

class _PokemonList extends ConsumerWidget {
  const _PokemonList({
    required this.query,
    required this.header,
    required this.stateOf,
    required this.onToggle,
    required this.onClearFilters,
    required this.loadMoreThreshold,
  });

  final PokemonQuery query;
  final List<Widget> header;
  final _PickState Function(PokemonSummary) stateOf;
  final ValueChanged<PokemonSummary> onToggle;
  final VoidCallback onClearFilters;
  final double loadMoreThreshold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = pokemonListProvider(query);
    final list = ref.watch(provider);

    final body = list.when(
      skipLoadingOnReload: true,
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: PokeballLoader()),
        ),
      ),
      error: (error, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: NoticeCard(
            message: l10n.failureMessage(error),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(provider),
          ),
        ),
      ),
      data: (state) => state.items.isEmpty
          ? SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: NoticeCard(
                  message: l10n.emptySearch,
                  actionLabel: l10n.showAll,
                  onAction: onClearFilters,
                ),
              ),
            )
          : SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (index >= state.items.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: PokeballLoader()),
                    );
                  }
                  final pokemon = state.items[index];
                  return _PickRow(
                    pokemon: pokemon,
                    state: stateOf(pokemon),
                    onToggle: () => onToggle(pokemon),
                  );
                },
              ),
            ),
    );

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < loadMoreThreshold) {
          ref.read(provider.notifier).loadMore();
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverList.list(children: header),
          body,
        ],
      ),
    );
  }
}

class _PickButton extends StatelessWidget {
  const _PickButton({required this.state, required this.name, required this.onToggle});

  final _PickState state;
  final String name;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, background, foreground, tooltip) = switch (state) {
      _PickState.picked => (
        Icons.check_rounded,
        PopColors.ink,
        PopColors.white,
        l10n.teamUnpick(name),
      ),
      _PickState.free => (Icons.add_rounded, PopColors.white, PopColors.ink, l10n.teamPick(name)),
      _ => (Icons.add_rounded, Colors.transparent, const Color(0xFFA7A4B3), l10n.teamNoRoom(name)),
    };
    return RoundButton(
      icon: icon,
      tooltip: tooltip,
      background: background,
      foreground: foreground,
      onPressed: state == _PickState.blocked ? null : onToggle,
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.pokemon, required this.state, required this.onToggle});

  final PokemonSummary pokemon;
  final _PickState state;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = Formatters.displayName(pokemon.name);
    final picked = state == _PickState.picked;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 72,
      padding: const EdgeInsets.fromLTRB(9, 0, 11, 0),
      decoration: BoxDecoration(
        color: picked ? PopColors.white : PopColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: picked ? PopColors.ink : PopColors.surface, width: 3),
      ),
      child: Row(
        children: [
          PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      Formatters.pokedexNumber(pokemon.id),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.muted,
                      ),
                    ),
                    for (final t in pokemon.types) ...[
                      const SizedBox(width: 5),
                      TypeIcon(type: t, size: 20, label: l10n.typeName(t)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (state == _PickState.inTeam)
            Padding(
              padding: const EdgeInsets.only(right: 5),
              child: Text(
                l10n.teamInTeam,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: PopColors.muted,
                ),
              ),
            )
          else
            _PickButton(state: state, name: name, onToggle: onToggle),
        ],
      ),
    );
  }
}

class _Recommendations extends ConsumerWidget {
  const _Recommendations({
    required this.members,
    required this.analysis,
    required this.stateOf,
    required this.onToggle,
  });

  final PokemonIds members;
  final TeamAnalysis analysis;
  final _PickState Function(PokemonSummary) stateOf;
  final ValueChanged<PokemonSummary> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recs = ref.watch(teamRecommendationsProvider(members));
    final types = l10n.joinList([for (final s in analysis.suggestions) l10n.typeName(s.type)]);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionTitle(
              title: l10n.teamRecsTitle,
              subtitle: types.isEmpty ? null : l10n.teamRecsSubtitle(types),
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 178,
            child: switch (recs) {
              AsyncData(:final value) when value.isNotEmpty => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: value.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final rec = value[index];
                  return _RecommendationCard(
                    rec: rec,
                    state: stateOf(rec.pokemon),
                    onToggle: () => onToggle(rec.pokemon),
                  );
                },
              ),
              AsyncData() || AsyncError() => const SizedBox.shrink(),
              _ => const Center(child: PokeballLoader()),
            },
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.rec, required this.state, required this.onToggle});

  final Recommendation rec;
  final _PickState state;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pokemon = rec.pokemon;
    final name = Formatters.displayName(pokemon.name);
    final type = pokemon.types.firstOrNull;
    final background = type?.softColor ?? NeutralTones.soft;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 156,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: state == _PickState.picked ? PopColors.ink : background,
          width: 3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: Color(0xB3FFFFFF), shape: BoxShape.circle),
                child: PokemonArtwork(url: pokemon.artworkUrl, size: 66, fallbackType: type),
              ),
              const Spacer(),
              if (state == _PickState.inTeam)
                const SizedBox.shrink()
              else
                _PickButton(state: state, name: name, onToggle: onToggle),
            ],
          ),
          const Spacer(),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final t in pokemon.types) ...[
                TypeIcon(type: t, size: 20, label: l10n.typeName(t)),
                const SizedBox(width: 4),
              ],
              if (rec.total case final total?)
                Flexible(
                  child: Text(
                    l10n.teamMemberPoints(total),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PopColors.subtle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                l10n.teamResists,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: PopColors.subtle,
                ),
              ),
              for (final t in rec.resists.take(4)) ...[
                const SizedBox(width: 3),
                TypeIcon(type: t, size: 18, label: l10n.typeName(t)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.picks,
    required this.threats,
    required this.slotsLeft,
    required this.busy,
    required this.onConfirm,
  });

  final List<PokemonSummary> picks;
  final List<PokemonType> threats;
  final int slotsLeft;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final covered = coveredThreats(picks, threats);
    final names = l10n.joinList([for (final p in picks) Formatters.displayName(p.name)]);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PopColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Color(0x1A1C1B22), blurRadius: 24, offset: Offset(0, -8))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: threats.isEmpty
                    ? Text(
                        l10n.teamSlotsLeft(slotsLeft),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.teamCovers(covered.length, threats.length),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                          for (final t in threats.take(6)) ...[
                            const SizedBox(width: 5),
                            _ThreatDot(type: t, covered: covered.contains(t)),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              PopButton(
                label: picks.isEmpty ? l10n.teamPickPrompt : l10n.teamAddNames(names),
                onPressed: picks.isEmpty || busy ? null : onConfirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Threats that at least one of [picks] resists.
Set<PokemonType> coveredThreats(List<PokemonSummary> picks, List<PokemonType> threats) => {
  for (final t in threats)
    if (picks.any((p) => TypeChart.against(t, p.types) < 1)) t,
};

class _ThreatDot extends StatelessWidget {
  const _ThreatDot({required this.type, required this.covered});

  final PokemonType type;
  final bool covered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = l10n.typeName(type);
    return Semantics(
      label: covered ? l10n.teamCovered(name) : l10n.teamNotCovered(name),
      excludeSemantics: true,
      child: TypeIcon(type: type, size: 26, color: covered ? null : kSlotGrey),
    );
  }
}

class _AddedSheet extends StatelessWidget {
  const _AddedSheet({required this.added, required this.size, required this.threats});

  final List<PokemonSummary> added;
  final int size;
  final List<PokemonType> threats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = l10n.joinList([for (final p in added) Formatters.displayName(p.name)]);
    final covered = coveredThreats(added, threats);
    final text = [
      l10n.teamAddedSize(size),
      if (threats.isNotEmpty) '${l10n.teamCovers(covered.length, threats.length)}.',
    ].join(' ');

    // One row of avatars, however many were added.
    final avatarSize = switch (added.length) {
      <= 2 => 96.0,
      <= 4 => 64.0,
      _ => 48.0,
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in added)
                  PokemonAvatar(
                    id: p.id,
                    types: p.types,
                    size: avatarSize,
                    background: p.types.firstOrNull?.softColor,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.teamAddedTitle(added.length, names),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: PopColors.subtle,
              ),
            ),
            const SizedBox(height: 16),
            PopButton(label: l10n.teamBackToTeam, onPressed: () => Navigator.of(context).pop(true)),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: PopColors.ink,
                minimumSize: const Size.fromHeight(44),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              child: Text(l10n.teamChangePick),
            ),
          ],
        ),
      ),
    );
  }
}
