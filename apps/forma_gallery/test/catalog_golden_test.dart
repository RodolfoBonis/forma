@Tags(<String>['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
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
const Map<String, Map<String, String>> _skips = <String, Map<String, String>>{};

/// Pixel-golden baseline for every catalog use case, under every theme.
///
/// Walks [galleryRoot] and, for each use case of each component under each
/// [galleryThemes] entry, renders it with its DEFAULT knob values (via the
/// gallery's own [UseCaseHost] + [KnobsController]) and compares against a
/// golden at `test/goldens/<theme>/<folder-path>/<component>__<use-case>.png`.
///
/// Fonts: [loadAppFonts] registers every family declared in the gallery's test
/// asset bundle (its `FontManifest.json`). That now includes each brand's
/// bundled Inter (`packages/forma_theme_*/Inter`) alongside Gestalar's Fraunces
/// + DM Sans, so every theme renders with its real, package-bundled fonts and
/// nothing is fetched or loaded from a test-only copy.
void main() {
  setUpAll(() async {
    // Exact unless the run sets FORMA_GOLDEN_TOLERANCE_PERCENT (CI does: its
    // runner anti-aliases edges slightly differently from the machine that
    // generated the goldens).
    useFormaGoldenComparator();
    await loadAppFonts();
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

  // A golden must never be recorded in a fallback font. Every font family a
  // theme's v4 type scale (`context.forma.typography`) uses must be present in
  // the loaded font manifest; `loadAppFonts` registers exactly the families in
  // the gallery's `FontManifest.json`, so a family missing here would render in
  // the platform fallback and bake the wrong glyphs into a golden.
  testWidgets('every theme typography family is in the font manifest', (
    tester,
  ) async {
    // Reading an asset is real I/O, so it must run outside the widget tester's
    // fake-async zone (a bare await here never completes and the test times
    // out). `loadAppFonts` above registers the families this manifest lists.
    final manifestRaw = (await tester.runAsync(
      () => rootBundle.loadString('FontManifest.json'),
    ))!;
    final families = <String>{
      for (final entry in json.decode(manifestRaw) as List<dynamic>)
        (entry as Map<String, dynamic>)['family'] as String,
    };

    for (final theme in galleryThemes) {
      final scale = theme.data.extension<FormaThemeData>()?.typography;
      expect(
        scale,
        isNotNull,
        reason: '${theme.name} registers no FormaThemeData',
      );
      for (final style in _scaleStyles(scale!)) {
        final family = style.fontFamily;
        if (family == null) continue;
        expect(
          families,
          contains(family),
          reason:
              '${theme.name}: typography family "$family" is not in the loaded '
              'font manifest, so a golden would record it in a fallback font',
        );
      }
    }
  });
}

/// The 18 `TextStyle`s of a [FormaTypeScale], for the font-manifest guard.
List<TextStyle> _scaleStyles(FormaTypeScale s) => <TextStyle>[
  s.display,
  s.headingXl,
  s.headingLg,
  s.headingMd,
  s.headingSm,
  s.titleLg,
  s.titleMd,
  s.titleSm,
  s.bodyLg,
  s.bodyMd,
  s.bodyMdStrong,
  s.bodySm,
  s.bodySmStrong,
  s.caption,
  s.captionStrong,
  s.overline,
  s.navLabel,
  s.navLabelStrong,
];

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
