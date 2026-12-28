import 'dart:js_interop';

import '../types.dart';
import 'module.g.dart';

_Engine? _engine;
Future<void>? _pending;

Future<void> initialize(String? moduleUrl) => _pending ??= _load(moduleUrl);

Future<void> _load(String? moduleUrl) async {
  try {
    final module = await importModule((moduleUrl ?? bundledModule).toJS).toDart;
    _engine = await _Module(module).loadYoga().toDart;
  } catch (_) {
    _pending = null;
    rethrow;
  }
}

extension type _Module(JSObject _) implements JSObject {
  external JSPromise<_Engine> loadYoga();
}

extension type _Engine(JSObject _) implements JSObject {
  @JS('Node')
  external _Factory get node;
}

extension type _Factory(JSObject _) implements JSObject {
  external Node create();
}

extension type _Size._(JSObject _) implements JSObject {
  external factory _Size({required double width, required double height});
}

extension type _Layout(JSObject _) implements JSObject {
  external double get left;
  external double get top;
  external double get width;
  external double get height;
}

extension type Node._(JSObject _) implements JSObject {
  factory Node() {
    final engine = _engine;
    if (engine == null) throw StateError('Await Yoga.initialize() before creating a node on web');
    return engine.node.create();
  }

  external void setMeasureFunc(JSFunction callback);
  void setMeasure(YogaMeasure measure) {
    setMeasureFunc(
      ((double width, int widthMode, double height, int heightMode) {
        final result = measure((
          width: width,
          widthMode: YogaMeasureMode.values[widthMode],
          height: height,
          heightMode: YogaMeasureMode.values[heightMode],
        ));
        return _Size(width: result.width, height: result.height);
      }).toJS,
    );
  }

  external void insertChild(Node child, int index);
  external void removeChild(Node child);
  external void calculateLayout(double width, double height, int direction);
  @JS('getComputedLayout')
  external _Layout _getComputedLayout();
  YogaLayout get layout {
    final box = _getComputedLayout();
    return (left: box.left, top: box.top, width: box.width, height: box.height);
  }

  external bool isDirty();
  external bool hasNewLayout();
  external void markLayoutSeen();
  external void markDirty();

  external void setWidth(double value);
  external void setWidthPercent(double value);
  external void setWidthAuto();
  external void setHeight(double value);
  external void setHeightPercent(double value);
  external void setHeightAuto();
  external void setFlexBasis(double value);
  external void setFlexBasisPercent(double value);
  external void setFlexBasisAuto();
  external void setMinWidth(double value);
  external void setMinWidthPercent(double value);
  external void setMinHeight(double value);
  external void setMinHeightPercent(double value);
  external void setMaxWidth(double value);
  external void setMaxWidthPercent(double value);
  external void setMaxHeight(double value);
  external void setMaxHeightPercent(double value);
  external void setFlexGrow(double value);
  external void setFlexShrink(double value);
  external void setAspectRatio(double value);
  external void setFlex(double value);
  external void setFlexDirection(int value);
  external void setFlexWrap(int value);
  external void setAlignItems(int value);
  external void setAlignSelf(int value);
  external void setAlignContent(int value);
  external void setJustifyContent(int value);
  external void setPositionType(int value);
  external void setDirection(int value);
  external void setDisplay(int value);
  external void setOverflow(int value);
  external void setBoxSizing(int value);
  external void setMargin(int edge, double value);
  external void setMarginPercent(int edge, double value);
  external void setMarginAuto(int edge);
  external void setPadding(int edge, double value);
  external void setPaddingPercent(int edge, double value);
  external void setPosition(int edge, double value);
  external void setPositionPercent(int edge, double value);
  external void setPositionAuto(int edge);
  external void setBorder(int edge, double value);
  external void setGap(int edge, double value);
  external void setGapPercent(int edge, double value);

  external void free();
}
