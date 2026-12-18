
class AppConstants {
  AppConstants._();

  static const String appName = 'Poultry Farm Monitoring System';

  // API endpoints
  static const String poultryEndpoint = '/poultry/';
  static const String poultryLossesEndpoint = '/poultry/losses';

  static const String productionEndpoint = '/production';

  static const String suppliesEndpoint = '/supplies/';
  static const String feedConsumptionEndpoint =
      '/supplies/consumption';

  static const String transactionsEndpoint = '/transactions';

  static const String summaryReportEndpoint = '/reports/summary';
  static const String productionReportEndpoint =
      '/reports/production';
  static const String suppliesReportEndpoint = '/reports/supplies';
  static const String financialReportEndpoint =
      '/reports/financial';
}
