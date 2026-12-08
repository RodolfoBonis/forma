import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Auto-loaded before every test file in this package.
///
/// Ensures the test binding is initialised so font-loading tests can use
/// `FontLoader`.
///
/// It deliberately does **not** touch `GoogleFonts.config.allowRuntimeFetching`
/// (and the package no longer depends on `google_fonts`): the Gestalar fonts
/// are bundled with the package, so building the theme must make no
/// google_fonts call at all. Leaving runtime fetching at its production default
/// means that if any typography slot ever resolved a family through
/// google_fonts, the theme build would attempt a network fetch and fail the
/// suite — see the "No runtime font fetch" group, which guards exactly that.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await testMain();
}
