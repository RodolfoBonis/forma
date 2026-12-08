import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Auto-loaded before every test file in this package.
///
/// Ensures the test binding is initialised so font-loading tests can use
/// `FontLoader`. The Gestalar fonts are bundled with the package (no runtime
/// Google Fonts fetch), so there is nothing network-related to disable.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await testMain();
}
