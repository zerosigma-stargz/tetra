import 'package:flutter/foundation.dart';

import '../../../../data/repositories/game_repository.dart';
import '../../../../domain/models/player_stats.dart';

/// ViewModel for [TitleScreen], managing persisted username & personal bests.
class TitleViewModel extends ChangeNotifier {
  TitleViewModel({required GameRepository repository})
      : _repository = repository,
        _stats = repository.loadPlayerStats();

  final GameRepository _repository;
  PlayerStats _stats;

  PlayerStats get stats => _stats;
  String get username => _stats.username;
  int get highScore => _stats.highScore;
  int get bestLevel => _stats.bestLevel;

  void refreshStats() {
    _stats = _repository.loadPlayerStats();
    notifyListeners();
  }

  /// Updates and persists username as the player types.
  Future<void> onUsernameChanged(String raw) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      await _repository.saveUsername(GameRepository.defaultUsername);
      _stats = _stats.copyWith(username: GameRepository.defaultUsername);
    } else {
      final saved = await _repository.saveUsername(trimmed);
      _stats = _stats.copyWith(username: saved);
    }
    notifyListeners();
  }

  /// Finalizes and returns the active sanitized username before starting gameplay.
  Future<String> commitUsername(String currentInput) async {
    final saved = await _repository.saveUsername(currentInput);
    _stats = _stats.copyWith(username: saved);
    notifyListeners();
    return saved;
  }
}
