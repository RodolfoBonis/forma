import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

export 'package:forma_testing/forma_testing.dart' show FormaTestTheme;

/// The canonical fake [FormaThemeExtension] for widget tests.
///
/// Thin alias over [FormaTestTheme.colors]; kept so the existing test files
/// (which import this name) do not need editing.
const FormaThemeExtension testExtension = FormaTestTheme.colors;

/// Wraps [child] in a [MaterialApp] carrying the shared Forma test theme
/// (mobile shape). Delegates to [wrapWithTestTheme].
Widget wrapForTest(Widget child) => wrapWithTestTheme(child);

/// Like [wrapForTest] but registers [FormaShapeExtension.desktop] so components
/// render in their compact, pointer-first desktop form.
Widget wrapForTestDesktop(Widget child) =>
    wrapWithTestTheme(child, desktop: true);
