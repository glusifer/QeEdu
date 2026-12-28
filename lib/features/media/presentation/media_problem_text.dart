import 'package:qe_edu/features/media/data/media_file_copy.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

/// Tells the learner why a picture or video can't be used.
String mediaProblemText(AppLocalizations l10n, MediaProblem problem) =>
    switch (problem) {
      MediaProblem.unsupported => l10n.mediaUnsupported,
      MediaProblem.tooLarge => l10n.mediaTooLarge,
      MediaProblem.damaged => l10n.mediaDamaged,
    };
