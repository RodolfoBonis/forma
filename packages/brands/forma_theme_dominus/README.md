# forma_theme_dominus

Dominus brand theme for the [Forma Design System](https://github.com/RodolfoBonis/forma).

A dark theme (wine-red primary with brass accent) that fills the v4 `FormaColors` contract and ships its
type scale. Its font (**Inter**) is bundled with the package (`fonts/Inter.ttf`, SIL OFL) and
resolved offline — nothing is fetched at runtime. Depends only on `forma_foundation`.

```dart
import 'package:forma_theme_dominus/forma_theme_dominus.dart';

MaterialApp(theme: DominusTheme.dark, home: const HomePage());
```

Use it with the `forma_ui` primitives, which read their colors and typography from the active
theme. See the [repository README](https://github.com/RodolfoBonis/forma) for the full architecture.
