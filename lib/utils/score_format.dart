/// Scores inside AnymeX are normalized to a single 0-100 scale (the same
/// scale used by list entry updates). These helpers convert that
/// canonical value to and from the display format of an AniList account.
///
/// Keeping the canonical scale explicit avoids guessing whether a value such
/// as `1` means `1/100` or `1/10` - the guess used to turn a `1/100` score
/// into `10.0`.
library;

const String defaultScoreFormat = 'POINT_10_DECIMAL';

/// Formats a normalized (0-100) score for display in [scoreFormat].
String formatNormalizedScore(double? normalizedScore, String scoreFormat) {
  if (normalizedScore == null || normalizedScore <= 0) return '0.0';
  final normalized = normalizedScore.clamp(0.0, 100.0);

  switch (scoreFormat) {
    case 'POINT_100':
      return normalized.round().toString();
    case 'POINT_10':
      return (normalized / 10.0).round().toString();
    case 'POINT_5':
      return (normalized / 20.0).round().toString();
    case 'POINT_3':
      if (normalized >= 75.0) return ':)';
      if (normalized >= 35.0) return ':|';
      return ':(';
    case 'POINT_10_DECIMAL':
    default:
      return (normalized / 10.0).toStringAsFixed(1);
  }
}

/// Converts a normalized (0-100) score to the numeric value of
/// [scoreFormat], as expected by AniList's API.
double convertNormalizedScoreToFormat(
    double normalizedScore, String scoreFormat) {
  final normalized = normalizedScore.clamp(0.0, 100.0);
  switch (scoreFormat) {
    case 'POINT_100':
      return normalized;
    case 'POINT_10':
    case 'POINT_10_DECIMAL':
      return normalized / 10.0;
    case 'POINT_5':
      return normalized / 20.0;
    case 'POINT_3':
      if (normalized >= 75.0) return 3.0;
      if (normalized >= 35.0) return 2.0;
      return 1.0;
    default:
      return normalized / 10.0;
  }
}
