import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A distinct v4 colour contract: no two slots share a colour, so every
/// mapping the engine performs is observable.
const _colors = FormaColors(
  bg: FormaBgColors(canvas: Color(0xFF0E0B0F), subtle: Color(0xFF131017)),
  surface: FormaSurfaceColors(
    base: Color(0xFF17131A),
    raised: Color(0xFF221B28),
    sunken: Color(0xFF090709),
  ),
  text: FormaTextColors(
    primary: Color(0xFFF5F1F4),
    secondary: Color(0xFFB6ABB8),
    tertiary: Color(0xFF7C7280),
    disabled: Color(0xFF685E6B),
    brand: Color(0xFFBE4A68),
    onBrand: Color(0xFFFFFEFD),
    onSecondary: Color(0xFF123456),
    onAccent: Color(0xFF654321),
    onDanger: Color(0xFFABCDEF),
    interactive: Color(0xFF0ABCDE),
  ),
  border: FormaBorderColors(
    subtle: Color(0xFF221C28),
    base: Color(0xFF2A2430),
    strong: Color(0xFF3A3340),
    focus: Color(0xFFCE5C80),
  ),
  icon: FormaIconColors(
    base: Color(0xFFEDE7EE),
    muted: Color(0xFF8E8495),
    onBrand: Color(0xFFF6F1F8),
  ),
  brand: FormaBrandColors(
    base: Color(0xFF9B2242),
    hover: Color(0xFFB12C50),
    pressed: Color(0xFF7E1A36),
    soft: Color(0xFF2A121A),
    softBorder: Color(0xFF5A2334),
    subtle: Color(0xFF3A1626),
  ),
  secondary: FormaSecondaryColors(
    base: Color(0xFFC77A93),
    soft: Color(0xFF2A171D),
  ),
  accent: FormaAccentColors(base: Color(0xFFC9A66B), soft: Color(0xFF2A2417)),
  feedback: FormaFeedbackColors(
    success: FormaFeedbackTone(
      solid: Color(0xFF4E9A6B),
      soft: Color(0xFF15271C),
      onSoft: Color(0xFF8FD9AB),
    ),
    warning: FormaFeedbackTone(
      solid: Color(0xFFD89A3F),
      soft: Color(0xFF2A2113),
      onSoft: Color(0xFFEEC07A),
    ),
    danger: FormaFeedbackTone(
      solid: Color(0xFFE5484D),
      soft: Color(0xFF2E1517),
      onSoft: Color(0xFFF2999B),
    ),
    info: FormaFeedbackTone(
      solid: Color(0xFF5B84D0),
      soft: Color(0xFF15203A),
      onSoft: Color(0xFFA8C2F7),
    ),
  ),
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
FormaTypeScale _distinctScale() => const FormaTypeScale(
  display: TextStyle(fontSize: 101),
  headingXl: TextStyle(fontSize: 102),
  headingLg: TextStyle(fontSize: 103),
  headingMd: TextStyle(fontSize: 104),
  headingSm: TextStyle(fontSize: 105),
  titleLg: TextStyle(fontSize: 106),
  titleMd: TextStyle(fontSize: 107),
  titleSm: TextStyle(fontSize: 108),
  bodyLg: TextStyle(fontSize: 109),
  bodyMd: TextStyle(fontSize: 110),
  bodyMdStrong: TextStyle(fontSize: 111),
  bodySm: TextStyle(fontSize: 112),
  bodySmStrong: TextStyle(fontSize: 113),
  caption: TextStyle(fontSize: 114),
  captionStrong: TextStyle(fontSize: 115),
  overline: TextStyle(fontSize: 116),
  navLabel: TextStyle(fontSize: 117),
  navLabelStrong: TextStyle(fontSize: 118),
);

FormaThemeData _data() => FormaThemeData(
  colors: _colors,
  typography: _distinctScale(),
  shape: _shape,
  density: _density,
  elevation: FormaEffectsDefaults.elevation,
  motion: FormaEffectsDefaults.motion,
  components: FormaComponentDefaults.resolve(_colors),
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
    final theme = data.toThemeData(seedColor: _seed);

    test('is a Material 3 theme at the requested brightness', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
    });

    test('scaffold background is the v4 bg.canvas', () {
      expect(theme.scaffoldBackgroundColor, _colors.bg.canvas);
    });

    test('visual density comes from the v4 density', () {
      expect(theme.visualDensity, _density.visualDensity);
      expect(theme.visualDensity, VisualDensity.compact);
    });

    test('colour scheme is the plain seeded scheme (no mapping)', () {
      final seeded = ColorScheme.fromSeed(seedColor: _seed);
      expect(theme.colorScheme.primary, seeded.primary);
      expect(theme.colorScheme.surface, seeded.surface);
      expect(theme.colorScheme.primary, isNot(_colors.brand.base));
    });

    test('registers only the v4 FormaThemeData', () {
      // The legacy colour/typography/shape extensions were all removed in v4.
      expect(theme.extension<FormaThemeData>(), data);
    });

    test('registers brand extensions of two different types in one call', () {
      final withBrand = data.toThemeData(
        seedColor: _seed,
        brandExtensions: const <ThemeExtension<dynamic>>[
          _ExtA(Color(0xFF010203)),
          _ExtB(Color(0xFF040506)),
        ],
      );
      expect(withBrand.extension<_ExtA>()?.mark, const Color(0xFF010203));
      expect(withBrand.extension<_ExtB>()?.mark, const Color(0xFF040506));
      // The v4 FormaThemeData is still registered alongside them.
      expect(withBrand.extension<FormaThemeData>(), data);
    });

    group('TextTheme maps every role to the right slot and colour', () {
      final tt = theme.textTheme;
      final expected = <String, (double, Color)>{
        'displayLarge': (101, _colors.text.primary),
        'displayMedium': (102, _colors.text.primary),
        'displaySmall': (103, _colors.text.primary),
        'headlineLarge': (103, _colors.text.primary),
        'headlineMedium': (104, _colors.text.primary),
        'headlineSmall': (105, _colors.text.primary),
        'titleLarge': (106, _colors.text.primary),
        'titleMedium': (107, _colors.text.primary),
        'titleSmall': (108, _colors.text.primary),
        'bodyLarge': (109, _colors.text.primary),
        'bodyMedium': (110, _colors.text.primary),
        'bodySmall': (112, _colors.text.primary),
        'labelLarge': (111, _colors.text.primary),
        'labelMedium': (115, _colors.text.secondary),
        'labelSmall': (116, _colors.text.secondary),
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
    final theme = data.toThemeData(seedColor: _seed, spec: _fullSpec);

    test('colour scheme maps every slot from the v4 contract', () {
      final s = theme.colorScheme;
      expect(s.primary, _colors.brand.base);
      expect(s.onPrimary, _colors.text.onBrand);
      expect(s.secondary, _colors.accent.base);
      // Secondary source is the accent, so onSecondary follows text.onAccent.
      expect(s.onSecondary, _colors.text.onAccent);
      expect(s.error, _colors.feedback.danger.solid);
      expect(s.onError, _colors.text.onDanger);
      expect(s.surface, _colors.surface.base);
      expect(s.onSurface, _colors.text.primary);
      expect(s.outline, _colors.border.base);
      expect(s.outlineVariant, _colors.border.subtle);
      expect(s.surfaceContainerLowest, _colors.surface.base);
      expect(s.surfaceContainerLow, _colors.surface.base);
      expect(s.surfaceContainer, _colors.surface.raised);
      expect(s.surfaceContainerHigh, _colors.surface.raised);
      expect(s.surfaceContainerHighest, _colors.bg.canvas);
    });

    test('surface overlays and focus', () {
      expect(theme.canvasColor, _colors.bg.canvas);
      expect(theme.dividerColor, _colors.border.subtle);
      expect(theme.hoverColor, _colors.text.primary.withValues(alpha: 0.04));
      expect(theme.focusColor, _colors.border.focus.withValues(alpha: 0.12));
    });

    test('text selection theme — cursor, selection and handle', () {
      final sel = theme.textSelectionTheme;
      expect(sel.cursorColor, _colors.brand.base);
      expect(sel.selectionColor, _colors.brand.base.withValues(alpha: 0.25));
      expect(sel.selectionHandleColor, _colors.brand.base);
    });

    test('divider theme — colour, thickness and space', () {
      expect(theme.dividerTheme.color, _colors.border.subtle);
      expect(theme.dividerTheme.thickness, 1);
      expect(theme.dividerTheme.space, 1);
    });

    test('splash removed', () {
      expect(theme.splashFactory, NoSplash.splashFactory);
    });

    test('dialog — background, tint, shape radius and elevation', () {
      expect(theme.dialogTheme.backgroundColor, _colors.surface.base);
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
      expect(theme.checkboxTheme.side?.color, _colors.border.base);
      expect(theme.checkboxTheme.side?.width, 1.5);
      final fill = theme.checkboxTheme.fillColor!;
      expect(
        fill.resolve(<WidgetState>{WidgetState.selected}),
        _colors.brand.base,
      );
      expect(fill.resolve(<WidgetState>{}), Colors.transparent);
    });

    test('scrollbar — thickness, radius and thumb colour', () {
      final sb = theme.scrollbarTheme;
      expect(sb.thickness!.resolve(<WidgetState>{}), 8);
      expect(sb.radius, const Radius.circular(8));
      expect(
        sb.thumbColor!.resolve(<WidgetState>{}),
        _colors.text.secondary.withValues(alpha: 0.35),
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
      expect(pm.color, _colors.surface.raised);
      expect(pm.surfaceTintColor, Colors.transparent);
      expect(pm.elevation, 8);
      final shape = _rrb(pm.shape);
      expect(shape.borderRadius, BorderRadius.circular(10));
      expect(shape.side.color, _colors.border.subtle);
    });

    test('menu anchor — colour, tint and shape', () {
      final style = theme.menuTheme.style!;
      expect(
        style.backgroundColor!.resolve(<WidgetState>{}),
        _colors.surface.raised,
      );
      expect(
        style.surfaceTintColor!.resolve(<WidgetState>{}),
        Colors.transparent,
      );
      final shape =
          style.shape!.resolve(<WidgetState>{})! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(10));
      expect(shape.side.color, _colors.border.subtle);
    });

    test('progress indicator — colour and track', () {
      expect(theme.progressIndicatorTheme.color, _colors.brand.base);
      expect(theme.progressIndicatorTheme.linearTrackColor, _colors.brand.soft);
    });

    test('snackbar — behaviour, background and shape', () {
      final sn = theme.snackBarTheme;
      expect(sn.behavior, SnackBarBehavior.floating);
      expect(sn.backgroundColor, _colors.surface.raised);
      expect(_rrb(sn.shape).borderRadius, BorderRadius.circular(6));
    });

    test('snackbar — legible content/close from v4 tokens, not seeded', () {
      final sn = theme.snackBarTheme;
      // Content is the primary text colour (always legible on surface
      // .raised), carried on the bodyMd role — not Material's seeded
      // onInverseSurface (which drops to ~1:1 on this surface).
      expect(sn.contentTextStyle?.color, _colors.text.primary);
      expect(sn.contentTextStyle?.fontSize, 110);
      // The close icon uses the default icon tint, not onInverseSurface.
      expect(sn.closeIconColor, _colors.icon.base);
      // The disabled action uses text.disabled, not the seeded
      // inversePrimary the action shows for a moment when tapped.
      expect(sn.disabledActionTextColor, _colors.text.disabled);
      // The action is always the brand text colour now: the v4 contract
      // declares text.brand-on-surface.raised at AA, so the old fallback to
      // text.primary is dead.
      expect(sn.actionTextColor, _colors.text.brand);
    });

    test('snackbar action is the brand text colour', () {
      final colors = _colors.copyWith(
        text: _colors.text.copyWith(brand: const Color(0xFFFFFFFF)),
      );
      final accented = FormaThemeData(
        colors: colors,
        typography: _distinctScale(),
        shape: _shape,
        density: _density,
        elevation: FormaEffectsDefaults.elevation,
        motion: FormaEffectsDefaults.motion,
        components: FormaComponentDefaults.resolve(colors),
      ).toThemeData(seedColor: _seed, spec: _fullSpec);
      expect(accented.snackBarTheme.actionTextColor, const Color(0xFFFFFFFF));
    });

    test('bottom sheet — background, tint and top-radius shape', () {
      final bs = theme.bottomSheetTheme;
      expect(bs.backgroundColor, _colors.surface.raised);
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
        seedColor: _seed,
        spec: const FormaMaterialSpec(colorScheme: FormaColorSchemeSpec()),
      );
      expect(theme.colorScheme.secondary, _colors.secondary.base);
      // Secondary source is the secondary slot, so onSecondary follows
      // text.onSecondary (not text.onAccent).
      expect(theme.colorScheme.onSecondary, _colors.text.onSecondary);
    });

    test('a dialog spec with no elevation keeps the Material default', () {
      final theme = data.toThemeData(
        seedColor: _seed,
        spec: const FormaMaterialSpec(dialog: FormaDialogSpec()),
      );
      expect(theme.dialogTheme.elevation, isNull);
      expect(theme.dialogTheme.backgroundColor, _colors.surface.base);
    });
  });

  group('interactive-label themes (text.interactive != brand.base)', () {
    // _colors.text.interactive (#0ABCDE) is distinct from brand.base, so these
    // themes are set and observable.
    final theme = _data().toThemeData(seedColor: _seed, spec: _fullSpec);
    final ti = _colors.text.interactive;

    Color? btnFg(ButtonStyle? s) =>
        s?.foregroundColor?.resolve(<WidgetState>{});
    TextStyle label(Set<WidgetState> states) =>
        WidgetStateProperty.resolveAs<TextStyle>(
          theme.inputDecorationTheme.floatingLabelStyle!,
          states,
        );

    test('text / outlined / elevated button labels read text.interactive', () {
      expect(btnFg(theme.textButtonTheme.style), ti);
      expect(btnFg(theme.outlinedButtonTheme.style), ti);
      expect(btnFg(theme.elevatedButtonTheme.style), ti);
    });

    test('selected tab label and list-tile read text.interactive', () {
      expect(theme.tabBarTheme.labelColor, ti);
      expect(theme.listTileTheme.selectedColor, ti);
    });

    test(
      'floating label is interactive only when focused (not error/disabled)',
      () {
        expect(label(<WidgetState>{WidgetState.focused}).color, ti);
        expect(label(<WidgetState>{}).color, isNot(ti));
        expect(
          label(<WidgetState>{WidgetState.focused, WidgetState.error}).color,
          isNot(ti),
        );
        expect(label(<WidgetState>{WidgetState.disabled}).color, isNot(ti));
      },
    );
  });

  group(
    'interactive-label themes stay null when interactive == brand.base',
    () {
      // Equal slot (as Gestalar / PF / SpoolIQ dark author it): no theming, so
      // the ThemeData keeps Material's defaults.
      final colors = _colors.copyWith(
        text: _colors.text.copyWith(interactive: _colors.brand.base),
      );
      final theme = FormaThemeData(
        colors: colors,
        typography: _distinctScale(),
        shape: _shape,
        density: _density,
        elevation: FormaEffectsDefaults.elevation,
        motion: FormaEffectsDefaults.motion,
        components: FormaComponentDefaults.resolve(colors),
      ).toThemeData(seedColor: _seed, spec: _fullSpec);

      test('button / tab / list-tile / input themes are Material defaults', () {
        expect(theme.textButtonTheme, const TextButtonThemeData());
        expect(theme.outlinedButtonTheme, const OutlinedButtonThemeData());
        expect(theme.elevatedButtonTheme, const ElevatedButtonThemeData());
        expect(theme.tabBarTheme.labelColor, isNull);
        expect(theme.listTileTheme.selectedColor, isNull);
        expect(theme.inputDecorationTheme.floatingLabelStyle, isNull);
      });
    },
  );

  group('toThemeData — the TextTheme merge behaviour', () {
    final data = _data();

    test('merged (the default) gains Material decoration metadata', () {
      final theme = data.toThemeData(seedColor: _seed);
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, TextDecoration.none);
      expect(body.decorationColor, isNotNull);
      expect(body.fontSize, 110);
      expect(body.color, _colors.text.primary);
    });

    test('as-is keeps the raw Forma styles (no decoration metadata)', () {
      final theme = data.toThemeData(
        seedColor: _seed,
        spec: const FormaMaterialSpec(mergeTextTheme: false),
      );
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, isNull);
      expect(body.decorationColor, isNull);
      expect(body.fontSize, 110);
      expect(body.color, _colors.text.primary);
    });
  });
}
