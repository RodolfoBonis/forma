// Phase 2c-3 evidence test. Records what the three component-token components
// render TODAY, under a brand whose fonts pin the `wght` variation axis
// (Gestalar) and under an Inter brand that does not (Plantão Fácil), and guards
// the phase-3 migration.
//
// No component reads `context.forma.components` yet (that is phase 3). These
// assertions document the status quo and model the style phase 3 will build, so
// the migration can be proven invisible before it happens. The component tokens
// are always read FROM THE ACTIVE THEME (`FormaThemeData.components`), never
// from a brand holder directly, since that is how phase 3 will read them.
//
// It lives in the gallery because only the catalog app depends on BOTH
// `forma_ui` (the components) and the brand packages (the themes); `forma_ui`
// must not know a brand, so the test cannot live there.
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

/// The component tokens registered on [theme] — read the way phase 3 will, off
/// the theme's [FormaThemeData], not a brand holder.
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

/// The effective `wght` variation axis value of [style], or `null` when the
/// style pins no `wght` axis (e.g. an Inter brand).
double? _wghtOf(TextStyle? style) {
  final variations = style?.fontVariations;
  if (variations == null) return null;
  for (final v in variations) {
    if (v.axis == 'wght') return v.value;
  }
  return null;
}

/// The effective `wght` axis of [label]'s rendered style.
double? _wght(WidgetTester tester, String label) =>
    _wghtOf(_style(tester, label));

Widget _host(ThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(body: Center(child: child)),
);

/// Pumps [component] under [theme], optionally inside a non-default [ambient]
/// `DefaultTextStyle`, and returns the ambient text style the component's
/// `Text` resolves against (captured by a sibling under the same
/// `DefaultTextStyle`). The component sets no `DefaultTextStyle` of its own, so
/// the captured style is exactly what its `Text` merges over.
Future<TextStyle> _pump(
  WidgetTester tester,
  ThemeData theme,
  Widget component, {
  TextStyle? ambient,
}) async {
  late TextStyle captured;
  Widget body = Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Builder(
        builder: (context) {
          captured = DefaultTextStyle.of(context).style;
          return const SizedBox.shrink();
        },
      ),
      component,
    ],
  );
  if (ambient != null) body = DefaultTextStyle(style: ambient, child: body);
  await tester.pumpWidget(_host(theme, body));
  return captured;
}

const _badge = FormaBadge(label: 'Badge', variant: FormaBadgeVariant.primary);
const _avatar = FormaAvatar(initial: 'A', color: Color(0xFF123456));

Widget get _toggle => FormaModeToggle(
  options: const <String>['One', 'Two'],
  selectedIndex: 0,
  onChanged: (_) {},
);

