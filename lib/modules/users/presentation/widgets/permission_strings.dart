import 'package:flutter/widgets.dart';

import 'permission_models.dart';

/// Small fa / ps / en string table for the Roles & Permissions screens.
///
/// Same idea as PermissionItem.getLabel(): feed it
/// `context.select((LanguageCubit c) => c.state.languageCode)`.
/// Swap for your ARB / l10n keys later if you prefer.
///
/// NOTE: please have a native speaker double-check the Pashto (ps) strings.
class RolesL10n {
  /// Normalised to 'fa', 'ps' or 'en'.
  final String lang;

  RolesL10n(String languageCode) : lang = _normalize(languageCode);

  static String _normalize(String code) {
    final base = code.toLowerCase().split(RegExp(r'[-_]')).first;
    switch (base) {
      case 'fa':
        return 'fa';
      case 'ps':
      case 'pa': // PermissionItem.getLabel() treats 'pa' as Pashto too
        return 'ps';
      default:
        return 'en';
    }
  }

  bool get isRtl => lang != 'en';

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  String _t(String en, String fa, String ps) => switch (lang) {
    'fa' => fa,
    'ps' => ps,
    _ => en,
  };

  String get usersOverview => _t('Users overview', 'مرور کاربران', 'د کاروونکو کتنه');
  String usersTotal(int n) => _t('$n users total', 'مجموع $n کاربر', 'ټول $n کاروونکي');
  String get totalUsers => _t('Total users', 'مجموع کاربران', 'ټول کاروونکي');
  String get blocked => _t('Blocked', 'مسدود', 'بند شوی');
  String get banned => _t('Banned', 'ممنوع', 'منع شوی');
  String get selectUser => _t('Select a user', 'یک کاربر انتخاب کنید', 'یو کاروونکی وټاکئ');
  String get userDetailsHint => _t('User details appear here', 'جزئیات کاربر اینجا نمایش داده می‌شود', 'د کاروونکي جزیات دلته ښودل کېږي');
  String get roleDescription => _t('Description', 'توضیحات', 'توضیحات');
  String get roleDescriptionHint => _t('Optional description for this role', 'توضیحات اختیاری این نقش', 'د دې رول اختیاري توضیحات');
  String get userSaveOnline => _t('You must be online to add or update a user.', 'برای افزودن یا ویرایش کاربر باید به اینترنت وصل باشید.', 'د کاروونکي زیاتولو یا سمولو لپاره باید له انټرنېټ سره وصل اوسئ.');
  String get userSaveFailed => _t('Could not save this user. Check the email and try again.', 'کاربر ذخیره نشد. ایمیل را بررسی کنید و دوباره کوشش کنید.', 'کاروونکی ثبت نه شو. برېښنالیک وګورئ او بیا هڅه وکړئ.');

  // ── Panel ────────────────────────────────────────────────────────────
  String get rolesOverview =>
      _t('Roles Overview', 'مرور نقش‌ها', 'د رولونو کتنه');

  String rolesTotal(int n) =>
      _t('$n roles total', '$n نقش در مجموع', 'ټول $n رولونه');

  String get totalRoles => _t('Total Roles', 'کل نقش‌ها', 'ټول رولونه');

  String get modules => _t('Modules', 'بخش‌ها', 'برخې');

  String get noRoleData => _t(
    'No role data loaded',
    'اطلاعات نقش‌ها بارگذاری نشده',
    'د رولونو معلومات نه دي پورته شوي',
  );

  // ── Matrix ───────────────────────────────────────────────────────────
  String get permission => _t('Permission', 'مجوز', 'اجازه');

  String get permissions => _t('Permissions', 'مجوزها', 'اجازې');

  String get requiredPermissionHint => _t(
    'Required by a selected action',
    'برای یک عمل انتخاب‌شده لازم است',
    'د ټاکل شوي عمل لپاره اړین دی',
  );

  String get sharedRoleWarning => _t(
    'This role is shared. Changes here affect every user assigned to it.',
    'این نقش مشترک است. تغییرات آن بر همهٔ کاربران دارای این نقش اثر می‌گذارد.',
    'دا ګډ رول دی. بدلونونه یې د دې رول پر ټولو کاروونکو اغېز کوي.',
  );

