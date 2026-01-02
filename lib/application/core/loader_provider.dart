import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global loader state represented as a simple reference counter.
///
/// Any async operation can increment the counter when it starts and decrement it
/// when finished. The presentation layer then shows or hides a loading overlay
/// based on whether this counter is greater than zero.
class LoaderNotifier extends StateNotifier<int> {
  LoaderNotifier() : super(0);

  void show() => state++;

  void hide() {
    if (state > 0) {
      state--;
    }
  }
}

final loaderProvider =
    StateNotifierProvider<LoaderNotifier, int>((ref) {
  return LoaderNotifier();
});


