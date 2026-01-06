import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Service for monitoring network connectivity.
class NetworkService extends GetxService {
  final Connectivity _connectivity = Connectivity();

  /// Observable network status
  final RxBool isConnected = true.obs;

  /// Initialize network monitoring
  Future<NetworkService> init() async {
    // Check initial status
    await _checkConnectivity();

    // Listen for changes
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);

    return this;
  }

  Future<void> _checkConnectivity() async {
    final List<ConnectivityResult> result =
        await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    isConnected.value = !result.contains(ConnectivityResult.none);
  }

  /// Check if currently connected to the internet
  Future<bool> checkConnection() async {
    final List<ConnectivityResult> result =
        await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }
}

/// Custom exception for network errors.
class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Custom exception for API errors.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException: $message (Code: $statusCode)';
}