  String get confirmSharedRole =>
      _t('Change shared role?', 'تغییر نقش مشترک؟', 'ګډ رول بدلول؟');

  String get searchHint =>
      _t('Search permissions...', 'جستجوی مجوز...', 'د اجازو لټون...');

  String get notificationCatalogUnavailable => _t(
    'Notification permissions are not available from the server yet. No changes can be saved here.',
    'صلاحیت‌های اعلانات هنوز از سرور دریافت نشده‌اند. در این بخش تغییری ذخیره نمی‌شود.',
    'د خبرتیاوو اجازې لا له سرور نه دي ترلاسه شوې. دلته بدلون نه ساتل کېږي.',
  );

  String get noResults =>
      _t('No permissions found', 'موردی یافت نشد', 'هیڅ اجازه ونه موندل شوه');

  // ── Role permission tabs ─────────────────────────────────────────────
  String get selectRole => _t(
    'Select a role to see its permissions',
    'برای مشاهده مجوزها یک نقش انتخاب کنید',
    'د اجازو لیدلو لپاره یو رول وټاکئ',
  );

  String get actionHeader => _t('Action', 'عملیات', 'کړنه');

  String get accessHeader => _t('Access', 'دسترسی', 'لاسرسی');

  String get descriptionHeader => _t('Description', 'توضیحات', 'تشریح');

  String get totalLabel => _t('Total', 'مجموع', 'ټول');

  String get grantedLabel => _t('Granted', 'فعال', 'فعالې');

  String get notGrantedLabel => _t('Not granted', 'غیرفعال', 'غیرفعالې');

  String permissionsGranted(int granted, int total) => _t(
    '$granted of $total permissions granted',
    '$granted از $total مجوز فعال است',
    '$granted له $total اجازو څخه فعالې دي',
  );

  // ── Toolbar: search / filter / select ────────────────────────────────
  String get filterAll => _t('All', 'همه', 'ټول');

  String get selectAll => _t('Select all', 'انتخاب همه', 'ټولې وټاکئ');

  String get clearAll => _t('Clear all', 'پاک کردن همه', 'ټولې پاکې کړئ');

  String get clearSearch =>
      _t('Clear search', 'پاک کردن جستجو', 'لټون پاک کړئ');

  String selectedOf(int selected, int total) => _t(
    '$selected of $total selected',
    '$selected از $total انتخاب شده',
    '$selected له $total څخه ټاکل شوي',
  );

  // ── Save bar ─────────────────────────────────────────────────────────
  String get unsavedChanges =>
      _t('Unsaved changes', 'تغییرات ذخیره نشده', 'ناساتل شوي بدلونونه');

  String get noUnsavedChanges => _t(
    'No unsaved changes',
    'تغییری برای ذخیره وجود ندارد',
    'د ساتلو لپاره بدلون نشته',
  );

  /// e.g. "3 to grant · 2 to revoke" (zero parts are left out).
  String pendingChanges(int added, int removed) {
    final parts = <String>[
      if (added > 0)
        _t(
          '$added to grant',
          '$added مجوز فعال می‌شود',
          '$added اجازې فعالیږي',
        ),
      if (removed > 0)
        _t(
          '$removed to revoke',
          '$removed مجوز غیرفعال می‌شود',
          '$removed اجازې غیرفعالیږي',
        ),
    ];
    return parts.join(' · ');
  }

  String get save => _t('Save changes', 'ذخیره تغییرات', 'بدلونونه وساته');

  String get saving => _t('Saving…', 'در حال ذخیره…', 'ساتل کیږي…');

  String get discard => _t('Discard', 'لغو تغییرات', 'بدلونونه لغوه کړئ');

  String get changesSaved =>
      _t('Changes saved', 'تغییرات ذخیره شد', 'بدلونونه وساتل شول');

  String get saveFailed => _t(
    'Could not save changes',
    'ذخیره تغییرات ناموفق بود',
    'بدلونونه ونه ساتل شول',
  );

  // ── Roles list (left panel) ──────────────────────────────────────────
  String get rolesTitle => _t('Roles', 'نقش‌ها', 'رولونه');

  String get addRole => _t('New role', 'نقش جدید', 'نوی رول');

  String get editRole => _t('Edit role', 'ویرایش نقش', 'رول سمول');

