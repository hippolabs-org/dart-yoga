# Third-party notices

## Yoga 3.2.1

Copyright (c) Facebook, Inc. and its affiliates. Source headers also credit
Meta Platforms, Inc. and affiliates. Distributed under the [MIT license](third_party/LICENSE).

- [Upstream source](https://github.com/react/yoga/tree/042f5013152eb81c1552dec945b88f7b95ca350f/yoga)
  is vendored unchanged in `third_party/yoga/`. The upstream license is
  reproduced in `third_party/LICENSE`.
- `lib/src/native/bindings.g.dart` is generated from those C headers.
- `lib/src/web/module.g.dart` embeds a minified bundle of the JavaScript loader
  and WebAssembly engine from the official
  [yoga-layout 3.2.1 npm distribution](https://registry.npmjs.org/yoga-layout/-/yoga-layout-3.2.1.tgz).
  The npm archive integrity is recorded in `tool/web/package-lock.json`.

Keep the upstream copyright and license with redistributions of the engine.
