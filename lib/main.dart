import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/game_repository.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/shared_preferences_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SharedPreferencesStore.create();
  final repository = GameRepository(LocalStorageService(store));

  runApp(TetraApp(repository: repository));
}
