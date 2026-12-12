import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

ColorValue _c(int r, int g, int b) => ColorValue(
  red: r,
  green: g,
  blue: b,
  alpha: 0xFF,
  components: <double>[r / 255, g / 255, b / 255],
  alphaComponent: 1,
);

void main() {
  group('contrastRatio', () {
    test('black on white is 21:1', () {
      expect(contrastRatio(_c(0, 0, 0), _c(255, 255, 255)), closeTo(21, 1e-9));
    });

    test('is order-independent', () {
      expect(contrastRatio(_c(255, 255, 255), _c(0, 0, 0)), closeTo(21, 1e-9));
    });

    test('a colour on itself is 1:1', () {
      expect(contrastRatio(_c(123, 45, 67), _c(123, 45, 67)), closeTo(1, 1e-9));
    });

    test('a known mid-grey pair matches the WCAG formula', () {
      // #767676 on white is the canonical 4.54:1 AA threshold grey.
      expect(
        roundRatio(contrastRatio(_c(0x76, 0x76, 0x76), _c(255, 255, 255))),
        closeTo(4.54, 0.02),
      );
    });
  });
}