  String rolePermissionCount(int count) =>
      _t('$count permissions', '$count مجوز', '$count اجازې');
  String get employeeFallback => _t(
    'Users without another role will receive Employee.',
    'کاربران بدون نقش دیگر، نقش کارمند می‌گیرند.',
    'له بل رول پرته کاروونکي د کارمند رول ترلاسه کوي.',
  );
  String get deleteRole => _t('Delete role', 'حذف نقش', 'رول ړنګول');

  String get searchRoles =>
      _t('Search roles...', 'جستجوی نقش...', 'د رولونو لټون...');

  String get noRolesMatch =>
      _t('No roles found', 'نقشی یافت نشد', 'هیڅ رول ونه موندل شو');

  String get noRolesYet =>
      _t('No roles yet', 'هنوز نقشی وجود ندارد', 'تر اوسه هیڅ رول نشته');

  String usersCount(int n) =>
      _t(n == 1 ? '1 user' : '$n users', '$n کاربر', '$n کاروونکي');

  String permissionsShort(int granted, int total) => _t(
    '$granted/$total permissions',
    '$granted/$total مجوز',
    '$granted/$total اجازې',
  );

  String moreCount(int n) => _t('+$n more', 'و $n مورد دیگر', 'او نور $n');

  String get roleName => _t('Role name', 'نام نقش', 'د رول نوم');

  String get roleDisplayName => _t(
    'Display name (optional)',
    'نام نمایشی (اختیاری)',
    'ښودل کیدونکی نوم (اختیاري)',
  );

  String get fieldRequired => _t('Required', 'الزامی است', 'اړین دی');

  String get roleNameTaken => _t(
    'A role with this name already exists',
    'نقشی با این نام از قبل وجود دارد',
    'دا نوم لرونکی رول لا دمخه شته',
  );

  String get cancel => _t('Cancel', 'انصراف', 'لغوه');

  String deleteRoleBody(String name) => _t(
    'Delete “$name”? Users with this role will lose its permissions. This can’t be undone.',
    'نقش «$name» حذف شود؟ کاربران دارای این نقش، مجوزهای آن را از دست می‌دهند. این عمل قابل بازگشت نیست.',
    'رول «$name» ړنګ شي؟ هغه کاروونکي چې دا رول لري د هغه اجازې له لاسه ورکوي. دا کړنه بیرته نه شي کیدای.',
  );

  String get discardTitle => _t(
    'Discard unsaved changes?',
    'تغییرات ذخیره‌نشده لغو شود؟',
    'ناساتل شوي بدلونونه لغوه شي؟',
  );

  String get discardBody => _t(
    'This role has unsaved permission changes. Switching roles will discard them.',
    'برای این نقش تغییرات ذخیره‌نشده دارید. با تغییر نقش، این تغییرات از بین می‌روند.',
    'د دې رول لپاره ناساتل شوي بدلونونه شته. که رول بدل کړئ، دا بدلونونه به ورک شي.',
  );

  String get keepEditing =>
      _t('Keep editing', 'ادامه ویرایش', 'سمون ته دوام ورکړئ');

  String get actionFailed =>
      _t('Something went wrong', 'مشکلی پیش آمد', 'یوه ستونزه رامنځته شوه');

  // ── Modules & actions ────────────────────────────────────────────────
  String moduleLabel(PermissionCategory c) => switch (lang) {
    'fa' => c.labelFa,
    'ps' => c.labelPs,
    _ => c.labelEn,
  };

  /// The backend currently sends a typo for personal_account ("veiw").
  static String normalizeAction(String action) =>
      action == 'veiw' ? 'view' : action;

