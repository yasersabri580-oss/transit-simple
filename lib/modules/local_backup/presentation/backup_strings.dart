class BackupStrings {
  const BackupStrings(this.language);
  final String language;
  String t(String en, String fa, String ps) => language == 'en'
      ? en
      : {'pa', 'ps'}.contains(language)
      ? ps
      : fa;
  String get title => t('Backup', 'پشتیبان‌گیری', 'بیک اپ');
  String get localTitle => t('Local backup', 'پشتیبان محلی', 'محلي بیک اپ');
  String get driveTitle =>
      t('Google Drive backup', 'پشتیبان گوگل درایو', 'د ګوګل ډرایو بیک اپ');
  String get driveConnect =>
      t('Connect Google account', 'اتصال حساب گوگل', 'د ګوګل حساب ونښلوئ');
  String get driveDisconnect => t('Disconnect', 'قطع اتصال', 'اړیکه پرې کړئ');
  String get driveUpload => t(
    'Create and upload encrypted backup',
    'ایجاد و بارگذاری پشتیبان رمزگذاری‌شده',
    'کوډ شوی بیک اپ جوړ او پورته کړئ',
  );
  String get driveRefresh => t(
    'Refresh cloud backups',
    'بازخوانی پشتیبان‌های ابری',
    'د کلاوډ بیک اپونه تازه کړئ',
  );
  String get driveFiles =>
      t('Cloud backups', 'پشتیبان‌های ابری', 'کلاوډ بیک اپونه');
  String get driveDownload => t('Download', 'دانلود', 'ښکته کول');
  String get driveDownloaded => t(
    'Encrypted backup downloaded.',
    'پشتیبان رمزگذاری‌شده دانلود شد.',
    'کوډ شوی بیک اپ ښکته شو.',
  );
  String get driveEmpty => t(
    'No cloud backups yet.',
    'هنوز پشتیبان ابری وجود ندارد.',
    'تر اوسه کلاوډ بیک اپ نشته.',
  );
  String get drivePasswordHelp => t(
    'Encryption is required. Use at least 12 characters. If you forget this password, the cloud backup may be unreadable.',
    'رمزگذاری الزامی است. حداقل ۱۲ نویسه وارد کنید. اگر این رمز را فراموش کنید، شاید پشتیبان ابری خواندنی نباشد.',
    'کوډول اړین دي. لږ تر لږه ۱۲ توري وکاروئ. که پټنوم هېر کړئ، ښايي کلاوډ بیک اپ ونه لوستل شي.',
  );
  String get driveSuccess => t(
    'Encrypted backup uploaded and verified.',
    'پشتیبان رمزگذاری‌شده بارگذاری و بررسی شد.',
    'کوډ شوی بیک اپ پورته او تایید شو.',
  );
  String get drivePermission => t(
    'Only the Transity owner can export this database.',
    'فقط مالک Transity می‌تواند این دیتابیس را صادر کند.',
    'یوازې د Transity مالک دا ډیټابیس صادرولی شي.',
  );
  String driveError(String code) => switch (code) {
    'configuration' => t(
      'Google Drive sign-in is not configured for this build.',
      'ورود گوگل درایو برای این نسخه پیکربندی نشده است.',
      'د دې نسخې لپاره د ګوګل ډرایو ننوتل نه دي تنظیم شوي.',
    ),
    'authorization' => t(
      'Google permission expired or was revoked. Connect again.',
      'دسترسی گوگل منقضی یا لغو شده است. دوباره متصل شوید.',
      'د ګوګل اجازه پای ته رسېدلې یا لغوه شوې. بیا ونښلوئ.',
    ),
    'canceled' => t(
      'Google sign-in was canceled.',
      'ورود به گوگل لغو شد.',
      'د ګوګل ننوتل لغوه شول.',
    ),
    'offline' => t(
      'No network connection. Retry when online.',
      'اتصال شبکه وجود ندارد. پس از اتصال دوباره تلاش کنید.',
      'شبکه نشته. له نښلېدو وروسته بیا هڅه وکړئ.',
    ),
    'permission' => drivePermission,
    'integrity' => t(
      'The uploaded file could not be verified. Check Drive before retrying.',
      'فایل بارگذاری‌شده تأیید نشد. پیش از تلاش دوباره، درایو را بررسی کنید.',
      'پورته شوی فایل تایید نه شو. له بیا هڅې مخکې ډرایو وګورئ.',
    ),
    'password' => minimum,
    _ => t(
      'Google Drive backup failed. Check access and try again.',
      'پشتیبان گوگل درایو ناموفق بود. دسترسی را بررسی و دوباره تلاش کنید.',
      'د ګوګل ډرایو بیک اپ ناکام شو. لاسرسی وګورئ او بیا هڅه وکړئ.',
    ),
  };
  String driveStage(String? stage) => switch (stage) {
    'downloading' => t(
      'Downloading backup…',
      'در حال دانلود پشتیبان…',
      'بیک اپ ښکته کېږي…',
    ),
    'connecting' => t('Connecting…', 'در حال اتصال…', 'نښلېږي…'),
    'disconnecting' => t(
      'Disconnecting…',
      'در حال قطع اتصال…',
      'اړیکه پرې کېږي…',
    ),
    'listing' => t(
      'Loading cloud backups…',
      'در حال دریافت پشتیبان‌ها…',
      'کلاوډ بیک اپونه اخیستل کېږي…',
    ),
    'uploading' => t(
      'Uploading and verifying…',
      'در حال بارگذاری و بررسی…',
      'پورته کېږي او تاییدېږي…',
    ),
    _ => this.stage('snapshot'),
  };
  String get create => t('Create backup', 'ایجاد نسخه پشتیبان', 'بیک اپ جوړول');
  String get destination =>
      t('Storage location', 'محل ذخیره‌سازی', 'د زېرمه کولو ځای');
  String get choose =>
      t('Choose local folder', 'انتخاب پوشهٔ محلی', 'محلي پوښۍ وټاکئ');
  String get encrypt =>
      t('Encrypt backup file', 'رمزگذاری فایل پشتیبان', 'د بیک اپ فایل کوډول');
  String get password => t('Password', 'رمز عبور', 'پټنوم');
  String get confirm =>
      t('Confirm password', 'تأیید رمز عبور', 'پټنوم تایید کړئ');
  String get passwordHelp => t(
    'Use at least 12 characters. A lost backup password cannot be recovered. The file is encrypted; the folder is not password locked.',
    'حداقل ۱۲ نویسه وارد کنید. رمز فراموش‌شدهٔ پشتیبان قابل بازیابی نیست. فایل رمزگذاری می‌شود؛ پوشه قفل رمزی ندارد.',
    'لږ تر لږه ۱۲ توري وکاروئ. ورک پټنوم بېرته نه ترلاسه کېږي. فایل کوډېږي؛ پوښۍ په پټنوم نه قلف کېږي.',
  );
  String get unencrypted => t(
    'Anyone who obtains an unencrypted file can read it.',
    'هرکس فایل بدون رمز را به‌دست آورد می‌تواند آن را بخواند.',
    'هر څوک چې بې کوډه فایل ترلاسه کړي، لوستلی یې شي.',
  );
  String get scope => t(
    'Only SQLite data already on this device is included. Online-only records and separate attachment files are not downloaded or included. Login secrets are excluded.',
    'فقط اطلاعات SQLite موجود در این دستگاه شامل می‌شود. اطلاعات صرفاً آنلاین و فایل‌های پیوست جداگانه دانلود یا شامل نمی‌شوند. اسرار ورود حذف می‌شوند.',
    'یوازې په دې وسیله کې موجود SQLite معلومات شامل دي. یوازې آنلاین ثبتونه او جلا ضمیمې نه ښکته کېږي او نه شاملېږي. د ننوتلو رازونه نه شاملېږي.',
  );
  String get success =>
      t('Backup completed', 'پشتیبان‌گیری موفق بود', 'بیک اپ بریالی شو');
  String get failed =>
      t('Backup failed', 'پشتیبان‌گیری ناموفق بود', 'بیک اپ ناکام شو');
  String get locate =>
      t('Locate in Files', 'نمایش محل در فایل‌ها', 'په فایلونو کې ځای ښودل');
  String get mismatch => t(
    'Passwords do not match.',
    'رمزهای عبور یکسان نیستند.',
    'پټنومونه سره برابر نه دي.',
  );
  String get minimum => t(
    'Use at least 12 characters.',
    'حداقل ۱۲ نویسه وارد کنید.',
    'لږ تر لږه ۱۲ توري ولیکئ.',
  );
  String stage(String stage) => switch (stage) {
    'destination' => choose,
    'saving' => t(
      'Saving and verifying…',
      'در حال ذخیره و بررسی…',
      'خوندي کېږي او کتل کېږي…',
    ),
    _ => t(
      'Creating and checking local snapshot…',
      'در حال ایجاد و بررسی نسخهٔ محلی…',
      'محلي نسخه جوړېږي او کتل کېږي…',
    ),
  };
  String error(String code) => switch (code) {
    'permission' => t(
      'Owner access and a local folder permission are required. Choose the folder again if access was lost.',
      'دسترسی مالک و اجازهٔ پوشهٔ محلی لازم است. اگر دسترسی از بین رفته، پوشه را دوباره انتخاب کنید.',
      'د مالک لاسرسی او د محلي پوښۍ اجازه اړینه ده. که لاسرسی ورک وي، پوښۍ بیا وټاکئ.',
    ),
    'scope' => t(
      'This device contains another company or no matching company. A whole-device export is unavailable.',
      'این دستگاه اطلاعات شرکت دیگری دارد یا شرکت مطابق موجود نیست. صدور کل دستگاه ممکن نیست.',
      'په وسیله کې بل شرکت شته یا اړوند شرکت نشته. د ټولې وسیلې صادرول نشته.',
    ),
    'too_large' => t(
      'The local database exceeds the 64 MiB backup limit.',
      'دیتابیس محلی از سقف ۶۴ مگابایت پشتیبان بیشتر است.',
      'محلي ډیټابیس د بیک اپ له ۶۴ مېګابایټه زیات دی.',
    ),
    'write' || 'space' => t(
      'File could not be saved and verified. Check free space and folder access, then try again.',
      'ذخیره و بررسی فایل ممکن نشد. فضای خالی و دسترسی پوشه را بررسی و دوباره تلاش کنید.',
      'فایل خوندي او تایید نه شو. تشه حافظه او د پوښۍ لاسرسی وګورئ او بیا هڅه وکړئ.',
    ),
    'busy' => t(
      'Database or backup is busy. Try again shortly.',
      'دیتابیس یا پشتیبان مشغول است. کمی بعد تلاش کنید.',
      'ډیټابیس یا بیک اپ بوخت دی. لږ وروسته هڅه وکړئ.',
    ),
    'platform' => t(
      'Use the installed Android app to save a local backup.',
      'برای پشتیبان محلی از برنامهٔ نصب‌شدهٔ اندروید استفاده کنید.',
      'د محلي بیک اپ لپاره نصب شوی اندروید اپ وکاروئ.',
    ),
    'open' => t(
      'Open the displayed folder using your file manager.',
      'پوشهٔ نمایش‌داده‌شده را در مدیر فایل باز کنید.',
      'ښودل شوې پوښۍ په فایل مدیر کې پرانیزئ.',
    ),
    'integrity' => t(
      'SQLite verification failed. No backup was exported; the original database is unchanged.',
      'بررسی SQLite ناموفق بود. پشتیبان صادر نشد؛ دیتابیس اصلی محفوظ است.',
      'د SQLite کتنه ناکامه شوه. بیک اپ صادر نه شو؛ اصلي ډیټابیس خوندي دی.',
    ),
    _ => t(
      'Could not create the backup. Check local storage and try again.',
      'ایجاد پشتیبان ممکن نشد. حافظهٔ محلی را بررسی و دوباره تلاش کنید.',
      'بیک اپ جوړ نه شو. محلي حافظه وګورئ او بیا هڅه وکړئ.',
    ),
  };
}
