import 'package:dio/dio.dart';

/// Keep transport diagnostics and server internals out of user notifications.
String accessErrorMessage(Object error, String language) {
  String t(String en, String fa, String ps) => language == 'en'
      ? en
      : language == 'pa' || language == 'ps'
      ? ps
      : fa;
  final status = error is DioException ? error.response?.statusCode : null;
  final data = error is DioException ? error.response?.data : null;
  final code = data is Map && data['error'] is Map
      ? data['error']['code']
      : null;
  if (code == 'AUTHORIZATION_CONFLICT') {
    return t(
      'Access changed. Your selections are retained. Review the refreshed permissions and save again.',
      'دسترسی‌ها تغییر کرده‌اند؛ انتخاب‌های شما محفوظ است. مجوزهای تازه را بررسی و دوباره ذخیره کنید.',
      'واکونه بدل شوي؛ ستاسو ټاکنې خوندي دي. نوي واکونه وګورئ او بیا یې ثبت کړئ.',
    );
  }
  if (status == 409) {
    return t(
      'This name or relationship is already in use. Refresh the access list before trying again.',
      'این نام یا رابطه قبلاً ثبت شده است. فهرست دسترسی را تازه و دوباره تلاش کنید.',
      'دا نوم یا اړیکه مخکې ثبت شوې ده. د لاسرسي لست تازه او بیا هڅه وکړئ.',
    );
  }
  if (status == 401) {
    return t(
      'Sign in again to continue.',
      'برای ادامه دوباره وارد شوید.',
      'د دوام لپاره بیا ننوځئ.',
    );
  }
  if (status == 403) {
    return t(
      'You do not have permission for this change.',
      'اجازهٔ این تغییر را ندارید.',
      'د دې بدلون اجازه نه لرئ.',
    );
  }
  if (status == 422) {
    return t(
      'Check the form. Default roles and owner access are protected.',
      'اطلاعات فرم را بررسی کنید. نقش‌های پیش‌فرض و دسترسی مالک محافظت شده‌اند.',
      'د فورم معلومات وګورئ. اصلي رولونه او د مالک لاسرسی خوندي دي.',
    );
  }
  if (error is DioException && status == null) {
    return t(
      'Connection unavailable. Your unsaved changes are retained; try again.',
      'ارتباط برقرار نشد؛ تغییرات ذخیره‌نشده محفوظ است. دوباره کوشش کنید.',
      'اړیکه نشته؛ ناثبت شوي بدلونونه خوندي دي. بیا هڅه وکړئ.',
    );
  }
  return t(
    'The change could not be confirmed. Refresh and try again.',
    'تغییر تأیید نشد؛ بازخوانی و دوباره کوشش کنید.',
    'بدلون تایید نه شو؛ بیا یې راواخلئ او هڅه وکړئ.',
  );
}
