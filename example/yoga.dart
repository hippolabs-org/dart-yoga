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
