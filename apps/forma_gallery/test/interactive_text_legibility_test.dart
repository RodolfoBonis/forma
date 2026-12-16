// Guard (v4 phase 3e follow-up): EVERY forma_ui component that paints a
// brand-coloured interactive LABEL or its paired icon reads the v4
// `text.interactive` slot, under every brand, so it is legible. Renders each
// migrated component (including the ones whose label only appears once an
// overlay opens) under every brand theme, reads the colour it actually paints,
// and asserts it (a) equals `text.interactive` — catching any regression back
// to the `brand.base` fill — and (b), where it sits on a contract-guaranteed
// surface, clears WCAG AA (4.5:1).
//
// The one documented exception is the FILLED primary button, whose label is the
// on-brand foreground: Gestalar dark pairs white with terracotta at 2.78:1.
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/gallery_themes.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color _textColor(WidgetTester tester, String label, {Finder? within}) {
  final finder = within == null
      ? find.byType(RichText)
      : find.descendant(of: within, matching: find.byType(RichText));
  final rich = tester
      .widgetList<RichText>(finder)
      .firstWhere((r) => r.text.toPlainText() == label);
  return rich.text.style!.color!;
}

Color _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color!;

Widget _host(ThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  const minContrast = 4.5;

  for (final gt in galleryThemes) {
    final c = gt.data.extension<FormaThemeData>()!.colors;
    final ti = c.text.interactive;

    // Assert a painted colour is the interactive slot, and (optionally) clears
    // AA on the surface it sits on.
    void check(Color painted, {Color? on, String reason = ''}) {
      expect(painted, ti, reason: '${gt.name} $reason: not text.interactive');
      if (on != null) {
        expect(
          _contrast(painted, on),
          greaterThanOrEqualTo(minContrast),
          reason: '${gt.name} $reason contrast on its surface',
        );
      }
    }

    testWidgets('${gt.name}: ghost/text buttons + badge', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FormaButton.ghost(label: 'Ghost', onPressed: () {}),
              FormaTextButton(label: 'TextBtn', onPressed: () {}),
              const FormaBadge(
                label: 'Badge',
                variant: FormaBadgeVariant.primary,
              ),
            ],
          ),
        ),
      );
      check(_textColor(tester, 'Ghost'), on: c.brand.soft, reason: 'ghost');
      check(_textColor(tester, 'TextBtn'), on: c.bg.canvas, reason: 'textbtn');
      check(_textColor(tester, 'Badge'), on: c.brand.soft, reason: 'badge');
    });

    testWidgets('${gt.name}: selected tab label + count pill', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaTabs(
            index: 0,
            onChanged: (_) {},
            tabs: const [
              FormaTab(label: 'Open', count: 3),
              FormaTab(label: 'Done'),
            ],
          ),
        ),
      );
      check(_textColor(tester, 'Open'), on: c.bg.canvas, reason: 'tab label');
      check(_textColor(tester, '3'), on: c.brand.soft, reason: 'tab count');
    });

    testWidgets('${gt.name}: selected sidebar item + primary badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          const SizedBox(
            width: 260,
            height: 400,
            child: FormaSidebar(
              sections: [
                FormaSidebarSection(
                  items: [
                    FormaSidebarItem(
                      icon: Icons.home,
                      label: 'Home',
                      selected: true,
                      badge: '7',
                      badgeVariant: FormaSidebarBadgeVariant.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      check(_textColor(tester, 'Home'), on: c.brand.soft, reason: 'sidebar');
      check(
        _iconColor(tester, Icons.home),
        on: c.brand.soft,
        reason: 'sb icon',
      );
      check(_textColor(tester, '7'), on: c.brand.soft, reason: 'sidebar badge');
    });

    testWidgets('${gt.name}: selected pagination page', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaPagination(page: 1, totalPages: 4, onPageChanged: (_) {}),
        ),
      );
      check(_textColor(tester, '1'), on: c.brand.soft, reason: 'pagination');
    });

    testWidgets('${gt.name}: active bottom-nav item', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaBottomNav(
            activeIndex: 0,
            onTap: (_) {},
            items: const [
              FormaNavItem(label: 'Home', icon: Icons.home),
              FormaNavItem(label: 'Star', icon: Icons.star),
            ],
          ),
        ),
      );
      check(
        _textColor(tester, 'Home'),
        on: c.surface.base,
        reason: 'bottomnav',
      );
    });

    testWidgets('${gt.name}: selected select-chip icon', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaSelectChip(
            label: 'Tag',
            selected: true,
            onSelected: (_) {},
            icon: Icons.sell,
          ),
        ),
      );
      // The chip icon sits on brand.subtle (not a declared contract surface),
      // so assert the token read only (its legibility is out of scope here).
      check(_iconColor(tester, Icons.sell), reason: 'select chip');
    });

    testWidgets('${gt.name}: opened select — selected option', (tester) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaSelect<int>(
            value: 1,
            options: const [
              FormaSelectOption<int>(value: 1, label: 'Uno'),
              FormaSelectOption<int>(value: 2, label: 'Dos'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byType(FormaSelect<int>));
      await tester.pumpAndSettle();
      final overlay = find.byWidgetPredicate(
        (w) => w is Material && w.color == c.surface.raised,
      );
      check(
        _textColor(tester, 'Uno', within: overlay),
        on: c.brand.soft,
        reason: 'select option',
      );
      check(_iconColor(tester, Icons.check), on: c.brand.soft, reason: 'check');
    });

    testWidgets('${gt.name}: opened combobox — selected option', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          FormaCombobox<int>(
            value: const FormaSelectOption<int>(value: 1, label: 'Uno'),
            search: (_) async => const [
              FormaSelectOption<int>(value: 1, label: 'Uno'),
              FormaSelectOption<int>(value: 2, label: 'Dos'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byType(FormaCombobox<int>));
      await tester.pumpAndSettle();
      final overlay = find.byWidgetPredicate(
        (w) => w is Material && w.color == c.surface.raised,
      );
      // The selected option ('Uno') is also the highlighted row on open:
      // a text.interactive label on a brand.soft row, plus its check icon.
      check(
        _textColor(tester, 'Uno', within: overlay),
        on: c.brand.soft,
        reason: 'combobox option',
      );
      check(
        _iconColor(tester, Icons.check),
        on: c.brand.soft,
        reason: 'cb check',
      );
    });

    testWidgets('${gt.name}: opened command palette — highlighted icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          gt.data,
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => FormaCommandPalette.show(
                context,
                items: [
                  FormaCommandItem(
                    id: 'a',
                    label: 'Act',
                    icon: Icons.bolt,
                    onSelected: () {},
                  ),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      check(_iconColor(tester, Icons.bolt), on: c.brand.soft, reason: 'cmdpal');
    });

    testWidgets('${gt.name}: filled primary button (onBrand)', (tester) async {
      await tester.pumpWidget(
        _host(gt.data, FormaButton.primary(label: 'Go', onPressed: () {})),
      );
      final ratio = _contrast(_textColor(tester, 'Go'), c.brand.base);
      if (gt.name == 'Gestalar Dark') {
        expect(ratio, lessThan(minContrast)); // documented exception, 2.78:1
      } else {
        expect(ratio, greaterThanOrEqualTo(minContrast), reason: gt.name);
      }
    });
  }
}
