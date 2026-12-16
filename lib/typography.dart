import 'package:flutter/widgets.dart';

import 'cavern.dart';

/// Live type roles. The launch wordmark is separate, pre-rendered artwork.
/// Only headings override the platform's sans-serif family.
abstract final class GameText {
  static const title = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: ['serif'],
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.2,
    color: basalt,
  );
  static final pageTitle = title.copyWith(color: paper);
  static final roomName = pageTitle.copyWith(fontSize: 22, height: 1.15);
  static final section = title.copyWith(fontSize: 20);

  static const body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0,
    height: 1.3,
  );
  static final label = body.copyWith(fontWeight: FontWeight.w600);
  static final action = body.copyWith(fontWeight: FontWeight.bold);
  static final detail = body.copyWith(fontSize: 14);
  static final caption = label.copyWith(fontSize: 14);
  static final compact = caption.copyWith(fontSize: 13);
  static final smallDetail = detail.copyWith(fontSize: 12);

  // Keep neighbouring controls still when a reading changes.
  static final reading = label.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  static final number = reading.copyWith(fontWeight: FontWeight.bold);
  static final smallReading = reading.copyWith(fontSize: 13);
  static final smallNumber = number.copyWith(fontSize: 14);
  static final levelNumber = number.copyWith(color: amber);
  static final metric = number.copyWith(fontSize: 20);
  static final record = number.copyWith(
    fontSize: 28,
    height: 1.15,
    color: teal,
  );
}
