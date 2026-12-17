import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_js/flutter_js.dart';

import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/team_transfer.dart';

/// [BattleEngine] backed by Pokémon Showdown's simulator (MIT license),
/// bundled as `assets/battle/showdown.js` (built from `tool/showdown`).
///
/// The JavaScript runs in a background isolate with its own QuickJS runtime,
/// so loading the engine and simulating never block the UI. Whole battles are
/// played inside that isolate, AI included, to avoid a round trip per turn.
class ShowdownEngine implements BattleEngine {
  ShowdownEngine({AssetBundle? assets}) : _assets = assets ?? rootBundle;

  static const assetPath = 'assets/battle/showdown.js';

  final AssetBundle _assets;
  Future<_Worker>? _worker;

  Future<_Worker> get _ready =>
      _worker ??= _assets.loadString(assetPath, cache: false).then(_Worker.spawn);

  Future<Object?> _call(String method, [Object? args]) async =>
      (await _ready).request('call', [method, args == null ? '' : jsonEncode(args)]);

  @override
  Future<void> warmUp() => _ready;

  @override
  Future<List<String?>> resolveSpecies(List<String> pokeApiNames) async {
    final ids = await _call('resolve', pokeApiNames) as List<dynamic>;
    return [for (final id in ids) id as String?];
  }

  @override
  Future<BattleSet> suggestSet(String speciesId) async =>
      BattleSet.fromJson(await _call('suggest', speciesId) as Map<String, dynamic>);

  @override
  Future<SetOptions> setOptions(String speciesId) async =>
      SetOptions.fromJson(await _call('options', speciesId) as Map<String, dynamic>);

  @override
  Future<BattleRecord> simulate({
    required BattleTeam p1,
    required BattleTeam p2,
    required String seed,
  }) async {
    final result =
        await (await _ready).request('simulate', [
              jsonEncode({'seed': seed, 'p1': p1.toJson(), 'p2': p2.toJson()}),
            ])
            as Map<String, dynamic>;
    return BattleRecord(
      log: result['log'] as String,
      winner: result['winner'] as String?,
      turns: result['turns'] as int,
      seed: seed,
      moves: {
        for (final MapEntry(:key, :value) in (result['moves'] as Map<String, dynamic>).entries)
          key: MoveStyle.fromJson(value as Map<String, dynamic>),
      },
    );
  }

  @override
  Future<String> exportTeams(List<BattleTeam> teams, {required bool headers}) async =>
      await _call('exportteams', {
            'teams': [for (final team in teams) team.toJson()],
            'headers': headers,
          })
          as String;

  @override
  Future<List<ImportedTeam>> importTeams(String text) async => [
    for (final team in await _call('importteams', text) as List<dynamic>)
      ImportedTeam.fromJson(team as Map<String, dynamic>),
  ];

  @override
  Future<void> dispose() async {
    final worker = _worker;
    _worker = null;
    if (worker != null) (await worker).kill();
  }
}

/// Main-isolate handle on the background isolate.
class _Worker {
  _Worker._(this._isolate, this._commands, this._responses) {
    _responses.listen((message) {
      final (id, ok, value) = message as (int, bool, Object?);
      final completer = _pending.remove(id);
      if (completer == null) return;
      if (ok) {
        completer.complete(value);
      } else {
        completer.completeError(BattleEngineException(value! as String));
      }
    });
  }

  static Future<_Worker> spawn(String bundle) async {
    final responses = ReceivePort();
    final isolate = await Isolate.spawn(_workerMain, (responses.sendPort, bundle));
    final events = responses.asBroadcastStream();
    final first = await events.first;
    if (first is String) {
      responses.close();
      isolate.kill();
      throw BattleEngineException(first);
    }
    return _Worker._(isolate, first as SendPort, events);
  }

  final Isolate _isolate;
  final SendPort _commands;
  final Stream<dynamic> _responses;
  final _pending = <int, Completer<Object?>>{};
  var _nextId = 0;

  Future<Object?> request(String op, List<String> args) {
    final id = _nextId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    _commands.send((id, op, args));
    return completer.future;
  }

  void kill() {
    _isolate.kill();
    for (final completer in _pending.values) {
      completer.completeError(const BattleEngineException('Engine stopped'));
    }
    _pending.clear();
  }
}

// ------------------------------------------------------------ worker side

void _workerMain((SendPort, String) setup) {
  final (replies, bundle) = setup;
  final JavascriptRuntime js;
  try {
    js = getJavascriptRuntime(xhr: false);
    final loaded = js.evaluate(bundle);
    if (loaded.isError) throw BattleEngineException(loaded.stringResult);
  } on Object catch (error) {
    replies.send('Could not load the battle engine: $error');
    return;
  }

  final commands = ReceivePort();
  replies.send(commands.sendPort);
  commands.listen((message) async {
    final (id, op, args) = message as (int, String, List<String>);
    try {
      final value = switch (op) {
        'call' => _jsCall(js, args[0], args[1]),
        'simulate' => await _simulate(js, args[0]),
        _ => throw BattleEngineException('Unknown operation $op'),
      };
      replies.send((id, true, value));
    } on Object catch (error) {
      replies.send((id, false, '$error'));
    }
  });
}

/// Calls `PokedexBattle.call(method, argsJson)` and unwraps `{ok, value}`.
Object? _jsCall(JavascriptRuntime js, String method, String argsJson) {
  final result = js.evaluate('PokedexBattle.call(${jsonEncode(method)}, ${jsonEncode(argsJson)})');
  if (result.isError) throw BattleEngineException(result.stringResult);
  final reply = jsonDecode(result.stringResult) as Map<String, dynamic>;
  if (reply['ok'] != true) throw BattleEngineException(reply['error'] as String);
  return reply['value'];
}

/// Plays a whole battle with the app's AI on both sides.
Future<Map<String, Object?>> _simulate(JavascriptRuntime js, String setupJson) async {
  final outcome = await playBattle(
    (method, argsJson) async => _jsCall(js, method, argsJson),
    setupJson: setupJson,
    p1: BattleAi(),
    p2: BattleAi(),
  );
  final used = {
    for (final match in RegExp(
      r'^\|move\|[^|]*\|([^|\n]+)',
      multiLine: true,
    ).allMatches(outcome.log))
      match.group(1)!,
  };
  return {
    'log': outcome.log,
    'winner': outcome.winner,
    'turns': outcome.turns,
    'moves': _jsCall(js, 'moveinfo', jsonEncode(used.toList())),
  };
}
