// Phase 3a evidence test for the component-token tier. It proves two true
// things, and nothing more:
//
//   1. Every brand's component tokens equal the shared core defaults — i.e.
//      exactly what the three widgets hard-coded before phase 3a (badge w600 /
//      11 px, avatar w700, mode toggle w400 unselected / w700 selected). No
//      brand overrides them, so reading the tokens is behaviour-identical for
//      every brand (the catalog goldens are the pixel proof).
//   2. The real widgets read `context.forma.components`: override a token
//      through the theme's `FormaThemeData` and the rendered `Text` follows it.
//
// Phase 2c-3 shipped Gestalar overrides (400/400/500) on the false premise that
// Gestalar's pinned `wght` axis makes a component's `fontWeight` cosmetic. A
// pixel-buffer render proved otherwise: the axis never moves, but a requested
// `fontWeight` >= w600 still synthesises bold, so w600/w700 render visibly
// bolder than w400/w500. Those overrides changed what Gestalar rendered, so
// they were removed; Gestalar now inherits the defaults like every other brand.
//
// This file lives in the gallery because only the catalog app depends on BOTH
// `forma_ui` (the components) and the brand packages (the themes).
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_theme_dominus/forma_theme_dominus.dart';
import 'package:forma_theme_dominus/theme/dominus_components.g.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:forma_theme_gestalar/theme/gestalar_components.g.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_components.g.dart';
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';
import 'package:forma_theme_spooliq/theme/spooliq_components.g.dart';
import 'package:material_ui/material_ui.dart';

/// The component tokens registered on [theme], read off its [FormaThemeData]
/// the way the widgets do.
FormaComponents _components(ThemeData theme) =>
    theme.extension<FormaThemeData>()!.components;

/// The effective (DefaultTextStyle-merged) style of the `Text` rendering
/// [label], read off the `RichText` the `Text` builds.
TextStyle _style(WidgetTester tester, String label) {
  final rich = tester
      .widgetList<RichText>(find.byType(RichText))
      .firstWhere((r) => r.text.toPlainText() == label);
  return rich.text.style!;
}

Widget _host(ThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(body: Center(child: child)),
);

/// Builds a real (engine-produced) `ThemeData` carrying [components], on the
/// Plantão Fácil (Inter) colours — an Inter brand pins no `wght` axis, so the
/// rendered `fontWeight` field equals the token directly, the cleanest way to
/// observe the read.
ThemeData _themeWith(FormaComponents components) {
  final ext = PlantaoFacilTheme.light.extension<FormaThemeExtension>()!;
  final data = FormaThemeData(
    colors: FormaColors.fromLegacy(ext),
    typography: FormaTypeScale.fromLegacy(
      FormaTypographyExtension.fromFont('Inter'),
    ),
    shape: FormaShape.fromLegacy(FormaShapeExtension.mobile),
    density: FormaDensity.fromLegacy(FormaShapeExtension.mobile),
    elevation: FormaEffectsDefaults.elevation,
    motion: FormaEffectsDefaults.motion,
    components: components,
  );
  return data.toThemeData(
    legacyColors: ext,
    seedColor: const Color(0xFF123456),
  );
}

const _badge = FormaBadge(label: 'Badge', variant: FormaBadgeVariant.primary);
const _avatar = FormaAvatar(initial: 'A', color: Color(0xFF123456));

Widget get _toggle => FormaModeToggle(
  options: const <String>['One', 'Two'],
  selectedIndex: 0,
  onChanged: (_) {},
);

