import 'package:test/test.dart';
import 'package:yoga/yoga.dart';

void main() {
  setUpAll(() async {
    await Future.wait<void>([Yoga.initialize(), Yoga.initialize()]);
  });

  late YogaNode root;
  setUp(() => root = YogaNode());
  tearDown(() => root.dispose());

  test('distributes space and recomputes dirty branches', () {
    final fixed = YogaNode()..width = 100;
    final fill = YogaNode()..flexGrow = 1;
    root
      ..flexDirection = .row
      ..gap = 12
      ..addChildren([fixed, fill])
      ..calculateLayout(width: 400, height: 100);
    expect(fill.layout, (left: 112, top: 0, width: 288, height: 100));
    expect(root.isDirty, isFalse);
    expect(root.hasNewLayout, isTrue);
    root.markLayoutSeen();
    expect(root.hasNewLayout, isFalse);
    fixed.width = 120;
    expect(root.isDirty, isTrue);
    root.calculateLayout(width: 400, height: 100);
    expect(fill.layout.width, 268);
    expect(root.hasNewLayout, isTrue);
  });

  test('padding, wrapping, gaps, and percentage sizing', () {
    final first = YogaNode()
      ..widthPercent = 60
      ..height = 20;
    final second = YogaNode()
      ..widthPercent = 50
      ..height = 20;
    root
      ..width = 220
      ..flexDirection = .row
      ..flexWrap = .wrap
      ..setPadding(.horizontal, 10)
      ..setGap(.row, 8)
      ..addChildren([first, second])
      ..calculateLayout();
    expect(first.layout.width, 120);
    expect(second.layout, (left: 10, top: 28, width: 100, height: 20));
    first.setWidthAuto();
    root.calculateLayout();
    expect(second.layout.top, 0);
  });

  test('RTL layout and absolute positioning', () {
    final child = YogaNode()
      ..width = 40
      ..height = 20;
    final overlay = YogaNode()
      ..positionType = .absolute
      ..setPosition(.right, 4)
      ..setPositionPercent(.top, 25)
      ..width = 8
      ..height = 8;
    root
      ..width = 200
      ..height = 100
      ..flexDirection = .row
      ..addChildren([child, overlay])
      ..calculateLayout(direction: .rtl);
    expect(child.layout.left, 160);
    expect(overlay.layout, (left: 188, top: 25, width: 8, height: 8));
  });

  test('leaf measurements are cached until invalidated', () {
    var count = 0;
    var height = 16.0;
    YogaConstraints? last;
    final leaf = YogaNode(
      measure: (constraints) {
        count++;
        last = constraints;
        return (width: 50, height: height);
      },
    );
    root
      ..width = 100
      ..addChild(leaf)
      ..calculateLayout();
    expect(last!.widthMode, YogaMeasureMode.exactly);
    expect(last!.width, 100);
    expect(last!.heightMode, YogaMeasureMode.undefined);
    expect(leaf.layout.height, 16);
    final calls = count;
    root.calculateLayout();
    expect(count, calls);
    height = 32;
    leaf.markDirty();
    root.calculateLayout();
    expect(leaf.layout.height, 32);
    expect(count, greaterThan(calls));
  });

  test('measurement errors return to Dart, and layout can retry', () {
    var fail = true;
    final leaf = YogaNode(
      measure: (_) {
        if (fail) throw FormatException('bad input');
        return (width: 30, height: 10);
      },
    );
    root.addChild(leaf);
    expect(root.calculateLayout, throwsFormatException);
    fail = false;
    root.calculateLayout();
    expect(leaf.layout.width, 30);
  });

  test('prevents reentrant destruction during a measurement', () {
    root.addChild(
      YogaNode(
        measure: (_) {
          root.dispose();
          return (width: 1, height: 1);
        },
      ),
    );
    expect(root.calculateLayout, throwsStateError);
    expect(root.isDisposed, isFalse);
  });

  test('prevents invalid native tree operations', () {
    final child = YogaNode();
    final leaf = YogaNode(measure: (_) => (width: 1, height: 1));
    root
      ..addChild(child)
      ..addChild(leaf);
    expect(() => child.addChild(root), throwsStateError);
    expect(() => root.addChild(child), throwsStateError);
    expect(() => leaf.addChild(root), throwsStateError);
    expect(() => child.removeChild(leaf), throwsStateError);
    expect(() => root.insertChild(root, -1), throwsRangeError);
    expect(root.markDirty, throwsStateError);
    expect(() => root.children.clear(), throwsUnsupportedError);
  });

  test('detach, reparent, and recursively dispose without double free', () {
    final child = YogaNode();
    final leaf = YogaNode();
    root
      ..addChildren([child, leaf])
      ..removeChild(leaf);
    child.addChild(leaf);
    expect(leaf.parent, child);
    root.removeChild(child);
    root.dispose();
    expect(child.isDisposed, isFalse);
    child
      ..calculateLayout()
      ..dispose()
      ..dispose();
    expect(leaf.isDisposed, isTrue);
    expect(() => leaf.layout, throwsStateError);
    expect(() => child.width = 10, throwsStateError);
    expect(child.calculateLayout, throwsStateError);
  });

  test('disposing an attached branch invalidates its parent and frees descendants', () {
    final measured = YogaNode(measure: (_) => (width: 10, height: 20));
    final branch = YogaNode()..addChild(measured);
    final sibling = YogaNode()..height = 30;
    root
      ..addChild(sibling)
      ..insertChild(branch, 0)
      ..calculateLayout();
    expect(sibling.layout.top, 20);
    expect(branch.calculateLayout, throwsStateError);
    branch.dispose();
    expect(measured.isDisposed, isTrue);
    expect(measured.parent, isNull);
    expect(root.children, [sibling]);
    expect(root.isDirty, isTrue);
    expect(() => root.addChild(measured), throwsStateError);
    root.calculateLayout();
    expect(sibling.layout.top, 0);
  });

  test('rejects invalid measurements and retries every failed sibling', () {
    var width = double.nan;
    var height = -1.0;
    final first = YogaNode(measure: (_) => (width: width, height: 12));
    final second = YogaNode(measure: (_) => (width: 20, height: height));
    root
      ..alignItems = .flexStart
      ..addChildren([first, second]);
    expect(root.calculateLayout, throwsArgumentError);
    width = 25;
    height = 13;
    root.calculateLayout();
    expect(first.layout.width, 25);
    expect(second.layout.height, 13);
    expect(root.layout.height, 25);
  });

  test('blocks nested layout and style changes from a measure callback', () {
    var attempted = false;
    final leaf = YogaNode(
      measure: (_) {
        attempted = true;
        expect(root.calculateLayout, throwsStateError);
        expect(() => root.width = 100, throwsStateError);
        return (width: 10, height: 10);
      },
    );
    root
      ..addChild(leaf)
      ..calculateLayout();
    expect(attempted, isTrue);
    expect(root.layout.width, 10);
  });

  test('content box, auto margins, percentage gap and hidden children', () {
    final first = YogaNode()
      ..boxSizing = .contentBox
      ..width = 30
      ..height = 20
      ..setPadding(.horizontal, 4)
      ..setBorder(.all, 1);
    final second = YogaNode()
      ..flexBasisPercent = 25
      ..aspectRatio = 2
      ..setMarginAuto(.left);
    root
      ..width = 200
      ..flexDirection = .row
      ..alignItems = .center
      ..setGapPercent(.column, 10)
      ..addChildren([first, second])
      ..calculateLayout();
    expect(first.layout.width, 40);
    expect(second.layout, (left: 150, top: 0, width: 50, height: 25));
    second.setMargin(.left, 0);
    root.calculateLayout();
    expect(second.layout.left, 60);
    first.display = .none;
    root.calculateLayout();
    expect(first.layout.width, 0);
    expect(second.layout.left, 0);
  });
}
