# forma_ui

Brand-agnostic UI primitives of the [Forma Design System](https://github.com/RodolfoBonis/forma).

Buttons, inputs, cards, navigation, feedback and overlay components that consume tokens and the
theme contract from `forma_foundation` and icons from `forma_icons`. Components carry no brand
colors and no domain logic — every component reads its colours, typography, shape and density from
the v4 contract on `context.forma` (`context.forma.colors`, `context.forma.typography`,
`context.forma.shape`, `context.forma.density`, `context.forma.components`), so the same component
follows any brand theme.

`forma_ui` re-exports `forma_foundation`, so a single import brings the primitives and the tokens.

```dart
import 'package:forma_ui/forma_ui.dart';

FormaButton.primary(label: 'Confirmar', onPressed: () {});
const FormaBadge(label: 'Ativo', variant: FormaBadgeVariant.primary);
FormaTextField(label: 'Nome', hint: 'Digite seu nome');
```

## Requires a Forma theme

Because every component reads `context.forma`, the app must be wrapped in a **Forma brand theme**
(each registers a `FormaThemeData` in `ThemeData.extensions`):

```dart
MaterialApp(theme: GestalarTheme.light, home: ...);
```

A component rendered under a plain `MaterialApp` / `ThemeData()` — with no Forma theme — throws an
actionable `FlutterError` telling you to wrap the app in a brand theme. This applies to **all**
components, including `FormaAvatar` (which read no theme before v4).

See the [repository README](https://github.com/RodolfoBonis/forma) for the full component list and
architecture.
