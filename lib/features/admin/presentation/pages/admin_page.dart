import 'package:flutter/material.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

/// Demo route guarded by [AppPermission.adminAccess].
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('Admin'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: AppNavigator.goHome,
        ),
      ),
      body: const Center(
        child: AppText.body('Admin area (requires admin.access)'),
      ),
    );
  }
}
