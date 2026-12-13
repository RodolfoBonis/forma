/// Forma Design System — shared test-support layer.
///
/// A canonical fake theme (`FormaTestTheme`), a `MaterialApp` wrap/pump helper
/// (`wrapWithTestTheme`), real-font loading for goldens (`loadAppFonts`),
/// golden comparison helpers (`expectWidgetMatchesGolden`, `useGoldenSurface`,
/// `useFormaGoldenComparator`), and the legacy↔v4 colour matcher
/// (`expectLegacyMatchesV4`).
///
/// Depends only on `forma_foundation`, so `forma_ui`, the gallery, and brand
/// packages can dev-depend on it without creating a dependency cycle.
library;

export 'src/app_fonts.dart';
export 'src/forma_test_theme.dart';
export 'src/golden.dart';
export 'src/golden_comparator.dart';
export 'src/legacy_v4_match.dart';