void main() {
  group('every brand inherits the shared component-token defaults', () {
    // (brand name, light theme or null, dark theme or null, holder tokens).
    final brands = <(String, ThemeData?, ThemeData?, FormaComponents)>[
      (
        'gestalar',
        GestalarTheme.light,
        GestalarTheme.dark,
        GestalarComponents.components,
      ),
      ('plantao_facil', PlantaoFacilTheme.light, null, PfComponents.components),
      ('dominus', null, DominusTheme.dark, DominusComponents.components),
      (
        'spooliq',
        SpooliqTheme.light,
        SpooliqTheme.dark,
        SpooliqComponents.components,
      ),
    ];

    for (final (name, light, dark, holder) in brands) {
      test('$name registers its <Prefix>Components holder', () {
        for (final theme in <ThemeData?>[light, dark]) {
          if (theme == null) continue;
          expect(_components(theme), holder);
        }
      });
    }

    test('every brand holder equals FormaComponentDefaults.components', () {
      expect(GestalarComponents.components, FormaComponentDefaults.components);
      expect(PfComponents.components, FormaComponentDefaults.components);
      expect(DominusComponents.components, FormaComponentDefaults.components);
      expect(SpooliqComponents.components, FormaComponentDefaults.components);
    });

    test('the defaults are the weights the widgets hard-coded before 3a', () {
      const d = FormaComponentDefaults.components;
      expect(d.badge.labelSize, 11);
      expect(d.badge.labelWeight, FontWeight.w600);
      expect(d.avatar.initialsWeight, FontWeight.w700);
      expect(d.modeToggle.labelWeight, FontWeight.w400);
      expect(d.modeToggle.selectedLabelWeight, FontWeight.w700);
    });
  });

  group('the widgets read context.forma.components', () {
    const overridden = FormaComponents(
      badge: FormaBadgeTokens(labelSize: 20, labelWeight: FontWeight.w300),
      avatar: FormaAvatarTokens(initialsWeight: FontWeight.w300),
      modeToggle: FormaModeToggleTokens(
        labelWeight: FontWeight.w300,
        selectedLabelWeight: FontWeight.w900,
      ),
    );
    final theme = _themeWith(overridden);

    testWidgets('badge follows labelSize and labelWeight', (tester) async {
      await tester.pumpWidget(_host(theme, _badge));
      final style = _style(tester, 'Badge');
      expect(style.fontSize, 20);
      expect(style.fontWeight, FontWeight.w300);
    });

    testWidgets('avatar follows initialsWeight', (tester) async {
      await tester.pumpWidget(_host(theme, _avatar));
      expect(_style(tester, 'A').fontWeight, FontWeight.w300);
    });

    testWidgets('mode toggle follows the selected/unselected weights', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _toggle));
      // 'One' is selected (index 0), 'Two' is not.
      expect(_style(tester, 'One').fontWeight, FontWeight.w900);
      expect(_style(tester, 'Two').fontWeight, FontWeight.w300);
    });

    testWidgets('with the real defaults the badge renders the default weight', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_themeWith(FormaComponentDefaults.components), _badge),
      );
      final style = _style(tester, 'Badge');
      expect(style.fontSize, 11);
      expect(style.fontWeight, FontWeight.w600);
    });
  });

  group('the widgets apply the token as a plain fontWeight', () {
    // Under an Inter theme no theme style carries `fontVariations`, so if a
    // rendered Text has none, the widget did not add a pinned `wght`
    // FontVariation of its own — only a plain `fontWeight`.
    final theme = _themeWith(FormaComponentDefaults.components);

    testWidgets('badge sets no fontVariations', (tester) async {
      await tester.pumpWidget(_host(theme, _badge));
      expect(_style(tester, 'Badge').fontVariations, anyOf(isNull, isEmpty));
    });

    testWidgets('avatar sets no fontVariations', (tester) async {
      await tester.pumpWidget(_host(theme, _avatar));
      expect(_style(tester, 'A').fontVariations, anyOf(isNull, isEmpty));
    });

    testWidgets('mode toggle sets no fontVariations', (tester) async {
      await tester.pumpWidget(_host(theme, _toggle));
      expect(_style(tester, 'One').fontVariations, anyOf(isNull, isEmpty));
      expect(_style(tester, 'Two').fontVariations, anyOf(isNull, isEmpty));
    });
  });
}
