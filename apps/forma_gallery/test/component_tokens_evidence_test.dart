// Evidence test for the component-token tier. It proves:
//
//   1. Every brand registers its generated `<Prefix>Components` holder, one per
//      mode (light/dark), on its theme's `FormaThemeData`.
//   2. The non-colour defaults are exactly what the three widgets hard-coded
//      before the token tier (badge w600 / 11 px, avatar w700, mode toggle w400
//      unselected / w700 selected), and the `alertBanner.urgencySurface` core
//      default aliases the v4 `feedback.danger.soft` semantic colour.
//   3. The real widgets read `context.forma.components`: override a token
//      through the theme's `FormaThemeData` and the rendered `Text` follows it.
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

/// The Plantão Fácil (Inter) v4 colours — an Inter brand pins no `wght` axis,
/// so a rendered `fontWeight` equals the token directly, the cleanest way to
/// observe the read.
final FormaColors _pfColors = PlantaoFacilTheme.light
    .extension<FormaThemeData>()!
    .colors;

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

/// Registers [components] on the Plantão Fácil [FormaThemeData] so the widgets
/// read them through `context.forma.components`.
ThemeData _themeWith(FormaComponents components) {
  final data = PlantaoFacilTheme.light.extension<FormaThemeData>()!.copyWith(
    components: components,
  );
  return ThemeData(extensions: <ThemeExtension<dynamic>>[data]);
}

const _badge = FormaBadge(label: 'Badge', variant: FormaBadgeVariant.primary);
const _avatar = FormaAvatar(initial: 'A', color: Color(0xFF123456));

Widget get _toggle => FormaModeToggle(
  options: const <String>['One', 'Two'],
  selectedIndex: 0,
  onChanged: (_) {},
);

Widget get _primaryBtn => FormaButton.primary(label: 'Go', onPressed: () {});
Widget get _dangerBtn => FormaButton.danger(label: 'Del', onPressed: () {});
Widget get _checkbox => FormaCheckbox(value: true, onChanged: (_) {});
const _push = FormaPushNotification(appName: 'Proj', body: 'oi');

/// The colour an [Icon] paints.
Color _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color!;

void main() {
  group('every brand registers its per-mode component holder', () {
    // (brand, light theme, its light holder, dark theme, its dark holder).
    final brands =
        <(String, ThemeData?, FormaComponents?, ThemeData?, FormaComponents?)>[
          (
            'gestalar',
            GestalarTheme.light,
            GestalarComponents.light,
            GestalarTheme.dark,
            GestalarComponents.dark,
          ),
          (
            'plantao_facil',
            PlantaoFacilTheme.light,
            PfComponents.light,
            null,
            null,
          ),
          ('dominus', null, null, DominusTheme.dark, DominusComponents.dark),
          (
            'spooliq',
            SpooliqTheme.light,
            SpooliqComponents.light,
            SpooliqTheme.dark,
            SpooliqComponents.dark,
          ),
        ];

    for (final (name, light, lightHolder, dark, darkHolder) in brands) {
      test('$name registers its <Prefix>Components holder per mode', () {
        if (light != null) expect(_components(light), lightHolder);
        if (dark != null) expect(_components(dark), darkHolder);
      });
    }

    test('the non-colour defaults are the weights the widgets hard-coded', () {
      final d = FormaComponentDefaults.resolve(_pfColors);
      expect(d.badge.labelSize, 11);
      expect(d.badge.labelWeight, FontWeight.w600);
      expect(d.avatar.initialsWeight, FontWeight.w700);
      expect(d.modeToggle.labelWeight, FontWeight.w400);
      expect(d.modeToggle.selectedLabelWeight, FontWeight.w700);
    });

    test('the core urgencySurface default aliases feedback.danger.soft', () {
      final d = FormaComponentDefaults.resolve(_pfColors);
      expect(d.alertBanner.urgencySurface, _pfColors.feedback.danger.soft);
    });
  });

  group('the widgets read context.forma.components', () {
    const overridden = FormaComponents(
      badge: FormaBadgeTokens(labelSize: 20, labelWeight: FontWeight.w300),
      avatar: FormaAvatarTokens(initialsWeight: FontWeight.w300),
      modeToggle: FormaModeToggleTokens(
        labelWeight: FontWeight.w300,
        selectedLabelWeight: FontWeight.w900,
        selectedLabelColor: Color(0xFF33CC33),
      ),
      alertBanner: FormaAlertBannerTokens(urgencySurface: Color(0xFF123456)),
      button: FormaButtonTokens(
        primaryForeground: Color(0xFFAA1111),
        dangerForeground: Color(0xFFBB2222),
      ),
      checkbox: FormaCheckboxTokens(checkColor: Color(0xFFCC3333)),
      pushNotification: FormaPushNotificationTokens(
        iconForeground: Color(0xFFDD4444),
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

    testWidgets('mode toggle selected label follows selectedLabelColor', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _toggle));
      expect(_style(tester, 'One').color, const Color(0xFF33CC33));
    });

    testWidgets('primary button label follows button.primaryForeground', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _primaryBtn));
      expect(_style(tester, 'Go').color, const Color(0xFFAA1111));
    });

    testWidgets('danger button label follows button.dangerForeground', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _dangerBtn));
      expect(_style(tester, 'Del').color, const Color(0xFFBB2222));
    });

    testWidgets('checkbox checkmark follows checkbox.checkColor', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _checkbox));
      expect(_iconColor(tester, Icons.check), const Color(0xFFCC3333));
    });

    testWidgets('push-notification icon follows the iconForeground token', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _push));
      // The fallback app-icon shows the app name's first letter.
      expect(_style(tester, 'P').color, const Color(0xFFDD4444));
    });
  });

  group('Gestalar dark pins the on-brand component foregrounds to white', () {
    final theme = GestalarTheme.dark;

    testWidgets('checkbox checkmark is white (not its warm onBrand ink)', (
      tester,
    ) async {
      await tester.pumpWidget(_host(theme, _checkbox));
      expect(_iconColor(tester, Icons.check), const Color(0xFFFFFFFF));
    });

    testWidgets('push-notification icon is white', (tester) async {
      await tester.pumpWidget(_host(theme, _push));
      expect(_style(tester, 'P').color, const Color(0xFFFFFFFF));
    });

    testWidgets('with the real defaults the badge renders the default weight', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_themeWith(FormaComponentDefaults.resolve(_pfColors)), _badge),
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
    final theme = _themeWith(FormaComponentDefaults.resolve(_pfColors));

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
