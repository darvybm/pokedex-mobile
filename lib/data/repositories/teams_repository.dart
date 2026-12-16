import 'package:pokedex/data/local/teams_dao.dart';
import 'package:pokedex/domain/team.dart';

/// The user's teams and which one is in use, saved on the device.
class TeamsRepository {
  TeamsRepository(this._dao, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final TeamsDao _dao;
  final DateTime Function() _now;

  Future<List<Team>> teams() => _dao.all();

  Future<int?> activeTeamId() => _dao.activeTeamId();

  Future<void> setActive(int teamId) => _dao.setActiveTeamId(teamId);

  /// Creates a team and returns its id. With [activate] it becomes the
  /// team in use.
  Future<int> create({
    required String name,
    required TeamColor color,
    List<int> memberIds = const [],
    bool activate = true,
  }) async {
    final id = await _dao.insert(
      name: name,
      color: color,
      createdAt: _now(),
      memberIds: _clean(memberIds),
    );
    if (activate) await _dao.setActiveTeamId(id);
    return id;
  }

  Future<void> update(int teamId, {required String name, required TeamColor color}) =>
      _dao.update(teamId, name: name, color: color);

  Future<void> setMembers(int teamId, List<int> memberIds) =>
      _dao.setMembers(teamId, _clean(memberIds));

  Future<void> delete(int teamId) => _dao.delete(teamId);

  /// Drops duplicates and anything past [Team.maxSize], keeping the order.
  static List<int> _clean(List<int> ids) => ids.toSet().take(Team.maxSize).toList();
}
