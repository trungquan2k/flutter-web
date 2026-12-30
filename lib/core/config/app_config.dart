import 'package:personal_ideal_web/core/config/flavor_config.dart';

class AppConfig {
  AppConfig._();

  static String get appName => FlavorConfig.instance.appName;
  static const String appVersion = '1.0.0';

  static String get apiBaseUrl => FlavorConfig.instance.apiBaseUrl;
  static String get appLinkHost => FlavorConfig.instance.appLinkHost;
  static String get defaultSocketUrl => FlavorConfig.instance.socketUrl;

  /// Browser cookie name used for the fake web session.
  static const String sessionCookieName = 'pi_web_session';
  static const int sessionMaxAgeSeconds = 60 * 60 * 24; // 24h
}
