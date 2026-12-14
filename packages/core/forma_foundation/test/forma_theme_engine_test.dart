import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A distinct legacy colour contract: no two slots share a colour, and the
/// optional slots (`onPrimary`, `surfaceElevated`) are set, so every mapping
/// the engine performs is observable and the `resolved*` getters are exercised.
const _legacy = FormaThemeExtension(
  appBackground: Color(0xFF0E0B0F),
  cardBackground: Color(0xFF17131A),
  primaryColor: Color(0xFF9B2242),
  primarySurface: Color(0xFF2A121A),
  primaryBorder: Color(0xFF5A2334),
  secondaryColor: Color(0xFFC77A93),
  secondarySurface: Color(0xFF2A171D),
  accentColor: Color(0xFFC9A66B),
  accentSurface: Color(0xFF2A2417),
  textPrimary: Color(0xFFF5F1F4),
  textMuted: Color(0xFFB6ABB8),
  textHint: Color(0xFF7C7280),
  border: Color(0xFF2A2430),
  borderStrong: Color(0xFF3A3340),
  successColor: Color(0xFF4E9A6B),
  successSurface: Color(0xFF15271C),
  successText: Color(0xFF8FD9AB),
  warningColor: Color(0xFFD89A3F),
  warningSurface: Color(0xFF2A2113),
  warningText: Color(0xFFEEC07A),
  urgencySurface: Color(0xFF2E1413),
  errorColor: Color(0xFFE5484D),
  errorSurface: Color(0xFF2E1517),
  errorText: Color(0xFFF2999B),
  infoSurface: Color(0xFF15203A),
  infoText: Color(0xFFA8C2F7),
  onPrimary: Color(0xFFFFFEFD),
  surfaceElevated: Color(0xFF221B28),
);

/// A v4 shape whose dialog radius (6) is distinct from the others and from the
/// checkbox radius (4) the spec sets, so the radii are observable.
const _shape = FormaShape(button: 2, input: 3, card: 4, chip: 5, dialog: 6);

const _density = FormaDensity(
  mode: FormaDensityMode.compact,
  buttonHeight: 40,
  buttonHeightSm: 32,
  inputHeight: 40,
  minTouchTarget: 36,
  fullWidthButtons: false,
);

/// A type scale whose 18 roles all have a distinct `fontSize`, so a `TextTheme`
/// slot wired to the wrong role is caught by the size alone.
FormaTypeScale _distinctScale() =>
    FormaTypeScale.fromLegacy(FormaTypographyExtension.fromFont('Fake'))
        .copyWith(
          display: const TextStyle(fontSize: 101),
          headingXl: const TextStyle(fontSize: 102),
          headingLg: const TextStyle(fontSize: 103),
          headingMd: const TextStyle(fontSize: 104),
          headingSm: const TextStyle(fontSize: 105),
          titleLg: const TextStyle(fontSize: 106),
          titleMd: const TextStyle(fontSize: 107),
          titleSm: const TextStyle(fontSize: 108),
          bodyLg: const TextStyle(fontSize: 109),
          bodyMd: const TextStyle(fontSize: 110),
          bodyMdStrong: const TextStyle(fontSize: 111),
          bodySm: const TextStyle(fontSize: 112),
          bodySmStrong: const TextStyle(fontSize: 113),
          caption: const TextStyle(fontSize: 114),
          captionStrong: const TextStyle(fontSize: 115),
          overline: const TextStyle(fontSize: 116),
          navLabel: const TextStyle(fontSize: 117),
          navLabelStrong: const TextStyle(fontSize: 118),
        );

FormaThemeData _data() => FormaThemeData(
  colors: FormaColors.fromLegacy(_legacy),
  typography: _distinctScale(),
  shape: _shape,
  density: _density,
  elevation: FormaEffectsDefaults.elevation,
  motion: FormaEffectsDefaults.motion,
  components: FormaComponentDefaults.components,
);

/// Minimal brand theme extensions, to prove `brandExtensions` are registered
/// and that two *different* types can be registered in one call.
@immutable
class _ExtA extends ThemeExtension<_ExtA> {
  const new(this.mark);
  final Color mark;
  @override
  _ExtA copyWith({Color? mark}) => _ExtA(mark ?? this.mark);
  @override
  _ExtA lerp(ThemeExtension<_ExtA>? other, double t) => this;
}

@immutable
class _ExtB extends ThemeExtension<_ExtB> {
  const new(this.mark);
  final Color mark;
  @override
  _ExtB copyWith({Color? mark}) => _ExtB(mark ?? this.mark);
  @override
  _ExtB lerp(ThemeExtension<_ExtB>? other, double t) => this;
}

const _seed = Color(0xFF336699);

