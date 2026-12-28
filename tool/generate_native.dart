import 'package:ffigen/ffigen.dart';

Future<void> main() async {
  const functions = {
    'YGNodeNew',
    'YGNodeFree',
    'YGNodeInsertChild',
    'YGNodeRemoveChild',
    'YGNodeCalculateLayout',
    'YGNodeIsDirty',
    'YGNodeMarkDirty',
    'YGNodeSetMeasureFunc',
    'YGNodeGetHasNewLayout',
    'YGNodeSetHasNewLayout',
    'YGNodeLayoutGetWidth',
    'YGNodeLayoutGetHeight',
    'YGNodeLayoutGetLeft',
    'YGNodeLayoutGetTop',
  };
  await FfiGenerator(
    input: Input(
      entryPoints: [Uri.file('third_party/yoga/Yoga.h')],
      compilerOptions: ['-Ithird_party'],
      appendCompilerOptions: true,
      include: (header) => header.path.contains('third_party/yoga/'),
    ),
    output: Output(
      dart: DartOutput(path: Uri.file('lib/src/native/bindings.g.dart')),
      style: const NativeExternalBindings(assetId: 'package:yoga/src/native/bindings.g.dart'),
    ),
    visitors: [
      Visitor(
        // src/abi.cpp verifies the enum widths with the target compiler.
        enumClass: (node) => node.silenceWarning = true,
        typealias: (node) {
          const aliases = {'YGNodeRef', 'YGNodeConstRef', 'YGMeasureFunc', 'YGMeasureFuncFunction'};
          node.isIncluded = aliases.contains(node.originalName) ? .always : .never;
        },
        func: (node) {
          final name = node.originalName;
          node.isIncluded = functions.contains(name) || name.startsWith('YGNodeStyleSet');
        },
      ),
    ],
  ).generate();
}
