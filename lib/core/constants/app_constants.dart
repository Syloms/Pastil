class AppConstants {
  AppConstants._();

  static const String appName = 'Pastil POS';
  static const int lanServerPort = 8080;
  static const String lanServiceType = '_pastilpos._tcp';
  static const String lanServiceName = 'PastilPOS';

  static const int pinLength = 4;
  static const int syncIntervalSeconds = 30;

  static const int orderWarningMinutes = 5;
  static const int orderCriticalMinutes = 10;
}