/// The full spec: every sub-theme the engine can turn on is on, so every field
/// is observable. Secondary comes from the accent slot here.
const _fullSpec = FormaMaterialSpec(
  colorScheme: FormaColorSchemeSpec(
    secondarySource: FormaSchemeSecondarySource.accentColor,
  ),
  surfaceOverlays: true,
  focusAlpha: 0.12,
  removeSplash: true,
  checkboxRadius: 4,
  dialog: FormaDialogSpec(elevation: 12),
  snackBar: true,
  bottomSheet: true,
  progressIndicator: true,
  scrollbar: FormaScrollbarSpec(),
  tooltip: FormaTooltipSpec(
    background: Color(0xFF111213),
    foreground: Color(0xFFFAFBFC),
  ),
  menuSurface: FormaMenuSurfaceSpec(),
);

RoundedRectangleBorder _rrb(ShapeBorder? shape) =>
    shape! as RoundedRectangleBorder;

void main() {
  group('toThemeData — base, shared by every brand', () {
    final data = _data();
    final theme = data.toThemeData(legacyColors: _legacy, seedColor: _seed);

    test('is a Material 3 theme at the requested brightness', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
    });

    test('scaffold background is the legacy appBackground', () {
      expect(theme.scaffoldBackgroundColor, _legacy.appBackground);
    });

    test('visual density comes from the v4 density', () {
      expect(theme.visualDensity, _density.visualDensity);
      expect(theme.visualDensity, VisualDensity.compact);
    });

    test('colour scheme is the plain seeded scheme (no mapping)', () {
      final seeded = ColorScheme.fromSeed(seedColor: _seed);
      expect(theme.colorScheme.primary, seeded.primary);
      expect(theme.colorScheme.surface, seeded.surface);
      expect(theme.colorScheme.primary, isNot(_legacy.primaryColor));
    });

    test('registers the scaffolding extensions and the FormaThemeData', () {
      expect(theme.extension<FormaThemeExtension>(), _legacy);
      expect(
        theme.extension<FormaTypographyExtension>()!.body14,
        data.typography.toLegacy().body14,
      );
      final shapeExt = theme.extension<FormaShapeExtension>()!;
      final expected = data.shape.toLegacy(data.density);
      expect(shapeExt.dialogRadius, expected.dialogRadius);
      expect(shapeExt.buttonRadius, expected.buttonRadius);
      expect(shapeExt.visualDensity, expected.visualDensity);
      expect(theme.extension<FormaThemeData>(), data);
    });

    test('registers brand extensions of two different types in one call', () {
      final withBrand = data.toThemeData(
        legacyColors: _legacy,
        seedColor: _seed,
        brandExtensions: const <ThemeExtension<dynamic>>[
          _ExtA(Color(0xFF010203)),
          _ExtB(Color(0xFF040506)),
        ],
      );
      expect(withBrand.extension<_ExtA>()?.mark, const Color(0xFF010203));
      expect(withBrand.extension<_ExtB>()?.mark, const Color(0xFF040506));
      // The scaffolding + v4 extensions are still registered alongside them.
      expect(withBrand.extension<FormaThemeExtension>(), _legacy);
      expect(withBrand.extension<FormaThemeData>(), data);
    });

    group('TextTheme maps every role to the right slot and colour', () {
      final tt = theme.textTheme;
      final expected = <String, (double, Color)>{
        'displayLarge': (101, _legacy.textPrimary),
        'displayMedium': (102, _legacy.textPrimary),
        'displaySmall': (103, _legacy.textPrimary),
        'headlineLarge': (103, _legacy.textPrimary),
        'headlineMedium': (104, _legacy.textPrimary),
        'headlineSmall': (105, _legacy.textPrimary),
        'titleLarge': (106, _legacy.textPrimary),
        'titleMedium': (107, _legacy.textPrimary),
        'titleSmall': (108, _legacy.textPrimary),
        'bodyLarge': (109, _legacy.textPrimary),
        'bodyMedium': (110, _legacy.textPrimary),
        'bodySmall': (112, _legacy.textPrimary),
        'labelLarge': (111, _legacy.textPrimary),
        'labelMedium': (115, _legacy.textMuted),
        'labelSmall': (116, _legacy.textMuted),
      };
      final slots = <String, TextStyle?>{
        'displayLarge': tt.displayLarge,
        'displayMedium': tt.displayMedium,
        'displaySmall': tt.displaySmall,
        'headlineLarge': tt.headlineLarge,
        'headlineMedium': tt.headlineMedium,
        'headlineSmall': tt.headlineSmall,
        'titleLarge': tt.titleLarge,
        'titleMedium': tt.titleMedium,
        'titleSmall': tt.titleSmall,
        'bodyLarge': tt.bodyLarge,
        'bodyMedium': tt.bodyMedium,
        'bodySmall': tt.bodySmall,
        'labelLarge': tt.labelLarge,
        'labelMedium': tt.labelMedium,
        'labelSmall': tt.labelSmall,
      };
      for (final entry in expected.entries) {
        test('${entry.key} uses the right role size and colour', () {
          final style = slots[entry.key]!;
          expect(style.fontSize, entry.value.$1, reason: entry.key);
          expect(style.color, entry.value.$2, reason: entry.key);
        });
      }
    });

    group('a seed-only spec leaves every component theme at its default', () {
      final ref = ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      );

      test('no splash / colour overlays', () {
        expect(theme.splashFactory, ref.splashFactory);
        expect(theme.canvasColor, ref.canvasColor);
        expect(theme.dividerColor, ref.dividerColor);
      });

      test('component sub-themes are the Material defaults', () {
        expect(theme.dialogTheme, const DialogThemeData());
        expect(theme.checkboxTheme, const CheckboxThemeData());
        expect(theme.scrollbarTheme, const ScrollbarThemeData());
        expect(theme.tooltipTheme, const TooltipThemeData());
        expect(theme.popupMenuTheme, const PopupMenuThemeData());
        expect(theme.menuTheme, const MenuThemeData());
        expect(theme.bottomSheetTheme, const BottomSheetThemeData());
        expect(theme.snackBarTheme, const SnackBarThemeData());
        expect(
          theme.progressIndicatorTheme,
          const ProgressIndicatorThemeData(),
        );
        expect(theme.dividerTheme, const DividerThemeData());
        expect(theme.textSelectionTheme, const TextSelectionThemeData());
      });
    });
  });

  group('toThemeData — the full spec, every sub-theme field pinned', () {
    final data = _data();
    final theme = data.toThemeData(
      legacyColors: _legacy,
      seedColor: _seed,
      spec: _fullSpec,
    );

    test('colour scheme maps every slot from the legacy contract', () {
      final s = theme.colorScheme;
      expect(s.primary, _legacy.primaryColor);
      expect(s.onPrimary, _legacy.resolvedOnPrimary);
      expect(s.secondary, _legacy.accentColor);
      expect(s.error, _legacy.errorColor);
      expect(s.surface, _legacy.cardBackground);
      expect(s.onSurface, _legacy.textPrimary);
      expect(s.outline, _legacy.borderStrong);
      expect(s.outlineVariant, _legacy.border);
      expect(s.surfaceContainerLowest, _legacy.cardBackground);
      expect(s.surfaceContainerLow, _legacy.cardBackground);
      expect(s.surfaceContainer, _legacy.resolvedSurfaceElevated);
      expect(s.surfaceContainerHigh, _legacy.resolvedSurfaceElevated);
      expect(s.surfaceContainerHighest, _legacy.appBackground);
    });

    test('surface overlays and focus', () {
      expect(theme.canvasColor, _legacy.appBackground);
      expect(theme.dividerColor, _legacy.border);
      expect(theme.hoverColor, _legacy.textPrimary.withValues(alpha: 0.04));
      expect(theme.focusColor, _legacy.primaryColor.withValues(alpha: 0.12));
    });

    test('text selection theme — cursor, selection and handle', () {
      final sel = theme.textSelectionTheme;
      expect(sel.cursorColor, _legacy.primaryColor);
      expect(sel.selectionColor, _legacy.primaryColor.withValues(alpha: 0.25));
      expect(sel.selectionHandleColor, _legacy.primaryColor);
    });

    test('divider theme — colour, thickness and space', () {
      expect(theme.dividerTheme.color, _legacy.border);
      expect(theme.dividerTheme.thickness, 1);
      expect(theme.dividerTheme.space, 1);
    });

    test('splash removed', () {
      expect(theme.splashFactory, NoSplash.splashFactory);
    });

    test('dialog — background, tint, shape radius and elevation', () {
      expect(theme.dialogTheme.backgroundColor, _legacy.cardBackground);
      expect(theme.dialogTheme.surfaceTintColor, Colors.transparent);
      expect(theme.dialogTheme.elevation, 12);
      expect(
        _rrb(theme.dialogTheme.shape).borderRadius,
        BorderRadius.circular(6),
      );
    });

    test('checkbox — radius, side colour/width and fill per state', () {
      expect(
        _rrb(theme.checkboxTheme.shape).borderRadius,
        BorderRadius.circular(4),
      );
      expect(theme.checkboxTheme.side?.color, _legacy.borderStrong);
      expect(theme.checkboxTheme.side?.width, 1.5);
      final fill = theme.checkboxTheme.fillColor!;
      expect(
        fill.resolve(<WidgetState>{WidgetState.selected}),
        _legacy.primaryColor,
      );
      expect(fill.resolve(<WidgetState>{}), Colors.transparent);
    });

    test('scrollbar — thickness, radius and thumb colour', () {
      final sb = theme.scrollbarTheme;
      expect(sb.thickness!.resolve(<WidgetState>{}), 8);
      expect(sb.radius, const Radius.circular(8));
      expect(
        sb.thumbColor!.resolve(<WidgetState>{}),
        _legacy.textMuted.withValues(alpha: 0.35),
      );
    });

    test('tooltip — wait, padding, text colour/size and decoration', () {
      final tip = theme.tooltipTheme;
      expect(tip.waitDuration, const Duration(milliseconds: 400));
      expect(
        tip.padding,
        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      );
      expect(tip.textStyle?.color, const Color(0xFFFAFBFC));
      // caption role (size 114 in the distinct scale).
      expect(tip.textStyle?.fontSize, 114);
      final deco = tip.decoration! as BoxDecoration;
      expect(deco.color, const Color(0xFF111213));
      expect(deco.borderRadius, BorderRadius.circular(6));
    });

    test('popup menu — colour, tint, elevation and shape', () {
      final pm = theme.popupMenuTheme;
      expect(pm.color, _legacy.resolvedSurfaceElevated);
      expect(pm.surfaceTintColor, Colors.transparent);
      expect(pm.elevation, 8);
      final shape = _rrb(pm.shape);
      expect(shape.borderRadius, BorderRadius.circular(10));
      expect(shape.side.color, _legacy.border);
    });

    test('menu anchor — colour, tint and shape', () {
      final style = theme.menuTheme.style!;
      expect(
        style.backgroundColor!.resolve(<WidgetState>{}),
        _legacy.resolvedSurfaceElevated,
      );
      expect(
        style.surfaceTintColor!.resolve(<WidgetState>{}),
        Colors.transparent,
      );
      final shape =
          style.shape!.resolve(<WidgetState>{})! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(10));
      expect(shape.side.color, _legacy.border);
    });

    test('progress indicator — colour and track', () {
      expect(theme.progressIndicatorTheme.color, _legacy.primaryColor);
      expect(
        theme.progressIndicatorTheme.linearTrackColor,
        _legacy.primarySurface,
      );
    });

    test('snackbar — behaviour, background and shape', () {
      final sn = theme.snackBarTheme;
      expect(sn.behavior, SnackBarBehavior.floating);
      expect(sn.backgroundColor, _legacy.resolvedSurfaceElevated);
      expect(_rrb(sn.shape).borderRadius, BorderRadius.circular(6));
    });

    test('bottom sheet — background, tint and top-radius shape', () {
      final bs = theme.bottomSheetTheme;
      expect(bs.backgroundColor, _legacy.resolvedSurfaceElevated);
      expect(bs.surfaceTintColor, Colors.transparent);
      expect(
        _rrb(bs.shape).borderRadius,
        const BorderRadius.vertical(top: Radius.circular(6)),
      );
    });
  });

  group('toThemeData — scheme secondary source and dialog elevation', () {
    final data = _data();

    test('secondaryColor source feeds ColorScheme.secondary', () {
      final theme = data.toThemeData(
        legacyColors: _legacy,
        seedColor: _seed,
        spec: const FormaMaterialSpec(colorScheme: FormaColorSchemeSpec()),
      );
      expect(theme.colorScheme.secondary, _legacy.secondaryColor);
    });

    test('a dialog spec with no elevation keeps the Material default', () {
      final theme = data.toThemeData(
        legacyColors: _legacy,
        seedColor: _seed,
        spec: const FormaMaterialSpec(dialog: FormaDialogSpec()),
      );
      expect(theme.dialogTheme.elevation, isNull);
      expect(theme.dialogTheme.backgroundColor, _legacy.cardBackground);
    });
  });

  group('toThemeData — the TextTheme merge behaviour', () {
    final data = _data();

    test('merged (the default) gains Material decoration metadata', () {
      final theme = data.toThemeData(legacyColors: _legacy, seedColor: _seed);
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, TextDecoration.none);
      expect(body.decorationColor, isNotNull);
      expect(body.fontSize, 110);
      expect(body.color, _legacy.textPrimary);
    });

    test('as-is keeps the raw Forma styles (no decoration metadata)', () {
      final theme = data.toThemeData(
        legacyColors: _legacy,
        seedColor: _seed,
        spec: const FormaMaterialSpec(mergeTextTheme: false),
      );
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, isNull);
      expect(body.decorationColor, isNull);
      expect(body.fontSize, 110);
      expect(body.color, _legacy.textPrimary);
    });
  });
}
