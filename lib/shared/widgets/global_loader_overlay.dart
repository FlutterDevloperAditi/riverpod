import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/core/loader_provider.dart';

/// Widget that overlays a global loader whenever the shared loader counter is
/// greater than zero.
class GlobalLoaderOverlay extends ConsumerWidget {
  final Widget child;

  const GlobalLoaderOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(loaderProvider);
    final show = count > 0;

    return Stack(
      children: [
        child,
        if (show)
          Container(
            color: Colors.black45,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}


