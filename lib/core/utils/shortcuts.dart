import 'package:flutter/widgets.dart';

/// Intent to switch between main tabs (Home, Library, Stats, Profile).
class TabIntent extends Intent {
  final int tabIndex;
  const TabIntent(this.tabIndex);
}

/// Intent to open the Import Wizard screen (Ctrl+I).
class ImportIntent extends Intent {
  const ImportIntent();
}

/// Intent to open the Search screen (Ctrl+F).
class SearchIntent extends Intent {
  const SearchIntent();
}

/// Intent to open the Settings screen (Ctrl+,).
class SettingsIntent extends Intent {
  const SettingsIntent();
}

/// Session-specific intent to select an option (1-6, A-F).
class SelectOptionIntent extends Intent {
  final int optionIndex;
  const SelectOptionIntent(this.optionIndex);
}

/// Session-specific intent to commit the answer or move to the next question.
class CommitAnswerIntent extends Intent {
  const CommitAnswerIntent();
}

/// Session-specific intent to toggle the weak flag (F).
class ToggleWeakIntent extends Intent {
  const ToggleWeakIntent();
}

/// Intent to close the current session (Esc).
class CloseSessionIntent extends Intent {
  const CloseSessionIntent();
}
