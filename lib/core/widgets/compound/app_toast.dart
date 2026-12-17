import 'package:toast_kit/toast_kit.dart';
import 'package:transit/core/toast/toast_enums.dart';

/// Stable UI-layer facade over the project's existing ToastKit setup.
abstract final class AppToast {
  static void success(String message) => ToastKit.channel(
    AppToastChannel.app.name,
  ).success(message, customVariantName: AppToastVariant.appSuccess.name);

  static void error(String message) => ToastKit.channel(
    AppToastChannel.app.name,
  ).error(message, customVariantName: AppToastVariant.appError.name);

  static void info(String message) => ToastKit.channel(
    AppToastChannel.app.name,
  ).info(message, customVariantName: AppToastVariant.appInfo.name);

  static void warning(String message) => ToastKit.channel(
    AppToastChannel.app.name,
  ).warning(message, customVariantName: AppToastVariant.appWarning.name);
}
