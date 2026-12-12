import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Auto-loaded before every test file in this package.
///
/// Disables Google Fonts runtime fetching so the wrap/theme helpers (which call
/// `FormaTypographyExtension.fromFont`) never make a network call and instead
/// take the deterministic plain-`TextStyle` fallback path.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await testMain();
}
