import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

export 'package:forma_testing/forma_testing.dart' show FormaTestTheme;

/// Wraps [child] in a [MaterialApp] carrying the shared Forma test theme
/// (mobile shape). Delegates to [wrapWithTestTheme].
Widget wrapForTest(Widget child) => wrapWithTestTheme(child);

/// Like [wrapForTest] but registers the compact, pointer-first shape/density so
/// components render in their desktop form.
Widget wrapForTestDesktop(Widget child) =>
    wrapWithTestTheme(child, desktop: true);
