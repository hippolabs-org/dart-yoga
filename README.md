# Yoga for Dart

Calculate flexbox layouts in Dart with [Yoga](https://www.yogalayout.dev/) 3.2.1.
Describe a tree of boxes, give it the available space, and read each box's
position and size. The same Dart API works on the VM and in browsers. Your
application handles drawing, input, and text measurement.

## Install

With Dart 3.13 or later in the 3.x series, run this in your project directory.

```sh
dart pub add yoga
```

[pub.dev](https://pub.dev/packages/yoga) supplies the engine sources and web
bundle. Native builds need a C++20 compiler. See [Build requirements](#build-requirements)
for platform details.

## Lay out a row

Give the sidebar 100 points and leave a 12-point gap. With `flexGrow = 1`,
the content takes all the remaining width. When the row shrinks, the same
nodes calculate a new layout.

```dart
import 'package:yoga/yoga.dart';

Future<void> main() async {
  await Yoga.initialize();

  // A fixed-width sidebar, a 12-point gap, and a flexible content area.
  final root = YogaNode()
    ..flexDirection = .row
    ..gap = 12;
  try {
    final sidebar = YogaNode()..width = 100;
    final content = YogaNode()..flexGrow = 1;
    root.addChildren([sidebar, content]);

    // Reuse the same nodes as the available width changes.
    for (final width in [400.0, 320.0]) {
      root.calculateLayout(width: width, height: 100);
      final box = content.layout;
      print('Row $width: content starts at ${box.left} and is ${box.width} wide.');
    }
  } finally {
    // The root owns both children and releases them here.
    root.dispose();
  }
}
```

The example prints these two lines.

```text
Row 400.0: content starts at 112.0 and is 288.0 wide.
Row 320.0: content starts at 112.0 and is 208.0 wide.
```

To try it in your project, save the code as `bin/layout.dart` and run
`dart run bin/layout.dart`. The [runnable example](example/yoga.dart) is also
available in the repository.

## Working with trees

- Await `Yoga.initialize()` before constructing nodes on the web. It is safe to
  call multiple times and does nothing on native targets.
- A parent owns its attached children. Use `removeChild` to detach a subtree
  before moving it. Call `dispose()` on each root when finished. This also frees
  its descendants and measurement callbacks. Disposing an attached node detaches
  it first. Repeated disposal is safe.
- Set lengths in points and percentages on a 0–100 scale. Yoga defaults to a
  column and border-box sizing. Use `flexDirection = .row` for a horizontal
  container. Set `direction: .rtl` on `calculateLayout` for right-to-left layout.
- Call `calculateLayout()` on the root after changes. Optional `width` and
  `height` provide available space. Omit an axis to leave it unconstrained.
  Each `layout` is a snapshot with `left`, `top`, `width`, and `height`.
- Style and tree changes automatically invalidate layout. Use `isDirty` to
  check for pending changes. After layout, `hasNewLayout` indicates that a
  subtree may have changed. Call `markLayoutSeen()` on each node you process.

### Measure content

Use a synchronous measure callback for content whose dimensions come from your
application. This leaf prefers 80 points but fits into a narrower container.
Run this snippet after `await Yoga.initialize()`.

```dart
final row = YogaNode()..flexDirection = .row;
try {
  final leaf = YogaNode(
    measure: (constraints) {
      final width = switch (constraints.widthMode) {
        .undefined => 80.0,
        .exactly => constraints.width,
        .atMost => constraints.width.clamp(0.0, 80.0).toDouble(),
      };
      return (width: width, height: 16.0);
    },
  );
  row.addChild(leaf);
  row.calculateLayout(width: 60);
  print(leaf.layout.width); // 60.0
} finally {
  row.dispose();
}
```

Return finite, non-negative content dimensions excluding padding and borders.
An undefined constraint has a NaN size. Measured nodes cannot have children.
Call `leaf.markDirty()` when the external content changes. During a measurement,
avoid mutating nodes, disposing them, or starting another layout. If a callback
throws, `calculateLayout` rethrows the error after the engine returns. Correct
the cause and run layout again before reading the result.

## Build requirements

**Native.** Dart's build hook compiles the vendored Yoga sources and bundles
the library as a code asset. Install Xcode Command Line Tools on macOS, Clang
or GCC on Linux, or Visual Studio with the C++ workload on Windows.

**Web.** Both JavaScript and Wasm builds use the bundled `yoga-layout`
WebAssembly engine. The default setup needs no npm install, CDN, or separate
asset. Await `Yoga.initialize()` before creating nodes.

[CI](https://github.com/hippolabs-org/dart-yoga/actions/workflows/ci.yml)
tests macOS, Linux, Windows, and Chrome with both Dart web compilers.
Android and iOS have not been verified.

### Self-host the web module

The bundled loader uses a dynamic `data:` module import. If your content security
policy blocks that import, serve a trusted, bundled ES module exporting
`loadYoga` from `yoga-layout/load` 3.2.1 and pass its URL on the first call.

```dart
await Yoga.initialize(moduleUrl: '/assets/yoga.mjs');
```

The browser must allow WebAssembly compilation. The self-hosted module can be
generated with `tool/generate_web.sh build/yoga.mjs` after creating `build/`.

## Development

Generated files are committed. Regenerate the native bindings with libclang
installed and the web module with Bash, Node.js, and npm. The web generator
installs locked dependencies in a temporary directory.

```sh
dart pub get
dart run tool/generate_native.dart
tool/generate_web.sh
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test -p vm
dart test -p chrome -c dart2js
dart test -p chrome -c dart2wasm
dart pub publish --dry-run
```

The [build hook](hook/build.dart) uses the vendored sources directly. It does
not download native binaries. The [upstream release](https://github.com/react/yoga/releases/tag/v3.2.1)
provides source archives. See [third-party notices](THIRD_PARTY_NOTICES.md)
for the exact source revision and npm archive.

## License

The Dart bindings are available under the [MIT license](LICENSE).
Yoga is covered by its [upstream MIT license](third_party/LICENSE).
