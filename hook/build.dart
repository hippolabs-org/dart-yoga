import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

Future<void> main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets) return;
  final os = input.config.code.targetOS;
  final yoga = Directory.fromUri(input.packageRoot.resolve('third_party/yoga/'));
  final sources =
      yoga
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.cpp'))
          .map((file) => file.path)
          .toList()
        ..sort();
  await CBuilder.library(
    name: 'dart_yoga',
    assetName: 'src/native/bindings.g.dart',
    language: .cpp,
    std: 'c++20',
    sources: ['src/abi.cpp', ...sources],
    flags: [if (os == OS.windows) '/EHsc' else '-fvisibility=hidden'],
    includes: ['third_party'],
    defines: {if (os == OS.windows) '_WINDLL': null},
    libraries: [if (os == OS.android) 'log'],
  ).run(input: input, output: output);
});
