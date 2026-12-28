# Yoga for Dart

Compute flexbox layouts with [Yoga](https://www.yogalayout.dev/) 3.2.1 on native
Dart and the web. Build a tree, calculate layout, and read each box relative to
its parent. Your application handles rendering, input, and text measurement.

## Install

Requires Dart 3.13 or later in the 3.x series. Add the Git dependency to
`pubspec.yaml` and run `dart pub get`. For reproducible builds, replace
`main` with a commit SHA.

```yaml
dependencies:
  yoga:
    git:
      url: https://github.com/hippolabs-org/dart-yoga.git
      ref: main
```

- **Native** builds require a C++20 toolchain. Dart's build hook compiles the
  included Yoga sources for the target and packages the library as a code asset.
  Use Xcode Command Line Tools on macOS, Clang or GCC on Linux, or Visual Studio
  with the C++ workload on Windows.
- **Web** builds include the official `yoga-layout` WebAssembly engine and its
  JavaScript loader. The default setup needs no npm install, CDN, or separate
  asset. Both Dart-to-JavaScript and Dart-to-Wasm use this engine.

## Calculate a layout

```dart
import 'package:yoga/yoga.dart';

Future<void> main() async {
  await Yoga.initialize();
  final root = YogaNode()
    ..width = 400
    ..height = 100
    ..flexDirection = .row
    ..gap = 12;
  try {
    final sidebar = YogaNode()..width = 100;
    final content = YogaNode()..flexGrow = 1;
    root.addChildren([sidebar, content]);
    root.calculateLayout();
    print(content.layout); // left 112, top 0, width 288, height 100

    sidebar.width = 120;
    root.calculateLayout();
    print(content.layout.width); // 268
  } finally {
    root.dispose();
  }
}
```

Run the [example](example/yoga.dart) from a checkout with
`dart run example/yoga.dart`.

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

Supply a synchronous callback for leaves whose intrinsic size comes from your
application. For example, a leaf with a preferred width of 80 points can fit
within the available width.

```dart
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
```

Return finite, non-negative content dimensions excluding padding and borders.
An undefined constraint has a NaN size. Measured nodes cannot have children.
Call `leaf.markDirty()` when the external content changes. During a measurement,
avoid mutating nodes, disposing them, or starting another layout. If a callback
throws, `calculateLayout` rethrows the error after the engine returns. Correct
the cause and run layout again before reading the result.

## Web deployment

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
