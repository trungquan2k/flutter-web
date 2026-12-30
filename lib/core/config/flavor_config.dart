import 'package:flutter/material.dart';
import 'package:personal_ideal_web/gen/colors.gen.dart';

enum AppFlavor {
  dev,
  stg,
  prod;

  static AppFlavor fromString(String value) {
    return switch (value.toLowerCase().trim()) {
      'prod' || 'production' => AppFlavor.prod,
      'stg' || 'staging' => AppFlavor.stg,
      _ => AppFlavor.dev,
    };
  }
}

class FlavorConfig {
  const FlavorConfig._({
    required this.flavor,
    required this.name,
    required this.appName,
    required this.apiBaseUrl,
    required this.socketUrl,
    required this.appLinkHost,
    required this.showFlavorBanner,
    required this.bannerColor,
  });

  final AppFlavor flavor;
  final String name;
  final String appName;
  final String apiBaseUrl;
  final String socketUrl;
  final String appLinkHost;
  final bool showFlavorBanner;
  final Color bannerColor;

  static FlavorConfig? _instance;

  /// Returns active flavor configuration (defaults safely to `dev` in tests).
  static FlavorConfig get instance => _instance ?? _buildConfig(AppFlavor.dev);

  static void initialize(AppFlavor flavor) {
    _instance = _buildConfig(flavor);
  }

  static FlavorConfig _buildConfig(AppFlavor flavor) {
    return switch (flavor) {
      AppFlavor.dev => const FlavorConfig._(
          flavor: AppFlavor.dev,
          name: 'DEV',
          appName: 'Personal Ideal Dev',
          apiBaseUrl: 'https://api-dev.personalideal.sparkminds.net',
          socketUrl: 'https://socket-dev.personalideal.sparkminds.net',
          appLinkHost: 'dev.personalideal.sparkminds.net',
          showFlavorBanner: true,
          bannerColor: ColorName.flavorDev,
        ),
      AppFlavor.stg => const FlavorConfig._(
          flavor: AppFlavor.stg,
          name: 'STG',
          appName: 'Personal Ideal Stg',
          apiBaseUrl: 'https://api-stg.personalideal.sparkminds.net',
          socketUrl: 'https://socket-stg.personalideal.sparkminds.net',
          appLinkHost: 'stg.personalideal.sparkminds.net',
          showFlavorBanner: true,
          bannerColor: ColorName.flavorStg,
        ),
      AppFlavor.prod => const FlavorConfig._(
          flavor: AppFlavor.prod,
          name: 'PROD',
          appName: 'Personal Ideal',
          apiBaseUrl: 'https://api.personalideal.sparkminds.net',
          socketUrl: 'https://socket.personalideal.sparkminds.net',
          appLinkHost: 'personalideal.sparkminds.net',
          showFlavorBanner: false,
          bannerColor: ColorName.flavorProd,
        ),
    };
  }
}
