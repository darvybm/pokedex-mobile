import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/presentation/app.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The battle engine ships as a JavaScript bundle, so its license isn't
  // collected from pub packages automatically.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/battle/LICENSE-pokemon-showdown.txt');
    yield LicenseEntryWithLineBreaks(['Pokémon Showdown'], text);
  });
  final database = await AppDatabase.open();

  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: const PokedexApp(),
    ),
  );
}
