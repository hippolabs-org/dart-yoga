#include <yoga/Yoga.h>

// The generated Dart bindings pass Yoga enums as 32-bit integers.
// Fail the build on targets using a different ABI (e.g. -fshort-enums).
static_assert(sizeof(YGAlign) == 4);
static_assert(sizeof(YGBoxSizing) == 4);
static_assert(sizeof(YGDirection) == 4);
static_assert(sizeof(YGDisplay) == 4);
static_assert(sizeof(YGEdge) == 4);
static_assert(sizeof(YGFlexDirection) == 4);
static_assert(sizeof(YGGutter) == 4);
static_assert(sizeof(YGJustify) == 4);
static_assert(sizeof(YGMeasureMode) == 4);
static_assert(sizeof(YGOverflow) == 4);
static_assert(sizeof(YGPositionType) == 4);
static_assert(sizeof(YGWrap) == 4);
