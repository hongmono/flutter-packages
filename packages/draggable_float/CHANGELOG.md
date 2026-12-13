## 0.1.5

* Cancel an in-progress animation when the controller moves the widget immediately, preventing stale positions and callbacks.
* Use Flutter's widgets library at runtime and update the Material example and tests for Flutter 3.50.

## 0.1.4

### Improvements
* Add example/main.dart for pub.dev example tab

## 0.1.3

### Improvements
* Enable GitHub Actions automated publishing

## 0.1.2

### Improvements
* Add Live Demo link and pub.dev badge to README

## 0.1.1

### Bug Fixes
* **LICENSE**: Add proper MIT license (was placeholder)
* **Library directive**: Change `library draggable_float;` to `library;` to fix dangling doc comment warning

### Improvements
* Fix LICENSE copyright holder
* Apply `dart format` to all files

## 0.1.0

### Features
* **snapToEdge**: Animate to nearest horizontal edge when released
* **initialAlignment**: `FloatingAlignment` enum with 9 positions (topLeft through bottomRight)
* **onPositionChanged**: Callback fired after drag ends
* **Smooth animation**: Configurable snap animation duration and curve

### Bug Fixes
* **Null safety**: Fix force cast on `findRenderObject()` with safe `is RenderBox` check
* **Late init**: Change `_floatingWidgetSize` to nullable with proper guards
* **mounted check**: Add `mounted` guard before `setState` calls
* **Drag behavior**: Replace `Draggable` with `GestureDetector` for proper pan handling

### Improvements
* Add comprehensive doc comments to all public API members
* Add 9 unit tests
* Migrate to `flutter-packages` monorepo

## 0.0.1

* Initial release from `flutter_interactions` repository
