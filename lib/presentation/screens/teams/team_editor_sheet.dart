import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Bottom sheet to create a team, or to rename, recolor, duplicate or
/// delete an existing one.
class TeamEditorSheet extends ConsumerStatefulWidget {
  const TeamEditorSheet._({this.team});

  /// `null` when creating.
  final Team? team;

  static Future<void> create(BuildContext context) => _show(context, null);

  static Future<void> edit(BuildContext context, Team team) => _show(context, team);

  static Future<void> _show(BuildContext context, Team? team) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TeamEditorSheet._(team: team),
  );

  @override
  ConsumerState<TeamEditorSheet> createState() => _TeamEditorSheetState();
}

class _TeamEditorSheetState extends ConsumerState<TeamEditorSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.team?.name);
  late TeamColor _color = widget.team?.color ?? TeamColor.green;
  bool _copyActive = false;
  bool _busy = false;

  bool get _isNew => widget.team == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(TeamsState state) => _run(() async {
    final notifier = ref.read(teamsProvider.notifier);
    final typed = _name.text.trim();
    if (widget.team case final team?) {
      await notifier.edit(team.id, name: typed.isEmpty ? team.name : typed, color: _color);
    } else {
      final name = typed.isEmpty ? context.l10n.teamDefaultName(state.teams.length + 1) : typed;
      await notifier.create(
        name: name,
        color: _color,
        memberIds: _copyActive ? state.active?.memberIds ?? const [] : const [],
      );
    }
  });

  Future<void> _duplicate(Team team) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = l10n.teamCopyName(team.name);
    return _run(() async {
      await ref.read(teamsProvider.notifier).duplicate(team, name: name);
      messenger.showSnackBar(SnackBar(content: Text(l10n.teamDuplicated(name))));
    });
  }

  Future<void> _delete(Team team) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamDeleteConfirmTitle(team.name)),
        content: Text(l10n.teamDeleteConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: PopColors.coralDark),
            child: Text(l10n.teamDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _run(() => ref.read(teamsProvider.notifier).delete(team.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(teamsProvider).value;
    final active = state?.active;
    final canCopy = _isNew && active != null && active.memberIds.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _isNew ? l10n.teamNew : l10n.teamEdit,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                RoundButton(
                  icon: Icons.close_rounded,
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _Label(l10n.teamNameLabel),
            TextField(
              controller: _name,
              maxLength: 30,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: l10n.teamNameHint,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                enabledBorder: _border(PopColors.lineStrong),
                focusedBorder: _border(PopColors.ink),
              ),
            ),
            const SizedBox(height: 18),
            _Label(l10n.teamColorLabel),
            ColorSwatchPicker<TeamColor>(
              values: TeamColor.values,
              selected: _color,
              colorOf: (c) => c.color,
              labelOf: (c) => c.label(l10n),
              groupLabel: l10n.teamColorLabel,
              onChanged: (c) => setState(() => _color = c),
            ),
            if (canCopy) ...[
              const SizedBox(height: 18),
              _Label(l10n.teamStartWith),
              Row(
                children: [
                  Expanded(
                    child: _ChoiceCard(
                      title: l10n.teamStartEmpty,
                      subtitle: l10n.teamStartEmptyHint,
                      selected: !_copyActive,
                      onTap: () => setState(() => _copyActive = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ChoiceCard(
                      title: l10n.teamStartCopy,
                      subtitle: l10n.teamStartCopyHint(active.name),
                      selected: _copyActive,
                      onTap: () => setState(() => _copyActive = true),
                    ),
                  ),
                ],
              ),
            ],
            if (widget.team case final team?) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SoftButton(
                      label: l10n.teamDuplicate,
                      onPressed: _busy ? null : () => _duplicate(team),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SoftButton(
                      label: l10n.teamDelete,
                      background: const Color(0xFFFFE1D8),
                      foreground: const Color(0xFFA32A0B),
                      onPressed: _busy ? null : () => _delete(team),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            PopButton(
              label: _isNew ? l10n.teamCreate : l10n.teamSave,
              onPressed: _busy || state == null ? null : () => _save(state),
            ),
          ],
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: color, width: 2),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
  );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PopColors.white : PopColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: selected ? PopColors.ink : PopColors.surface, width: 3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: PopColors.subtle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftButton extends StatelessWidget {
  const _SoftButton({
    required this.label,
    required this.onPressed,
    this.background = PopColors.surface,
    this.foreground = PopColors.ink,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
