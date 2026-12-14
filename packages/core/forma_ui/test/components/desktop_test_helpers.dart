import 'package:forma_testing/forma_testing.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Wraps [child] like [wrapForTest] but in the compact, pointer-first desktop
/// density (via [FormaShapeExtension.desktop]).
///
/// Delegates to [wrapWithTestTheme] so the theme carries the v4
/// [FormaThemeData] (desktop shape + density) that migrated components read
/// through `context.forma`, alongside the legacy extensions. [child] is placed
/// flush at the top-left of the [Scaffold] body (not centred).
Widget wrapForDesktopTest(Widget child) =>
    wrapWithTestTheme(child, desktop: true, center: false);

/// A desktop-density wrapper that centres [child] in a generous viewport, so
/// overlays (dialogs, toasts, sheets) launched from it have room to lay out.
Widget wrapForDesktopOverlayTest(Widget child) =>
    wrapWithTestTheme(child, desktop: true);
