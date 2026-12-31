import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_database_service.dart';

/// Controls and persists the active [ThemeMode] across GroomGo restarts.
class ThemeModeController extends Notifier<ThemeMode> {
  final _db = LocalDatabaseService();

  @override
  ThemeMode build() => ThemeMode.light;

  Future<void> hydrate() async {
    final saved = await _db.readString(LocalDatabaseService.themeModeKey);
    if (saved == null) return;
    state = switch (saved) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  void setMode(ThemeMode mode) {
    state = mode;
    _db.writeString(LocalDatabaseService.themeModeKey, mode.name);
  }

  void toggle() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
