import 'package:anymex/utils/score_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatNormalizedScore', () {
    test('treats the input as normalized 0-100', () {
      expect(formatNormalizedScore(10, 'POINT_10_DECIMAL'), '1.0');
      expect(formatNormalizedScore(1, 'POINT_10_DECIMAL'), '0.1');
      expect(formatNormalizedScore(85, 'POINT_10_DECIMAL'), '8.5');
    });

    test('does not multiply small POINT_100 scores by ten', () {
      expect(formatNormalizedScore(1, 'POINT_100'), '1');
      expect(formatNormalizedScore(10, 'POINT_100'), '10');
      expect(formatNormalizedScore(85, 'POINT_100'), '85');
      expect(formatNormalizedScore(100, 'POINT_100'), '100');
    });

    test('converts to integer AniList formats', () {
      expect(formatNormalizedScore(10, 'POINT_10'), '1');
      expect(formatNormalizedScore(100, 'POINT_10'), '10');
      expect(formatNormalizedScore(10, 'POINT_5'), '1');
      expect(formatNormalizedScore(100, 'POINT_5'), '5');
    });

    test('maps POINT_3 to smileys', () {
      expect(formatNormalizedScore(100, 'POINT_3'), ':)');
      expect(formatNormalizedScore(50, 'POINT_3'), ':|');
      expect(formatNormalizedScore(10, 'POINT_3'), ':(');
    });

    test('zero and null are unrated', () {
      expect(formatNormalizedScore(0, 'POINT_100'), '0.0');
      expect(formatNormalizedScore(null, 'POINT_10_DECIMAL'), '0.0');
    });
  });

  group('convertNormalizedScoreToFormat', () {
    test('converts a normalized score to each AniList format', () {
      expect(convertNormalizedScoreToFormat(85, 'POINT_100'), 85);
      expect(convertNormalizedScoreToFormat(85, 'POINT_10_DECIMAL'), 8.5);
      expect(convertNormalizedScoreToFormat(85, 'POINT_10'), 8.5);
      expect(convertNormalizedScoreToFormat(85, 'POINT_5'), 4.25);
      expect(convertNormalizedScoreToFormat(85, 'POINT_3'), 3);
    });
  });
}
