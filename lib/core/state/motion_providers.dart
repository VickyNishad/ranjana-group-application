import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether continuous, decorative motion runs (client marquee, hero image
/// zoom). Always off when the user prefers reduced motion (each widget
/// checks that too). The test harness overrides this to `false` so
/// `pumpAndSettle` can settle; motion tests turn it back on.
final ambientMotionProvider = Provider<bool>((ref) => true);
