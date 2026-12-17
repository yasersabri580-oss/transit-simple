import 'package:transit/modules/auth/data/model/auth_contract.dart';

/// Public, localized diagnostics. Never display exception/server bodies.
String authFailureMessage(Object error, String language) {
  final stage = error is AuthContractFailure ? error.stage : 'unknown';
  final messages = switch (stage) {
    'unauthorized' => [
      'Email or password is incorrect.',
      'ایمیل یا رمز عبور نادرست است.',
      'برېښنالیک یا پټنوم ناسم دی.',
    ],
    'server_forbidden' => [
      'Account or company is inactive. Contact the owner.',
      'حساب یا شرکت غیرفعال است. با مالک تماس بگیرید.',
      'حساب یا شرکت غیرفعال دی. له مالک سره اړیکه ونیسئ.',
    ],
    'offline' => [
      'No connection. Reconnect and try again.',
      'اتصال برقرار نیست. دوباره متصل شوید و تلاش کنید.',
      'اړیکه نشته. بیا وصل او هڅه وکړئ.',
    ],
    'timeout' => [
      'The server did not respond in time. Try again.',
      'پاسخ سرور به تأخیر افتاد. دوباره تلاش کنید.',
      'د سرور ځواب وځنډېد. بیا هڅه وکړئ.',
    ],
    'validation' => [
      'Check the email and password format.',
      'قالب ایمیل و رمز عبور را بررسی کنید.',
      'د برېښنالیک او پټنوم بڼه وګورئ.',
    ],
    'rate_limit' => [
      'Too many attempts. Wait and try again.',
      'تلاش‌های زیاد. کمی صبر کنید و دوباره تلاش کنید.',
      'ډېرې هڅې. لږ تم شئ او بیا هڅه وکړئ.',
    ],
    'database' => [
      'Could not save the session on this device. Check free space and try again.',
      'نشست در دستگاه ذخیره نشد. فضای خالی را بررسی کنید و دوباره تلاش کنید.',
      'ناسته په وسیله کې خوندي نه شوه. تشه حافظه وګورئ او بیا هڅه وکړئ.',
    ],
    'transport' => [
      'Could not reach the service. Try again later.',
      'دسترسی به سرویس ممکن نشد. بعداً تلاش کنید.',
      'خدمت ته لاسرسی ونه شو. وروسته هڅه وکړئ.',
    ],
    _ => [
      'Could not initialize the session. Try again; contact support if this continues.',
      'راه‌اندازی نشست ممکن نشد. دوباره تلاش کنید؛ اگر ادامه داشت با پشتیبانی تماس بگیرید.',
      'ناسته پیل نه شوه. بیا هڅه وکړئ؛ که دوام وکړي له ملاتړ سره اړیکه ونیسئ.',
    ],
  };
  return messages[language == 'en'
      ? 0
      : language == 'fa'
      ? 1
      : 2];
}
