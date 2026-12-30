import 'package:flutter/foundation.dart';

/// Central catalog of widget [Key]s — khai báo hết ở đây cho dễ tìm / dễ viết.
///
/// Usage:
/// ```dart
/// key: WidgetKey.loginEmail.key,
/// key: WidgetKey.loginPassword.keyWithSuffix('error'),
/// find.byKey(WidgetKey.loginSubmit.key);
/// ```
enum WidgetKey {
  // ── LOGIN ──────────────────────────────────────────────
  loginEmail,
  loginPassword,
  loginSubmit,
  loginForgotPasswordButton,

  // ── HOME / SHELL ───────────────────────────────────────
  showPopup,
  bottomTabBarHeaderAvatar,
  bottomTabBarByIndex,
  bottomTabBarItemIconDashboard,
  bottomTabBarItemIconRecentActivity,
  bottomTabBarItemIconBooking,
  bottomTabBarItemIconChat,
  bottomTabBarItemIconSettings,
  bottomTabBarItemIconHistoryProvider,
  bottomTabBarItemIconChatProvider,

  // ── PROFILE ────────────────────────────────────────────
  profileDetailsAboutMe,
  profileDetailsSchedule,
  profileDetailsReview,

  // ── HISTORY ────────────────────────────────────────────
  historySegmentControlAll,
  historySegmentControlActive,
  historySegmentControlCompleted,
  historySegmentControlCanceled,

  // ── MEDIA / EMPTY ─────────────────────────────────────
  takeAPhotoButton,
  uploadAPhotoButton,
  selectADocumentButton,
  appNodataWidget,

  // ── SETTINGS ───────────────────────────────────────────
  settingChangPasswordTitle,
  settingChangeBiometricTitle,
  settingOrderManagerTitle,
  settingDocumentManagerTitle,
  settingPaymentTitle,
  settingSignout,
  settingLanguageItem,
}

extension WidgetKeyX on WidgetKey {
  /// `Key('WidgetKey.loginEmail')`
  Key get key => Key(toString());

  /// `Key('WidgetKey.loginPassword_error')`
  Key keyWithSuffix(Object suffix) => Key('${toString()}_$suffix');
}
