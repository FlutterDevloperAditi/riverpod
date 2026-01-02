import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents a high-level network status used by the UI and other providers.
enum NetworkStatus {
  online,
  offline,
}

/// Listens to connectivity changes from the platform and exposes a simplified
/// [NetworkStatus] that can be consumed from the rest of the application.
class NetworkStatusNotifier extends StateNotifier<NetworkStatus> {
  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  NetworkStatusNotifier() : super(NetworkStatus.online) {
    _subscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any(
        (r) => r == ConnectivityResult.mobile ||
            r == ConnectivityResult.wifi ||
            r == ConnectivityResult.ethernet,
      );
      state = hasConnection ? NetworkStatus.online : NetworkStatus.offline;
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final networkStatusProvider =
    StateNotifierProvider<NetworkStatusNotifier, NetworkStatus>(
  (ref) => NetworkStatusNotifier(),
);


