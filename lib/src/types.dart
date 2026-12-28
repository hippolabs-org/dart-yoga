// Values follow Yoga's YGEnums.h, shared by the C and WebAssembly bindings.
enum YogaDirection { inherit, ltr, rtl }

enum YogaFlexDirection { column, columnReverse, row, rowReverse }

enum YogaWrap { noWrap, wrap, wrapReverse }

enum YogaAlign {
  auto,
  flexStart,
  center,
  flexEnd,
  stretch,
  baseline,
  spaceBetween,
  spaceAround,
  spaceEvenly,
}

enum YogaJustify { flexStart, center, flexEnd, spaceBetween, spaceAround, spaceEvenly }

enum YogaEdge { left, top, right, bottom, start, end, horizontal, vertical, all }

enum YogaGutter { column, row, all }

enum YogaDisplay { flex, none, contents }

enum YogaPositionType { staticPosition, relative, absolute }

enum YogaOverflow { visible, hidden, scroll }

enum YogaBoxSizing { borderBox, contentBox }

enum YogaMeasureMode { undefined, exactly, atMost }

/// A snapshot in logical points, relative to the parent.
typedef YogaLayout = ({double left, double top, double width, double height});
typedef YogaSize = ({double width, double height});

/// An unconstrained axis has mode [YogaMeasureMode.undefined] and a NaN size.
typedef YogaConstraints = ({
  double width,
  YogaMeasureMode widthMode,
  double height,
  YogaMeasureMode heightMode,
});

/// Returns the leaf's content size without borders or padding.
typedef YogaMeasure = YogaSize Function(YogaConstraints constraints);