  String actionLabel(String action) {
    final a = normalizeAction(action);
    switch (a) {
      case 'receive_financial':
        return _t('Receive financial', 'دریافت مالی', 'مالي ترلاسه کول');
      case 'receive_hawala':
        return _t('Receive hawala', 'دریافت حواله', 'حواله ترلاسه کول');
      case 'view_details':
        return _t('View details', 'مشاهده جزئیات', 'جزیات لیدل');
      case 'view':
        return _t('View', 'مشاهده', 'لید');
      case 'activity.view':
        return _t(
          'View account activity',
          'مشاهده فعالیت حساب',
          'د حساب فعالیت لیدل',
        );
      case 'create':
        return _t('Create', 'ایجاد', 'جوړول');
      case 'edit':
        return _t('Edit', 'ویرایش', 'سمول');
      case 'delete':
        return _t('Delete', 'حذف', 'ړنګول');
      case 'manage':
        return _t('Manage', 'مدیریت', 'اداره کول');
      case 'roles.manage':
        return _t('Manage roles', 'مدیریت نقش‌ها', 'د رولونو اداره');
      case 'assignment.manage':
        return _t('Manage assignments', 'مدیریت تخصیص', 'د ګمارنې اداره');
      case 'status.manage':
        return _t('Manage status', 'مدیریت وضعیت', 'د حالت اداره');
      case 'worker.manage':
        return _t('Manage workers', 'مدیریت کارگران', 'د کارګرانو اداره');
      case 'advance.manage':
        return _t('Manage advances', 'مدیریت پیش‌پرداخت', 'د مخکې ورکړې اداره');
      case 'damage.manage':
        return _t('Manage damage', 'مدیریت خسارت', 'د زیان اداره');
      case 'pricing.manage':
        return _t('Manage pricing', 'مدیریت قیمت‌گذاری', 'د بیې ټاکنې اداره');
      case 'event.create':
        return _t('Record event', 'ثبت رویداد', 'د پېښې ثبت');
      case 'event.correct':
        return _t('Correct event', 'اصلاح رویداد', 'د پېښې سمون');
      case 'correct':
        return _t('Correct', 'اصلاح', 'سمون');
      case 'reverse':
        return _t('Reverse', 'برگشت', 'بېرته ګرځول');
      case 'upload':
        return _t('Upload', 'بارگذاری', 'پورته کول');
      case 'download':
        return _t('Download', 'دریافت فایل', 'ښکته کول');
      case 'deactivate':
        return _t('Deactivate', 'غیرفعال‌سازی', 'غیر فعالول');
      case 'password.reset':
        return _t('Reset password', 'بازنشانی رمز', 'د پټنوم بیا ټاکل');
      case 'assign':
        return _t('Assign', 'تخصیص', 'ګمارل');
      case 'transfer':
        return _t('Transfer', 'انتقال', 'لېږد');
      case 'count':
        return _t('Count', 'شمارش', 'شمېرنه');
      case 'operational':
        return _t('Operational', 'عملیاتی', 'عملیاتي');
      case 'financial':
        return _t('Financial', 'مالی', 'مالي');
      case 'profit':
        return _t('Profit', 'سود', 'ګټه');
      case 'export':
        return _t('Export', 'خروجی', 'صادرول');
      case 'review':
        return _t('Review', 'بررسی', 'کتنه');
      case 'approve':
        return _t('Approve', 'تأیید', 'تاییدول');
      case 'reject':
        return _t('Reject', 'رد', 'ردول');
      case 'journal':
        return _t('Journal', 'روزنامچه', 'روزنامچه');
      case 'home':
        return _t('Home', 'خانه', 'کور');
      case 'daily_profit':
        return _t('Daily profit', 'سود روزانه', 'ورځني ګټه');
      case 'complete_report':
        return _t('Complete report', 'گزارش کامل', 'کامل راپور');
      case 'switch':
        return _t('Switch', 'تغییر', 'بدلول');
      case 'branch.transfer':
        return _t('Transfer branch', 'انتقال به شعبه دیگر', 'بلې څانګې ته لېږدول');
      case 'send':
        return _t('Send', 'ارسال', 'لېږل');
      case 'receive':
        return _t('Receive', 'دریافت', 'ترلاسه کول');
      case 'return':
        return _t('Return', 'برگشت', 'بېرته ګرځول');
      case 'convert':
        return _t('Convert currency', 'تبدیل ارز', 'د اسعارو بدلول');
      case 'consolidated':
        return _t('Consolidated report', 'گزارش مجموعی', 'ګډ راپور');
      case 'view_all':
        return _t('View all', 'مشاهده همه', 'ټول لیدل');
      case 'revoke':
        return _t('Revoke sessions', 'لغو نشست‌ها', 'ناستې لغوه کول');
      default:
        return _t('Other action', 'عملیات دیگر', 'بله کړنه');
    }
  }
}