void main() {
  group('Gestalar (wght pinned) renders at the component token weight', () {
    // Read from the theme, the way phase 3 will — not from GestalarComponents.
    final tokens = _components(GestalarTheme.light);

    testWidgets('badge label weight and size', (tester) async {
      await tester.pumpWidget(_host(GestalarTheme.light, _badge));
      expect(_wght(tester, 'Badge'), tokens.badge.labelWeight.value.toDouble());
      // The badge font size already matches its labelSize token (11 px).
      expect(_style(tester, 'Badge').fontSize, tokens.badge.labelSize);
      expect(tokens.badge.labelSize, 11);
    });

    testWidgets('avatar initial', (tester) async {
      await tester.pumpWidget(_host(GestalarTheme.light, _avatar));
      expect(_wght(tester, 'A'), tokens.avatar.initialsWeight.value.toDouble());
    });

    testWidgets('mode toggle selected and unselected labels', (tester) async {
      await tester.pumpWidget(_host(GestalarTheme.light, _toggle));
      // 'One' is selected (index 0), 'Two' is not.
      expect(
        _wght(tester, 'One'),
        tokens.modeToggle.selectedLabelWeight.value.toDouble(),
      );
      expect(
        _wght(tester, 'Two'),
        tokens.modeToggle.labelWeight.value.toDouble(),
      );
    });
  });

  group('Inter (no wght axis) renders at the core default weight', () {
    final core = _components(PlantaoFacilTheme.light);

    testWidgets('badge label weight and size', (tester) async {
      await tester.pumpWidget(_host(PlantaoFacilTheme.light, _badge));
      expect(_style(tester, 'Badge').fontWeight, core.badge.labelWeight);
      expect(_style(tester, 'Badge').fontSize, core.badge.labelSize);
      expect(core.badge.labelSize, 11);
      // Inter pins no wght axis, so the component's own weight renders.
      expect(_wght(tester, 'Badge'), isNull);
    });

    testWidgets('avatar initial', (tester) async {
      await tester.pumpWidget(_host(PlantaoFacilTheme.light, _avatar));
      expect(_style(tester, 'A').fontWeight, core.avatar.initialsWeight);
      expect(_wght(tester, 'A'), isNull);
    });

    testWidgets('mode toggle selected and unselected labels', (tester) async {
      await tester.pumpWidget(_host(PlantaoFacilTheme.light, _toggle));
      expect(
        _style(tester, 'One').fontWeight,
        core.modeToggle.selectedLabelWeight,
      );
      expect(_style(tester, 'Two').fontWeight, core.modeToggle.labelWeight);
      expect(_wght(tester, 'One'), isNull);
    });
  });

  group(
    'Gestalar badge/avatar weight is ambient, not the token (finding 1b)',
    () {
      // labelLarge maps to Gestalar's body14Medium (DM Sans wght 500), so its
      // pinned axis differs from the default Scaffold body (body14, wght 400).
      final labelLarge = GestalarTheme.light.textTheme.labelLarge!;
      final tokens = _components(GestalarTheme.light);

      testWidgets('badge inherits the ambient wght, not labelWeight (400)', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            GestalarTheme.light,
            DefaultTextStyle(style: labelLarge, child: _badge),
          ),
        );
        // The badge sets no family, so the rendered wght comes from the ambient
        // DefaultTextStyle (labelLarge, 500), NOT the component token (400).
        // This is why phase 3 must apply the token as a plain `fontWeight`,
        // never as a pinned `wght` FontVariation: pinning 400 here would change
        // pixels from 500 to 400.
        final labelLargeWght = _wghtOf(labelLarge);
        expect(labelLargeWght, 500);
        expect(_wght(tester, 'Badge'), labelLargeWght);
        expect(
          _wght(tester, 'Badge'),
          isNot(tokens.badge.labelWeight.value.toDouble()),
        );
      });

      testWidgets(
        'avatar inherits the ambient wght, not initialsWeight (400)',
        (tester) async {
          await tester.pumpWidget(
            _host(
              GestalarTheme.light,
              DefaultTextStyle(style: labelLarge, child: _avatar),
            ),
          );
          expect(_wght(tester, 'A'), _wghtOf(labelLarge));
          expect(
            _wght(tester, 'A'),
            isNot(tokens.avatar.initialsWeight.value.toDouble()),
          );
        },
      );
    },
  );

  group('the phase-3 style resolves to the same paint (finding 1c)', () {
    // In phase 3 the widgets build `TextStyle(fontSize: tokens.labelSize,
    // fontWeight: tokens.labelWeight)` (and the avatar equivalent) instead of
    // hard-coding the weight. This group builds that style, merges it with the
    // ambient DefaultTextStyle the way `Text` does, and asserts it resolves to
    // the same fontSize, fontFamily and fontVariations — and, for an Inter
    // brand, the same fontWeight — as the style the current widget paints. For
    // Gestalar the fontWeight FIELD differs (today's w600/w700 vs the token's
    // w400), but the pinned wght axis (fontVariations) is equal, so the paint
    // is identical: that one field is the difference phase-3 goldens must
    // confirm is invisible.

    void assertInvisible({
      required TextStyle current,
      required TextStyle phase3,
      required bool weightEqual,
    }) {
      expect(phase3.fontSize, current.fontSize);
      expect(phase3.fontFamily, current.fontFamily);
      expect(phase3.fontVariations, current.fontVariations);
      if (weightEqual) {
        expect(phase3.fontWeight, current.fontWeight);
      } else {
        // The only visible-weight carrier is the wght axis (equal above); the
        // fontWeight field diverges and is ignored by the pinned-axis family.
        expect(phase3.fontWeight, isNot(current.fontWeight));
      }
    }

    for (final theme in <ThemeData>[
      GestalarTheme.light,
      PlantaoFacilTheme.light,
    ]) {
      final tokens = _components(theme);
      final pinsAxis = _wghtOf(theme.textTheme.bodyMedium) != null;
      final label = pinsAxis ? 'Gestalar' : 'Inter';
      // For a pinned-axis brand the fontWeight field diverges (invisible);
      // for an Inter brand it must match exactly.
      final weightEqual = !pinsAxis;

      for (final ambient in <TextStyle?>[null, theme.textTheme.labelLarge]) {
        final where = ambient == null ? 'default' : 'labelLarge';

        testWidgets('$label badge, $where ambient', (tester) async {
          final resolvedAmbient = await _pump(
            tester,
            theme,
            _badge,
            ambient: ambient,
          );
          final current = _style(tester, 'Badge');
          final phase3 = resolvedAmbient.merge(
            TextStyle(
              fontSize: tokens.badge.labelSize,
              fontWeight: tokens.badge.labelWeight,
            ),
          );
          assertInvisible(
            current: current,
            phase3: phase3,
            weightEqual: weightEqual,
          );
        });

        testWidgets('$label avatar, $where ambient', (tester) async {
          final resolvedAmbient = await _pump(
            tester,
            theme,
            _avatar,
            ambient: ambient,
          );
          final current = _style(tester, 'A');
          // The avatar has no size token, so phase 3 keeps the hard-coded size
          // and only swaps the weight for the token.
          final phase3 = resolvedAmbient.merge(
            TextStyle(
              fontSize: FormaAvatarSize.medium.fontSize,
              fontWeight: tokens.avatar.initialsWeight,
            ),
          );
          assertInvisible(
            current: current,
            phase3: phase3,
            weightEqual: weightEqual,
          );
        });
      }

      // The mode toggle sets explicit theme styles (body14Medium/body14 with
      // a family and, for Gestalar, a pinned axis), so the ambient
      // DefaultTextStyle does NOT affect it. Build the phase-3 style from the
      // same theme typography base + the token weight and compare to the
      // current widget style; no ambient merge is needed.
      testWidgets('$label mode toggle (ambient-independent)', (tester) async {
        final typo = theme.extension<FormaTypographyExtension>()!;
        final selectedBase = typo.body14Medium;
        final unselectedBase = typo.body14;

        final currentSelected = selectedBase.copyWith(
          fontWeight: FontWeight.w700,
        );
        final currentUnselected = unselectedBase.copyWith(
          fontWeight: FontWeight.w400,
        );
        final phase3Selected = selectedBase.copyWith(
          fontWeight: tokens.modeToggle.selectedLabelWeight,
        );
        final phase3Unselected = unselectedBase.copyWith(
          fontWeight: tokens.modeToggle.labelWeight,
        );

        // Confirm the bases are what the widget actually paints (so the model
        // is not circular): render the toggle and match the painted styles'
        // fontVariations/family/size to the bases.
        await tester.pumpWidget(_host(theme, _toggle));
        final paintedSelected = _style(tester, 'One');
        final paintedUnselected = _style(tester, 'Two');
        expect(paintedSelected.fontVariations, selectedBase.fontVariations);
        expect(paintedSelected.fontFamily, selectedBase.fontFamily);
        expect(paintedUnselected.fontVariations, unselectedBase.fontVariations);

        // The unselected weight is unchanged in every brand (token == w400).
        assertInvisible(
          current: currentUnselected,
          phase3: phase3Unselected,
          weightEqual: true,
        );
        // The selected weight: for Gestalar the token (500) differs from the
        // ignored fontWeight field (700) but the axis is equal; for Inter the
        // token (700) matches.
        assertInvisible(
          current: currentSelected,
          phase3: phase3Selected,
          weightEqual: weightEqual,
        );
      });
    }
  });

  group('every brand theme registers its own component tokens (finding 3)', () {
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
      test('$name light/dark register <Prefix>Components.components', () {
        for (final theme in <ThemeData?>[light, dark]) {
          if (theme == null) continue;
          expect(_components(theme), holder);
        }
      });
    }

    test('the three Inter brands equal FormaComponentDefaults.components', () {
      expect(PfComponents.components, FormaComponentDefaults.components);
      expect(DominusComponents.components, FormaComponentDefaults.components);
      expect(SpooliqComponents.components, FormaComponentDefaults.components);
    });

    test('Gestalar differs from the defaults in exactly three slots', () {
      const g = GestalarComponents.components;
      const d = FormaComponentDefaults.components;
      expect(g, isNot(d));
      // The three overridden slots (the pinned-axis weights):
      expect(g.badge.labelWeight, isNot(d.badge.labelWeight));
      expect(g.avatar.initialsWeight, isNot(d.avatar.initialsWeight));
      expect(
        g.modeToggle.selectedLabelWeight,
        isNot(d.modeToggle.selectedLabelWeight),
      );
      // Everything else is inherited unchanged.
      expect(g.badge.labelSize, d.badge.labelSize);
      expect(g.modeToggle.labelWeight, d.modeToggle.labelWeight);
    });

    test('the engine registers the FormaThemeData component tokens it is '
        'given, default or overridden', () {
      final ext = PlantaoFacilTheme.light.extension<FormaThemeExtension>()!;
      final base = FormaThemeData(
        colors: FormaColors.fromLegacy(ext),
        typography: FormaTypeScale.fromLegacy(
          FormaTypographyExtension.fromFont('Inter'),
        ),
        shape: FormaShape.fromLegacy(FormaShapeExtension.mobile),
        density: FormaDensity.fromLegacy(FormaShapeExtension.mobile),
        elevation: FormaEffectsDefaults.elevation,
        motion: FormaEffectsDefaults.motion,
        components: FormaComponentDefaults.components,
      );
      final defaulted = base.toThemeData(
        legacyColors: ext,
        seedColor: const Color(0xFF123456),
      );
      expect(_components(defaulted), FormaComponentDefaults.components);

      final overridden = base
          .copyWith(components: GestalarComponents.components)
          .toThemeData(legacyColors: ext, seedColor: const Color(0xFF123456));
      expect(_components(overridden), GestalarComponents.components);
    });
  });
}
