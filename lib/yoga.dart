/// Flexbox layout using Yoga on the Dart VM and web.
library;

import 'dart:collection';

import 'src/native/backend.dart' if (dart.library.js_interop) 'src/web/backend.dart' as backend;
import 'src/types.dart';

export 'src/types.dart';

/// Initializes the layout engine for the current isolate.
abstract final class Yoga {
  /// Loads the bundled engine once. On web, [moduleUrl] can point to a
  /// self-hosted ES module exposing `loadYoga` from `yoga-layout/load`.
  /// Concurrent calls share the first load. Native builds ignore [moduleUrl].
  static Future<void> initialize({String? moduleUrl}) => backend.initialize(moduleUrl);
}

/// A persistent Yoga node. The parent owns attached children.
/// Call [dispose] on the root when the tree is no longer needed.
final class YogaNode {
  /// Measured leaves may not have children. Call [markDirty] when their
  /// external content changes. Measurements must be synchronous and read-only.
  YogaNode({YogaMeasure? measure}) : _measure = measure {
    if (measure != null) _handle.setMeasure(_measureSafely);
  }

  final backend.Node _handle = backend.Node();
  YogaMeasure? _measure;
  final List<YogaNode> _children = [];
  YogaNode? _parent;
  bool _disposed = false;

  // Yoga calls into Dart synchronously. Never unwind through the native stack
  // or mutate a tree while the engine is traversing it.
  static bool _layingOut = false;
  static (Object, StackTrace)? _failure;
  static final Set<YogaNode> _failedLeaves = {};

  YogaSize _measureSafely(YogaConstraints constraints) {
    try {
      final result = _measure!(constraints);
      if (!result.width.isFinite ||
          !result.height.isFinite ||
          result.width < 0 ||
          result.height < 0) {
        throw ArgumentError.value(result, 'size', 'Expected finite, non-negative dimensions');
      }
      return result;
    } catch (error, stack) {
      _failure ??= (error, stack);
      _failedLeaves.add(this);
      return (width: 0, height: 0);
    }
  }

  backend.Node get _live {
    if (_disposed) throw StateError('YogaNode has been disposed');
    return _handle;
  }

  backend.Node get _mutable {
    if (_layingOut) throw StateError('Cannot change nodes or start another layout during layout');
    return _live;
  }

  /// Whether this node has released its engine resources.
  bool get isDisposed => _disposed;

  /// The current owner, or null for a detached or disposed node.
  YogaNode? get parent => _parent;

  /// A read-only view that follows changes to this node's child list.
  List<YogaNode> get children => UnmodifiableListView<YogaNode>(_children);

  /// Appends a detached [child] and takes ownership of it.
  void addChild(YogaNode child) => insertChild(child, _children.length);

  /// Appends children in order. If an insertion fails, earlier children stay attached.
  void addChildren(Iterable<YogaNode> children) {
    for (final child in children) {
      addChild(child);
    }
  }

  /// Takes ownership of [child] at [index]. Detach it from its previous parent first.
  void insertChild(YogaNode child, int index) {
    RangeError.checkValueInInterval(index, 0, _children.length, 'index');
    if (_measure != null) throw StateError('Measured nodes must be leaves');
    if (child._parent != null) throw StateError('Detach the child from its parent first');
    for (YogaNode? n = this; n != null; n = n._parent) {
      if (identical(n, child)) throw StateError('A Yoga tree cannot contain cycles');
    }
    _mutable.insertChild(child._live, index);
    _children.insert(index, child);
    child._parent = this;
  }

  /// Transfers ownership back to the caller without freeing [child].
  void removeChild(YogaNode child) {
    if (child._parent != this) throw StateError('Not a child of this node');
    _mutable.removeChild(child._live);
    _children.remove(child);
    child._parent = null;
  }

  /// Computes layout from the root. Omit a dimension for unconstrained space.
  void calculateLayout({double? width, double? height, YogaDirection direction = .ltr}) {
    if (_parent != null) throw StateError('Calculate layout from the root of the tree');
    final node = _mutable;
    _layingOut = true;
    try {
      node.calculateLayout(width ?? double.nan, height ?? double.nan, direction.index);
    } finally {
      _layingOut = false;
      final failure = _failure;
      _failure = null;
      if (failure != null) {
        // Do not cache a fallback measurement as a successful result.
        for (final leaf in _failedLeaves) {
          leaf.markDirty();
        }
        _failedLeaves.clear();
        Error.throwWithStackTrace(failure.$1, failure.$2);
      }
    }
  }

