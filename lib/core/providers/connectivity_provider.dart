import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

enum AppConnectivity { online, lanOnly, offline }

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, AppConnectivity>((ref) {
  return ConnectivityNotifier();
});

class ConnectivityNotifier extends StateNotifier<AppConnectivity> {
  ConnectivityNotifier() : super(AppConnectivity.offline) {
    _init();
  }

  void _init() {
    Connectivity().onConnectivityChanged.listen((results) {
      if (results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.ethernet)) {
        state = AppConnectivity.online;
      } else {
        state = AppConnectivity.offline;
      }
    });

    // Check initial state
    Connectivity().checkConnectivity().then((results) {
      if (results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.ethernet)) {
        state = AppConnectivity.online;
      }
    });
  }

  void setLanOnly() => state = AppConnectivity.lanOnly;
  void setOnline() => state = AppConnectivity.online;
  void setOffline() => state = AppConnectivity.offline;
}
