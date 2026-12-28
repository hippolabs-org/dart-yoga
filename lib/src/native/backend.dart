import 'dart:ffi';

import '../types.dart';
import 'bindings.g.dart';

Future<void> initialize(String? moduleUrl) async {}

final class Node {
  final YGNodeRef _node = YGNodeNew();
  NativeCallable<YGMeasureFuncFunction>? _callback;

  void setMeasure(YogaMeasure measure) {
    final callback = NativeCallable<YGMeasureFuncFunction>.isolateLocal((
      YGNodeConstRef node,
      double width,
      int widthMode,
      double height,
      int heightMode,
    ) {
      final size = measure((
        width: width,
        widthMode: YogaMeasureMode.values[widthMode],
        height: height,
        heightMode: YogaMeasureMode.values[heightMode],
      ));
      return Struct.create<YGSize>()
        ..width = size.width
        ..height = size.height;
    })..keepIsolateAlive = false;
    _callback = callback;
    YGNodeSetMeasureFunc(_node, callback.nativeFunction);
  }

  void insertChild(Node child, int index) => YGNodeInsertChild(_node, child._node, index);
  void removeChild(Node child) => YGNodeRemoveChild(_node, child._node);
  void calculateLayout(double width, double height, int direction) =>
      YGNodeCalculateLayout(_node, width, height, YGDirection.fromValue(direction));

  YogaLayout get layout => (
    left: YGNodeLayoutGetLeft(_node),
    top: YGNodeLayoutGetTop(_node),
    width: YGNodeLayoutGetWidth(_node),
    height: YGNodeLayoutGetHeight(_node),
  );
  bool isDirty() => YGNodeIsDirty(_node);
  bool hasNewLayout() => YGNodeGetHasNewLayout(_node);
  void markLayoutSeen() => YGNodeSetHasNewLayout(_node, false);
  void markDirty() => YGNodeMarkDirty(_node);

  void setWidth(double value) => YGNodeStyleSetWidth(_node, value);
  void setWidthPercent(double value) => YGNodeStyleSetWidthPercent(_node, value);
  void setWidthAuto() => YGNodeStyleSetWidthAuto(_node);
  void setHeight(double value) => YGNodeStyleSetHeight(_node, value);
  void setHeightPercent(double value) => YGNodeStyleSetHeightPercent(_node, value);
  void setHeightAuto() => YGNodeStyleSetHeightAuto(_node);
  void setFlexBasis(double value) => YGNodeStyleSetFlexBasis(_node, value);
  void setFlexBasisPercent(double value) => YGNodeStyleSetFlexBasisPercent(_node, value);
  void setFlexBasisAuto() => YGNodeStyleSetFlexBasisAuto(_node);
  void setMinWidth(double value) => YGNodeStyleSetMinWidth(_node, value);
  void setMinWidthPercent(double value) => YGNodeStyleSetMinWidthPercent(_node, value);
  void setMinHeight(double value) => YGNodeStyleSetMinHeight(_node, value);
  void setMinHeightPercent(double value) => YGNodeStyleSetMinHeightPercent(_node, value);
  void setMaxWidth(double value) => YGNodeStyleSetMaxWidth(_node, value);
  void setMaxWidthPercent(double value) => YGNodeStyleSetMaxWidthPercent(_node, value);
  void setMaxHeight(double value) => YGNodeStyleSetMaxHeight(_node, value);
  void setMaxHeightPercent(double value) => YGNodeStyleSetMaxHeightPercent(_node, value);
  void setFlexGrow(double value) => YGNodeStyleSetFlexGrow(_node, value);
  void setFlexShrink(double value) => YGNodeStyleSetFlexShrink(_node, value);
  void setAspectRatio(double value) => YGNodeStyleSetAspectRatio(_node, value);
  void setFlex(double value) => YGNodeStyleSetFlex(_node, value);
  void setFlexDirection(int value) =>
      YGNodeStyleSetFlexDirection(_node, YGFlexDirection.fromValue(value));
  void setFlexWrap(int value) => YGNodeStyleSetFlexWrap(_node, YGWrap.fromValue(value));
  void setAlignItems(int value) => YGNodeStyleSetAlignItems(_node, YGAlign.fromValue(value));
  void setAlignSelf(int value) => YGNodeStyleSetAlignSelf(_node, YGAlign.fromValue(value));
  void setAlignContent(int value) => YGNodeStyleSetAlignContent(_node, YGAlign.fromValue(value));
  void setJustifyContent(int value) =>
      YGNodeStyleSetJustifyContent(_node, YGJustify.fromValue(value));
  void setPositionType(int value) =>
      YGNodeStyleSetPositionType(_node, YGPositionType.fromValue(value));
  void setDirection(int value) => YGNodeStyleSetDirection(_node, YGDirection.fromValue(value));
  void setDisplay(int value) => YGNodeStyleSetDisplay(_node, YGDisplay.fromValue(value));
  void setOverflow(int value) => YGNodeStyleSetOverflow(_node, YGOverflow.fromValue(value));
  void setBoxSizing(int value) => YGNodeStyleSetBoxSizing(_node, YGBoxSizing.fromValue(value));
  void setMargin(int edge, double value) =>
      YGNodeStyleSetMargin(_node, YGEdge.fromValue(edge), value);
  void setMarginPercent(int edge, double value) =>
      YGNodeStyleSetMarginPercent(_node, YGEdge.fromValue(edge), value);
  void setMarginAuto(int edge) => YGNodeStyleSetMarginAuto(_node, YGEdge.fromValue(edge));
  void setPadding(int edge, double value) =>
      YGNodeStyleSetPadding(_node, YGEdge.fromValue(edge), value);
  void setPaddingPercent(int edge, double value) =>
      YGNodeStyleSetPaddingPercent(_node, YGEdge.fromValue(edge), value);
  void setPosition(int edge, double value) =>
      YGNodeStyleSetPosition(_node, YGEdge.fromValue(edge), value);
  void setPositionPercent(int edge, double value) =>
      YGNodeStyleSetPositionPercent(_node, YGEdge.fromValue(edge), value);
  void setPositionAuto(int edge) => YGNodeStyleSetPositionAuto(_node, YGEdge.fromValue(edge));
  void setBorder(int edge, double value) =>
      YGNodeStyleSetBorder(_node, YGEdge.fromValue(edge), value);
  void setGap(int edge, double value) => YGNodeStyleSetGap(_node, YGGutter.fromValue(edge), value);
  void setGapPercent(int edge, double value) =>
      YGNodeStyleSetGapPercent(_node, YGGutter.fromValue(edge), value);

  void free() {
    YGNodeFree(_node);
    _callback?.close();
    _callback = null;
  }
}
