import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Auto-loaded before every test file in this package.
///
/// Ensures the test binding is initialised so font-loading tests can use
/// `FontLoader`. The Gestalar fonts are bundled with the package, so building
/// the theme makes no runtime font fetch of any kind.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await testMain();
}
