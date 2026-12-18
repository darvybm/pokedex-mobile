import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/presentation/battle_names.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_widgets.dart';
import 'package:pokedex/presentation/screens/battle/qr_exchange_screen.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_arena.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

const _panel = Color(0x14FFFFFF);
const _dim = Color(0xA6FFFFFF);

/// A team the user battled against: its card with the QR code, every set
/// it played with, and ways to keep it as a rival or send it on.
class RivalTeamScreen extends ConsumerStatefulWidget {
  const RivalTeamScreen({super.key, required this.team});

  final SharedTeam team;

  static Route<void> route(SharedTeam team) =>
      MaterialPageRoute<void>(builder: (_) => RivalTeamScreen(team: team));

  @override
  ConsumerState<RivalTeamScreen> createState() => _RivalTeamScreenState();
}

class _RivalTeamScreenState extends ConsumerState<RivalTeamScreen> {
  final _card = GlobalKey();
  var _sharing = false;

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final saved = context.l10n.battleRivalSaved;
    await ref.read(rivalsRepositoryProvider).save(widget.team);
    ref.invalidate(rivalsProvider);
    messenger.showSnackBar(SnackBar(content: Text(saved)));
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      await shareTeamCard(context, _card, widget.team);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = widget.team.encode();
    final saved = ref.watch(rivalsProvider).value?.any((r) => r.team.encode() == code) ?? false;
    final mine = ref.watch(ownTeamCodesProvider).value?.contains(code) ?? false;
    final (saveLabel, onSave) = mine
        ? (l10n.battleRivalIsYours, null)
        : saved
        ? (l10n.battleRivalSaved, null)
        : (l10n.battleSaveRival, _save);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ArenaColors.wallTop,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    const PopBackButton(dark: false),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.battleRivalTeam,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: PopColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CardEntrance(
                          child: RepaintBoundary(
                            key: _card,
                            child: TrainerCard(team: widget.team, label: l10n.battleRivalTeam),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final member in widget.team.members) ...[
                      _MemberRow(member: member),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: PopButton(
                        label: saveLabel,
                        icon: onSave == null ? Icons.check_rounded : Icons.bookmark_add_rounded,
                        light: true,
                        onPressed: onSave,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PopButton(
                        label: l10n.battleShareTeam,
                        icon: Icons.send_rounded,
                        light: true,
                        onPressed: _sharing ? null : _share,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One Pokémon of the rival team: item, ability and the four moves.
class _MemberRow extends ConsumerWidget {
  const _MemberRow({required this.member});

  final SharedMember member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final set = member.set;
    final options = ref.watch(setOptionsProvider(set.species)).value;
    final item = options?.itemName(set.item);
    final ability = options?.abilityName(set.ability) ?? set.ability;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 12, 12),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BattleSpriteIcon(pokemonId: member.pokemonId, size: 52),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  set.species,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PopColors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    ItemSprite(item, size: 20),
                    const SizedBox(width: 4),
                    Flexible(
                      child: item == null
                          ? Text(l10n.setNoItem, style: _detail)
                          : ItemName(item, style: _detail),
                    ),
                    const Text(' · ', style: _detail),
                    Flexible(child: AbilityName(ability, style: _detail)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final id in set.moves)
                      Container(
                        padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                        decoration: BoxDecoration(
                          color: PopColors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (options?.move(id) case final move?)
                              if (BattleNames.type(move.type) case final type?) ...[
                                TypeIcon(type: type, size: 20),
                                const SizedBox(width: 5),
                              ],
                            MoveName(
                              options?.move(id)?.name ?? id,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: PopColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _detail = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _dim);
}
