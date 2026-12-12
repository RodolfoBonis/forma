@Tags(<String>['golden'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_gallery/forma_gallery.dart';
import 'package:forma_gallery/gallery_catalog.dart';
import 'package:forma_gallery/gallery_themes.dart';
// Internal host + knob machinery: reused (not re-implemented) so goldens render
// each use case exactly as the live gallery does, with its default knob values.
import 'package:forma_gallery/src/knobs/knobs_controller.dart';
import 'package:forma_gallery/src/preview/use_case_host.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

/// Surface for mobile-oriented stories (Tokens + Components folders).
const Size _mobileSurface = Size(720, 900);

/// Wider surface for the desktop-oriented stories (tables, boards, sidebars).
const Size _desktopSurface = Size(1280, 900);

/// Stories that cannot be captured deterministically in this phase, keyed by
/// `<component name>` → `<use case name>` → reason. Nothing is dropped
/// silently: each still registers a test that reports itself skipped (with the
/// reason) via [markTestSkipped].
const Map<String, Map<String, String>> _skips = <String, Map<String, String>>{
  'Typography': <String, String>{
    'Type Scale':
        'Renders the legacy static FormaTypography, which is hard-wired to '
        'GoogleFonts.inter and — unlike FormaTypographyExtension.fromFont — '
        'has '
        'no offline fallback, so it throws when google_fonts runtime fetching '
        'is disabled in tests. Capturing it would require bundling Inter or a '
        'library change (out of scope for the phase-0 safety net).',
  },
};

/// Pixel-golden baseline for every catalog use case, under every theme.
///
/// Walks [galleryRoot] and, for each use case of each component under each
/// [galleryThemes] entry, renders it with its DEFAULT knob values (via the
/// gallery's own [UseCaseHost] + [KnobsController]) and compares against a
/// golden at `test/goldens/<theme>/<folder-path>/<component>__<use-case>.png`.
///
/// Fonts: [loadAppFonts] registers the families declared in the gallery's test
/// asset bundle, so Gestalar renders with its real bundled Fraunces + DM Sans.
/// The Inter-based themes (Plantão Fácil, Dominus, SpoolIQ) resolve Inter
/// through google_fonts, which is disabled in tests (see flutter_test_config)
/// and falls back to a plain `fontFamily: 'Inter'` style, so Inter is
/// registered under that family from `test/fonts/Inter.ttf` (a test-only copy,
/// not shipped with the app).
void main() {
  setUpAll(() async {
    // Exact unless the run sets FORMA_GOLDEN_TOLERANCE_PERCENT (CI does: its
    // runner anti-aliases edges slightly differently from the machine that
    // generated the goldens).
    useFormaGoldenComparator();
    await loadAppFonts();
    await loadFontFiles('Inter', <String>[_interFont]);
  });

  for (final theme in galleryThemes) {
    final themeSlug = _slug(theme.name);
    for (final node in galleryRoot) {
      _registerNode(node, const <String>[], theme, themeSlug);
    }
  }

  // A renamed or removed story leaves its PNG behind, and nothing would ever
  // compare against it again. Fail so the stale file gets deleted.
  test('every golden file on disk belongs to a story', () {
    final onDisk = Directory('test/goldens')
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .where((path) => path.endsWith('.png'))
        .map((path) => path.substring('test/'.length))
        .toSet();

    expect(
      onDisk.difference(_expectedGoldens),
      isEmpty,
      reason: 'Delete these golden files: no story produces them any more.',
    );
  });
}

/// Test-only copy of the Inter variable font (SIL OFL, see Inter-OFL.txt).
const String _interFont = 'test/fonts/Inter.ttf';

/// Golden paths (relative to `test/`) that the registered stories produce.
final Set<String> _expectedGoldens = <String>{};

void _registerNode(
  GalleryNode node,
  List<String> path,
  GalleryTheme theme,
  String themeSlug,
) {
  switch (node) {
    case GalleryFolder(:final name, :final children):
      final childPath = <String>[...path, _slug(name)];
      for (final child in children) {
        _registerNode(child, childPath, theme, themeSlug);
      }
    case GalleryComponent(:final name, :final useCases):
      // Desktop stories live under the top-level "Desktop" folder and need the
      // wider surface; everything else uses the mobile surface.
      final surface = path.isNotEmpty && path.first == 'desktop'
          ? _desktopSurface
          : _mobileSurface;
      final componentSlug = _slug(name);

      for (final useCase in useCases) {
        final goldenPath = <String>[
          'goldens',
          themeSlug,
          ...path,
          '${componentSlug}__${_slug(useCase.name)}.png',
        ].join('/');
        final skipReason = _skips[name]?[useCase.name];
        if (skipReason == null) _expectedGoldens.add(goldenPath);

        testWidgets(
          '$themeSlug · ${path.join('/')} · $name · ${useCase.name}',
          (tester) async {
            if (skipReason != null) {
              markTestSkipped(skipReason);
              return;
            }

            final controller = KnobsController();
            addTearDown(controller.dispose);

            final widget = MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme.data,
              home: Scaffold(
                body: UseCaseHost(useCase: useCase, controller: controller),
              ),
            );

            await expectWidgetMatchesGolden(
              tester,
              widget,
              path: goldenPath,
              size: surface,
            );
          },
        );
      }
  }
}

/// Lowercases [input], strips Latin diacritics, and collapses any run of
/// non-alphanumeric characters into a single hyphen, so names map to stable,
/// filesystem-safe path segments (e.g. "Plantão Fácil Light" →
/// "plantao-facil-light", "Navigation & Overlays" → "navigation-overlays").
String _slug(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    buffer.write(_deaccent[rune] ?? String.fromCharCode(rune));
  }
  return buffer
      .toString()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Minimal lowercase Latin-1/diacritics → ASCII map for the characters that
/// actually appear in catalog and theme names.
const Map<int, String> _deaccent = <int, String>{
  0xE0: 'a', // à
  0xE1: 'a', // á
  0xE2: 'a', // â
  0xE3: 'a', // ã
  0xE4: 'a', // ä
  0xE7: 'c', // ç
  0xE8: 'e', // è
  0xE9: 'e', // é
  0xEA: 'e', // ê
  0xEB: 'e', // ë
  0xEC: 'i', // ì
  0xED: 'i', // í
  0xEE: 'i', // î
  0xEF: 'i', // ï
  0xF1: 'n', // ñ
  0xF2: 'o', // ò
  0xF3: 'o', // ó
  0xF4: 'o', // ô
  0xF5: 'o', // õ
  0xF6: 'o', // ö
  0xF9: 'u', // ù
  0xFA: 'u', // ú
  0xFB: 'u', // û
  0xFC: 'u', // ü
};
