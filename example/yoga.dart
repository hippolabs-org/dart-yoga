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
