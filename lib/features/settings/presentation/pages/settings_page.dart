import 'package:flutter/material.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: AppNavigator.goHome,
        ),
      ),
      body: const Center(
        child: AppText.body('Settings (requires settings.view)'),
      ),
    );
  }
}