  /// The last computed box. Read after a successful [calculateLayout].
  YogaLayout get layout => _live.layout;

  /// Whether the node or a descendant needs layout.
  bool get isDirty => _live.isDirty();

  /// Whether layout results in this subtree might have changed.
  bool get hasNewLayout => _live.hasNewLayout();

  /// Clears [hasNewLayout] on this node only.
  void markLayoutSeen() => _mutable.markLayoutSeen();

  /// Invalidates the cached size of a measured leaf. Style and tree changes
  /// invalidate layout automatically.
  void markDirty() {
    if (_measure == null) throw StateError('Only measured leaves can be marked dirty manually');
    _mutable.markDirty();
  }

  set width(double value) => _mutable.setWidth(value);
  set widthPercent(double value) => _mutable.setWidthPercent(value);
  void setWidthAuto() => _mutable.setWidthAuto();
  set height(double value) => _mutable.setHeight(value);
  set heightPercent(double value) => _mutable.setHeightPercent(value);
  void setHeightAuto() => _mutable.setHeightAuto();
  set flexBasis(double value) => _mutable.setFlexBasis(value);
  set flexBasisPercent(double value) => _mutable.setFlexBasisPercent(value);
  void setFlexBasisAuto() => _mutable.setFlexBasisAuto();
  set minWidth(double value) => _mutable.setMinWidth(value);
  set minWidthPercent(double value) => _mutable.setMinWidthPercent(value);
  set minHeight(double value) => _mutable.setMinHeight(value);
  set minHeightPercent(double value) => _mutable.setMinHeightPercent(value);
  set maxWidth(double value) => _mutable.setMaxWidth(value);
  set maxWidthPercent(double value) => _mutable.setMaxWidthPercent(value);
  set maxHeight(double value) => _mutable.setMaxHeight(value);
  set maxHeightPercent(double value) => _mutable.setMaxHeightPercent(value);
  set flexGrow(double value) => _mutable.setFlexGrow(value);
  set flexShrink(double value) => _mutable.setFlexShrink(value);
  set aspectRatio(double value) => _mutable.setAspectRatio(value);
  set flex(double value) => _mutable.setFlex(value);
  set flexDirection(YogaFlexDirection value) => _mutable.setFlexDirection(value.index);
  set flexWrap(YogaWrap value) => _mutable.setFlexWrap(value.index);
  set alignItems(YogaAlign value) => _mutable.setAlignItems(value.index);
  set alignSelf(YogaAlign value) => _mutable.setAlignSelf(value.index);
  set alignContent(YogaAlign value) => _mutable.setAlignContent(value.index);
  set justifyContent(YogaJustify value) => _mutable.setJustifyContent(value.index);
  set positionType(YogaPositionType value) => _mutable.setPositionType(value.index);
  set direction(YogaDirection value) => _mutable.setDirection(value.index);
  set display(YogaDisplay value) => _mutable.setDisplay(value.index);
  set overflow(YogaOverflow value) => _mutable.setOverflow(value.index);
  set boxSizing(YogaBoxSizing value) => _mutable.setBoxSizing(value.index);
  void setMargin(YogaEdge edge, double value) => _mutable.setMargin(edge.index, value);
  void setMarginPercent(YogaEdge edge, double value) =>
      _mutable.setMarginPercent(edge.index, value);
  void setMarginAuto(YogaEdge edge) => _mutable.setMarginAuto(edge.index);
  void setPadding(YogaEdge edge, double value) => _mutable.setPadding(edge.index, value);
  void setPaddingPercent(YogaEdge edge, double value) =>
      _mutable.setPaddingPercent(edge.index, value);
  void setPosition(YogaEdge edge, double value) => _mutable.setPosition(edge.index, value);
  void setPositionPercent(YogaEdge edge, double value) =>
      _mutable.setPositionPercent(edge.index, value);
  void setPositionAuto(YogaEdge edge) => _mutable.setPositionAuto(edge.index);
  void setBorder(YogaEdge edge, double value) => _mutable.setBorder(edge.index, value);
  set gap(double value) => setGap(.all, value);
  void setGap(YogaGutter edge, double value) => _mutable.setGap(edge.index, value);
  void setGapPercent(YogaGutter edge, double value) => _mutable.setGapPercent(edge.index, value);

  /// Detaches and releases this node and its descendants. Safe to repeat.
  void dispose() {
    if (_disposed) return;
    final node = _mutable;
    _parent?.removeChild(this);
    while (_children.isNotEmpty) {
      _children.last.dispose();
    }
    node.free();
    _measure = null;
    _disposed = true;
  }
}
