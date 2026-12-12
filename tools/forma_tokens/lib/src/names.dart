/// Shared naming rules: how a token's dot path becomes a Dart member name.
library;

/// Joins [segments] into a camelCase identifier.
///
/// The first segment is kept as-is; each subsequent segment has its first
/// character upper-cased. So `[neutral, 50]` → `neutral50`,
/// `[bg, surfaceElevated]` → `bgSurfaceElevated`.
String camelJoin(List<String> segments) {
  final buffer = StringBuffer();
  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i];
    if (segment.isEmpty) continue;
    if (i == 0) {
      buffer.write(segment);
    } else {
      buffer
        ..write(segment[0].toUpperCase())
        ..write(segment.substring(1));
    }
  }
  return buffer.toString();
}

/// The Dart member name for a token [path] under [rootPath].
///
/// Honours a `$extensions` name override when present (keyed
/// `com.forma.dartName`); otherwise applies the [camelJoin] rule to the path
/// segments below the root.
String memberName(String path, {required String rootPath, String? override}) {
  if (override != null) return override;
  final pathSegments = path.split('.');
  final rootSegments = rootPath.split('.');
  final relative = pathSegments.sublist(rootSegments.length);
  return camelJoin(relative);
}

/// The `$extensions` key for a Dart member-name override.
const dartNameExtensionKey = 'com.forma.dartName';
