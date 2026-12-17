import 'transity_permission_labels.dart';
import 'package:transit/core/permissions/permission_catalog.dart';
import 'package:flutter/foundation.dart';

/// Categories used to group permissions under the mobile tab strip
/// (مشتریان / محصولات / فروشات / خریدها / دریافتی‌ها / پرداخت‌ها / هزینه‌ها / تنظیمات / طلبکاران / بدهکاران / گزارشات / حساب شخصی).
enum PermissionCategory {
  customer,
  product,
  sale,
  purchase,
  receive,
  payment,
  expense,
  setting,
  creditor,
  debtor,
  report,
  personal_account,
  party,
  party_role,
  account,
  vehicle,
  shipment,
  shipment_item,
  freight,
  trip,
  loading,
  document,
  treasury,
  receipt,
  income,
  settlement,
  currency,
  exchange_rate,
  user,
  role,
  permission,
  dashboard,
  company,
  settings,
  approval,
  audit,
  session,
  branch,
  branch_remittance,
  notification,
}

extension PermissionCategoryLabel on PermissionCategory {
  String get labelFa => switch (this) {
    PermissionCategory.vehicle => "موترها",
    PermissionCategory.shipment => "بارها",
    PermissionCategory.shipment_item => "اقلام بار",
    PermissionCategory.freight => "عملیات بار",
    PermissionCategory.trip => "سفرها",
    PermissionCategory.loading => "بارگیری",
    PermissionCategory.document => "اسناد",
    PermissionCategory.treasury => "خزانه",
    PermissionCategory.receipt => "رسیدها",
    PermissionCategory.income => "عواید",
    PermissionCategory.settlement => "تصفیه",
    PermissionCategory.currency => "ارزها",
    PermissionCategory.exchange_rate => "نرخ ارز",
    PermissionCategory.user => "کاربران",
    PermissionCategory.role => "نقش‌ها",
    PermissionCategory.permission => "مجوزها",
    PermissionCategory.dashboard => "داشبورد",
    PermissionCategory.company => "شرکت",
    PermissionCategory.settings => "تنظیمات",
    PermissionCategory.approval => "درخواست‌های تأیید",
    PermissionCategory.audit => "سابقهٔ امنیتی",
    PermissionCategory.session => "دستگاه‌ها و نشست‌ها",
    PermissionCategory.branch => "شعبات",
    PermissionCategory.branch_remittance => "حواله‌های شعبات",
    PermissionCategory.notification => "اعلانات",

    PermissionCategory.party => 'اشخاص / شرکت\u200cها',
    PermissionCategory.party_role => 'نقش\u200cهای تجاری',
    PermissionCategory.account => 'حساب مرتبط',
    PermissionCategory.customer => 'مشتریان',
    PermissionCategory.product => 'محصولات',
    PermissionCategory.sale => 'فروشات',
    PermissionCategory.purchase => 'خریدها',
    PermissionCategory.receive => 'دریافتی‌ها',
    PermissionCategory.payment => 'پرداخت‌ها',
    PermissionCategory.expense => 'هزینه‌ها',
    PermissionCategory.setting => 'تنظیمات',
    PermissionCategory.creditor => 'طلبکاران',
    PermissionCategory.debtor => 'بدهکاران',
    PermissionCategory.report => 'گزارشات',
    PermissionCategory.personal_account => 'حساب شخصی',
  };

  String get labelPs => switch (this) {
    PermissionCategory.vehicle => "موټرونه",
    PermissionCategory.shipment => "بارونه",
    PermissionCategory.shipment_item => "د بار توکي",
    PermissionCategory.freight => "د بار عملیات",
    PermissionCategory.trip => "سفرونه",
    PermissionCategory.loading => "بارول",
    PermissionCategory.document => "اسناد",
    PermissionCategory.treasury => "خزانه",
    PermissionCategory.receipt => "رسیدونه",
    PermissionCategory.income => "عواید",
    PermissionCategory.settlement => "تصفیه",
    PermissionCategory.currency => "اسعار",
    PermissionCategory.exchange_rate => "د اسعارو نرخ",
    PermissionCategory.user => "کاروونکي",
    PermissionCategory.role => "رولونه",
    PermissionCategory.permission => "اجازې",
    PermissionCategory.dashboard => "مخپاڼه",
    PermissionCategory.company => "شرکت",
    PermissionCategory.settings => "امستنې",
    PermissionCategory.approval => "د تایید غوښتنې",
    PermissionCategory.audit => "امنیتي تاریخچه",
    PermissionCategory.session => "وسیلې او ناستې",
    PermissionCategory.branch => "څانګې",
    PermissionCategory.branch_remittance => "د څانګو حوالې",
    PermissionCategory.notification => "خبرتیاوې",

    PermissionCategory.party => 'اشخاص / شرکتونه',
    PermissionCategory.party_role => 'سوداګریز رولونه',
    PermissionCategory.account => 'تړلی حساب',
    PermissionCategory.customer => 'پیرودونکي',
    PermissionCategory.product => 'محصولات',
    PermissionCategory.sale => 'پلور',
    PermissionCategory.purchase => 'پیرود',
    PermissionCategory.receive => 'رسایدې',
    PermissionCategory.payment => 'تادیې',
    PermissionCategory.expense => 'لګښتونه',
    PermissionCategory.setting => 'تنظیمات',
    PermissionCategory.creditor => 'طلبګران',
    PermissionCategory.debtor => 'پوروړي',
    PermissionCategory.report => 'راپورونه',
    PermissionCategory.personal_account => 'شخصي حساب',
  };

  String get labelEn => switch (this) {
    PermissionCategory.vehicle => "Vehicle",
    PermissionCategory.shipment => "Shipment",
    PermissionCategory.shipment_item => "Shipment Item",
    PermissionCategory.freight => "Freight",
    PermissionCategory.trip => "Trip",
    PermissionCategory.loading => "Loading",
    PermissionCategory.document => "Document",
    PermissionCategory.treasury => "Treasury",
    PermissionCategory.receipt => "Receipt",
    PermissionCategory.income => "Income",
    PermissionCategory.settlement => "Settlement",
    PermissionCategory.currency => "Currency",
    PermissionCategory.exchange_rate => "Exchange Rate",
    PermissionCategory.user => "User",
    PermissionCategory.role => "Role",
    PermissionCategory.permission => "Permission",
    PermissionCategory.dashboard => "Dashboard",
    PermissionCategory.company => "Company",
    PermissionCategory.settings => "Settings",
    PermissionCategory.approval => "Approval",
    PermissionCategory.audit => "Audit",
    PermissionCategory.session => "Devices & Sessions",
    PermissionCategory.branch => "Branches",
    PermissionCategory.branch_remittance => "Inter-branch Remittances",
    PermissionCategory.notification => "Notifications",

    PermissionCategory.party => 'Parties',
    PermissionCategory.party_role => 'Party Roles',
    PermissionCategory.account => 'Linked Account',
    PermissionCategory.customer => 'Customers',
    PermissionCategory.product => 'Products',
    PermissionCategory.sale => 'Sales',
    PermissionCategory.purchase => 'Purchases',
    PermissionCategory.receive => 'Receives',
    PermissionCategory.payment => 'Payments',
    PermissionCategory.expense => 'Expenses',
    PermissionCategory.setting => 'Settings',
    PermissionCategory.creditor => 'Creditors',
    PermissionCategory.debtor => 'Debtors',
    PermissionCategory.report => 'Reports',
    PermissionCategory.personal_account => 'Personal Account',
  };
}

/// One column of the desktop permission matrix. `roleId` should match a
/// [RoleOption.id] (or whatever key your backend uses for role-permission
/// grants) so a checkbox toggle can be persisted directly.
class PermissionRoleColumn {
  final String roleId;
  final String labelFa;
  const PermissionRoleColumn({required this.roleId, required this.labelFa});
}

/// Column order matches the desktop mockup, right-to-left:
/// Permission | کاربران | هزینه‌ها | مدیریت | تنظیمات
const List<PermissionRoleColumn> kPermissionMatrixColumns = [
  PermissionRoleColumn(roleId: 'member', labelFa: 'کاربران'),
  PermissionRoleColumn(roleId: 'expenses', labelFa: 'هزینه‌ها'),
  PermissionRoleColumn(roleId: 'manager', labelFa: 'مدیریت'),
  PermissionRoleColumn(roleId: 'settings', labelFa: 'تنظیمات'),
];

@immutable
class PermissionItem {
  final String id;
  final String name;
  final String module;
  final String action;
  final PermissionCategory category;

  /// Per-role grant state, keyed by role id — drives the desktop matrix
  /// checkboxes. TODO: replace with data mapped from
  /// GET /roles/{id}/permissions once available.
  final Map<String, bool> roleGrants;

  const PermissionItem({
    required this.id,
    required this.name,
    required this.module,
    required this.action,
    required this.category,
    this.roleGrants = const {},
  });

  factory PermissionItem.from(String name) {
    return PermissionItem(
      id: '',
      name: name,
      module: '',
      action: '',
      category: PermissionCategory.creditor,
    );
  }

  String getPermissionLabelSing(String locale) {
    final labels = permissionLabels[canonicalPermission(name)];
    if (labels == null) return name;

    switch (locale.toLowerCase()) {
      case 'fa':
        return labels['fa'] ?? labels['en'] ?? name;
      case 'ps':
      case 'pa':
        return labels['ps'] ?? labels['en'] ?? name;
      case 'en':
      default:
        return labels['en'] ?? name;
    }
  }

  /// Get localized label for this permission based on permission name/key
  String getPermissionLabel(String locale) {
    final labels = permissionLabels[canonicalPermission(name)];
    if (labels == null) return name;

    switch (locale.toLowerCase()) {
      case 'fa':
        return labels['fa'] ?? labels['en'] ?? name;
      case 'ps':
      case 'pa':
        return labels['ps'] ?? labels['en'] ?? name;
      case 'en':
      default:
        return labels['en'] ?? name;
    }
  }

  /// Get localized description for this permission based on permission name/key
  String getDescription(String locale) {
    final descriptions = _permissionDescriptions[name];
    if (descriptions == null) return '';

    switch (locale.toLowerCase()) {
      case 'fa':
        return descriptions['fa'] ?? descriptions['en'] ?? '';
      case 'ps':
      case 'pa':
        return descriptions['ps'] ?? descriptions['en'] ?? '';
      case 'en':
      default:
        return descriptions['en'] ?? '';
    }
  }

  /// Permission labels in all languages (FA, PS, EN)
  static final Map<String, Map<String, String>> permissionLabels = {
    ...transityPermissionLabels,
    'party.view': {
      'en': 'View Parties',
      'fa': 'مشاهده اشخاص / شرکت\u200cها',
      'ps': 'د اشخاصو / شرکتونو لید',
    },
    'party.create': {
      'en': 'Create Party',
      'fa': 'ایجاد شخص / شرکت',
      'ps': 'شخص / شرکت جوړول',
    },
    'party.edit': {
      'en': 'Edit Party',
      'fa': 'ویرایش شخص / شرکت',
      'ps': 'شخص / شرکت سمول',
    },
    'party.delete': {
      'en': 'Delete Party',
      'fa': 'حذف شخص / شرکت',
      'ps': 'شخص / شرکت ړنګول',
    },
    'party_role.manage': {
      'en': 'Manage Party Roles',
      'fa': 'مدیریت نقش\u200cهای تجاری',
      'ps': 'سوداګریز رولونه اداره کول',
    },
    'party.self.view': {
      'en': 'View Linked Party',
      'fa': 'مشاهده شخص / شرکت مرتبط',
      'ps': 'تړلی شخص / شرکت لیدل',
    },
    'account.self.view': {
      'en': 'View Linked Party Account',
      'fa': 'مشاهده حساب شخص / شرکت مرتبط',
      'ps': 'د تړلي شخص / شرکت حساب لیدل',
    },

    // Customer permissions
    'customer.view': {
      'en': 'View Customers',
      'fa': 'مشاهده مشتریان',
      'ps': 'د پیرودونکو لید',
    },
    'customer.create': {
      'en': 'Create Customer',
      'fa': 'ایجاد مشتری',
      'ps': 'پیرودونکی جوړول',
    },
    'customer.edit': {
      'en': 'Edit Customer',
      'fa': 'ویرایش مشتری',
      'ps': 'پیرودونکی سمول',
    },
    'customer.delete': {
      'en': 'Delete Customer',
      'fa': 'حذف مشتری',
      'ps': 'پیرودونکی ړنګول',
    },
    // Product permissions
    'product.view': {
      'en': 'View Products',
      'fa': 'مشاهده محصولات',
      'ps': 'د محصولاتو لید',
    },
    'product.create': {
      'en': 'Create Product',
      'fa': 'ایجاد محصول',
      'ps': 'محصول جوړول',
    },
    'product.edit': {
      'en': 'Edit Product',
      'fa': 'ویرایش محصول',
      'ps': 'محصول سمول',
    },
    'product.delete': {
      'en': 'Delete Product',
      'fa': 'حذف محصول',
      'ps': 'محصول ړنګول',
    },
    // Sale permissions
    'sale.view': {
      'en': 'View Sales',
      'fa': 'مشاهده فروشات',
      'ps': 'د پلور لید',
    },
    'sale.create': {
      'en': 'Create Sale',
      'fa': 'ایجاد فروش',
      'ps': 'پلور جوړول',
    },
    'sale.edit': {'en': 'Edit Sale', 'fa': 'ویرایش فروش', 'ps': 'پلور سمول'},
    'sale.delete': {'en': 'Delete Sale', 'fa': 'حذف فروش', 'ps': 'پلور ړنګول'},
    // Purchase permissions
    'purchase.view': {
      'en': 'View Purchases',
      'fa': 'مشاهده خریدها',
      'ps': 'د پیرود لید',
    },
    'purchase.create': {
      'en': 'Create Purchase',
      'fa': 'ایجاد خرید',
      'ps': 'پیرود جوړول',
    },
    'purchase.edit': {
      'en': 'Edit Purchase',
      'fa': 'ویرایش خرید',
      'ps': 'پیرود سمول',
    },
    'purchase.delete': {
      'en': 'Delete Purchase',
      'fa': 'حذف خرید',
      'ps': 'پیرود ړنګول',
    },
    // Receive permissions
    'receive.view': {
      'en': 'View Receives',
      'fa': 'مشاهده دریافتی‌ها',
      'ps': 'د رسایدو لید',
    },
    'receive.create': {
      'en': 'Create Receive',
      'fa': 'ایجاد دریافت',
      'ps': 'رساید جوړول',
    },
    'receive.edit': {
      'en': 'Edit Receive',
      'fa': 'ویرایش دریافت',
      'ps': 'رساید سمول',
    },
    'receive.delete': {
      'en': 'Delete Receive',
      'fa': 'حذف دریافت',
      'ps': 'رساید ړنګول',
    },
    // Payment permissions
    'payment.view': {
      'en': 'View Payments',
      'fa': 'مشاهده پرداخت‌ها',
      'ps': 'د تادیو لید',
    },
    'payment.create': {
      'en': 'Create Payment',
      'fa': 'ایجاد پرداخت',
      'ps': 'تادیه جوړول',
    },
    'payment.edit': {
      'en': 'Edit Payment',
      'fa': 'ویرایش پرداخت',
      'ps': 'تادیه سمول',
    },
    'payment.delete': {
      'en': 'Delete Payment',
      'fa': 'حذف پرداخت',
      'ps': 'تادیه ړنګول',
    },
    // Expense permissions
    'expense.view': {
      'en': 'View Expenses',
      'fa': 'مشاهده هزینه‌ها',
      'ps': 'د لګښتونو لید',
    },
    'expense.create': {
      'en': 'Create Expense',
      'fa': 'ایجاد هزینه',
      'ps': 'لګښت جوړول',
    },
    'expense.edit': {
      'en': 'Edit Expense',
      'fa': 'ویرایش هزینه',
      'ps': 'لګښت سمول',
    },
    'expense.delete': {
      'en': 'Delete Expense',
      'fa': 'حذف هزینه',
      'ps': 'لګښت ړنګول',
    },
    // Setting permissions
    'setting.view': {
      'en': 'View Settings',
      'fa': 'مشاهده تنظیمات',
      'ps': 'د تنظیماتو لید',
    },
    'setting.create': {
      'en': 'Create Setting',
      'fa': 'ایجاد تنظیم',
      'ps': 'تنظیم جوړول',
    },
    'setting.edit': {
      'en': 'Edit Setting',
      'fa': 'ویرایش تنظیم',
      'ps': 'تنظیم سمول',
    },
    'setting.delete': {
      'en': 'Delete Setting',
      'fa': 'حذف تنظیم',
      'ps': 'تنظیم ړنګول',
    },
    // Creditor permissions
    'creditor.view': {
      'en': 'View Creditors',
      'fa': 'مشاهده طلبکاران',
      'ps': 'د طلبګارانو لید',
    },
    'creditor.create': {
      'en': 'Create Creditor',
      'fa': 'ایجاد طلبکار',
      'ps': 'طلبکار جوړول',
    },
    'creditor.edit': {
      'en': 'Edit Creditor',
      'fa': 'ویرایش طلبکار',
      'ps': 'طلبکار سمول',
    },
    'creditor.delete': {
      'en': 'Delete Creditor',
      'fa': 'حذف طلبکار',
      'ps': 'طلبکار ړنګول',
    },
    // Debtor permissions
    'debtor.view': {
      'en': 'View Debtors',
      'fa': 'مشاهده بدهکاران',
      'ps': 'د پوروړو لید',
    },
    'debtor.create': {
      'en': 'Create Debtor',
      'fa': 'ایجاد بدهکار',
      'ps': 'پوروړی جوړول',
    },
    'debtor.edit': {
      'en': 'Edit Debtor',
      'fa': 'ویرایش بدهکار',
      'ps': 'پوروړی سمول',
    },
    'debtor.delete': {
      'en': 'Delete Debtor',
      'fa': 'حذف بدهکار',
      'ps': 'پوروړی ړنګول',
    },
    // Report permissions
    'report.journal': {
      'en': 'Display Journal',
      'fa': 'نمایش روزنامچه',
      'ps': 'روزنامچه ښودل',
    },
    'report.home': {'en': 'Display Home', 'fa': 'نمایش خانه', 'ps': 'کور ښودل'},
    'report.daily_profit': {
      'en': 'Daily Profit',
      'fa': 'سود روزانه',
      'ps': 'ورځني ګټه',
    },
    'report.complete_report': {
      'en': 'Complete Report',
      'fa': 'گزارش کامل',
      'ps': 'کامل راپور',
    },
    // Personal account permissions
    'personal_account.view': {
      'en': 'View Personal Account',
      'fa': 'مشاهده حساب شخصی',
      'ps': 'د شخصي حساب لید',
    },
    'personal_account.create': {
      'en': 'Create Personal Account',
      'fa': 'ایجاد حساب شخصی',
      'ps': 'شخصي حساب جوړول',
    },
    'personal_account.edit': {
      'en': 'Edit Personal Account',
      'fa': 'ویرایش حساب شخصی',
      'ps': 'شخصي حساب سمول',
    },
    'personal_account.delete': {
      'en': 'Delete Personal Account',
      'fa': 'حذف حساب شخصی',
      'ps': 'شخصي حساب ړنګول',
    },
  };

  /// Permission descriptions in all languages (FA, PS, EN)
  static const Map<String, Map<String, String>> _permissionDescriptions = {
    'notification.view': {
      'en': 'Open the notification inbox.',
      'fa': 'دسترسی به صفحه اعلانات.',
      'ps': 'د خبرتیاوو پاڼه پرانیزئ.',
    },
    'notification.receive_financial': {
      'en': 'Receive authorized financial alerts; does not grant document access.',
      'fa': 'دریافت اعلان‌های مالی مجاز؛ بدون اعطای دسترسی به سند.',
      'ps': 'مجازې مالي خبرتیاوې ترلاسه کول؛ د سند اجازه نه ورکوي.',
    },
    'notification.receive_hawala': {
      'en': 'Receive authorized inter-branch hawala alerts.',
      'fa': 'دریافت اعلان‌های مجاز حواله میان شعبات.',
      'ps': 'د څانګو ترمنځ مجازې حوالې خبرتیاوې ترلاسه کول.',
    },
    'notification.view_details': {
      'en': 'Allow financial details in alerts only with existing document access.',
      'fa': 'نمایش جزئیات مالی اعلان فقط با صلاحیت قبلی سند.',
      'ps': 'د مالي خبرتیا جزیات یوازې د سند له موجودې اجازې سره.',
    },
    // Customer permissions
    'customer.view': {
      'en': 'Allow viewing customer information and details',
      'fa': 'اجازه مشاهده اطلاعات و جزئیات مشتریان',
      'ps': 'د پیرودونکو معلوماتو او تفصیلاتو لیدلو اجازه',
    },
    'customer.create': {
      'en': 'Allow creating new customer records',
      'fa': 'اجازه ایجاد سوابق جدید مشتری',
      'ps': 'د نوی پیرودونکي سوابق جوړولو اجازه',
    },
    'customer.edit': {
      'en': 'Allow editing existing customer information',
      'fa': 'اجازه ویرایش اطلاعات موجود مشتری',
      'ps': 'د موجود پیرودونکي معلوماتو سمولو اجازه',
    },
    'customer.delete': {
      'en': 'Allow deleting customer records',
      'fa': 'اجازه حذف سوابق مشتری',
      'ps': 'د پیرودونکي سوابقو ړنګولو اجازه',
    },
    // Product permissions
    'product.view': {
      'en': 'Allow viewing product information and inventory',
      'fa': 'اجازه مشاهده اطلاعات محصولات و موجودی',
      'ps': 'د محصولاتو معلوماتو او موجودي لیدلو اجازه',
    },
    'product.create': {
      'en': 'Allow creating new product records',
      'fa': 'اجازه ایجاد سوابق جدید محصول',
      'ps': 'د نوی محصول سوابق جوړولو اجازه',
    },
    'product.edit': {
      'en': 'Allow editing existing product information',
      'fa': 'اجازه ویرایش اطلاعات موجود محصول',
      'ps': 'د موجود محصول معلوماتو سمولو اجازه',
    },
    'product.delete': {
      'en': 'Allow deleting product records',
      'fa': 'اجازه حذف سوابق محصول',
      'ps': 'د محصول سوابقو ړنګولو اجازه',
    },
    // Sale permissions
    'sale.view': {
      'en': 'Allow viewing sales records and transactions',
      'fa': 'اجازه مشاهده سوابق فروش و تراکنش‌ها',
      'ps': 'د پلور سوابقو او راکړې ورکړې لیدلو اجازه',
    },
    'sale.create': {
      'en': 'Allow creating new sales transactions',
      'fa': 'اجازه ایجاد تراکنش‌های فروش جدید',
      'ps': 'د نوی پلور راکړې ورکړې جوړولو اجازه',
    },
    'sale.edit': {
      'en': 'Allow editing existing sales records',
      'fa': 'اجازه ویرایش سوابق فروش موجود',
      'ps': 'د موجود پلور سوابقو سمولو اجازه',
    },
    'sale.delete': {
      'en': 'Allow deleting sales records',
      'fa': 'اجازه حذف سوابق فروش',
      'ps': 'د پلور سوابقو ړنګولو اجازه',
    },
    // Purchase permissions
    'purchase.view': {
      'en': 'Allow viewing purchase records and transactions',
      'fa': 'اجازه مشاهده سوابق خرید و تراکنش‌ها',
      'ps': 'د پیرود سوابقو او راکړې ورکړې لیدلو اجازه',
    },
    'purchase.create': {
      'en': 'Allow creating new purchase transactions',
      'fa': 'اجازه ایجاد تراکنش‌های خرید جدید',
      'ps': 'د نوی پیرود راکړې ورکړې جوړولو اجازه',
    },
    'purchase.edit': {
      'en': 'Allow editing existing purchase records',
      'fa': 'اجازه ویرایش سوابق خرید موجود',
      'ps': 'د موجود پیرود سوابقو سمولو اجازه',
    },
    'purchase.delete': {
      'en': 'Allow deleting purchase records',
      'fa': 'اجازه حذف سوابق خرید',
      'ps': 'د پیرود سوابقو ړنګولو اجازه',
    },
    // Receive permissions
    'receive.view': {
      'en': 'Allow viewing receive records and transactions',
      'fa': 'اجازه مشاهده سوابق دریافت و تراکنش‌ها',
      'ps': 'د رسایدو سوابقو او راکړې ورکړې لیدلو اجازه',
    },
    'receive.create': {
      'en': 'Allow creating new receive transactions',
      'fa': 'اجازه ایجاد تراکنش‌های دریافت جدید',
      'ps': 'د نوی رساید راکړې ورکړې جوړولو اجازه',
    },
    'receive.edit': {
      'en': 'Allow editing existing receive records',
      'fa': 'اجازه ویرایش سوابق دریافت موجود',
      'ps': 'د موجود رساید سوابقو سمولو اجازه',
    },
    'receive.delete': {
      'en': 'Allow deleting receive records',
      'fa': 'اجازه حذف سوابق دریافت',
      'ps': 'د رسایدو سوابقو ړنګولو اجازه',
    },
    // Payment permissions
    'payment.view': {
      'en': 'Allow viewing payment records and transactions',
      'fa': 'اجازه مشاهده سوابق پرداخت و تراکنش‌ها',
      'ps': 'د تادیو سوابقو او راکړې ورکړې لیدلو اجازه',
    },
    'payment.create': {
      'en': 'Allow creating new payment transactions',
      'fa': 'اجازه ایجاد تراکنش‌های پرداخت جدید',
      'ps': 'د نوی تادیه راکړې ورکړې جوړولو اجازه',
    },
    'payment.edit': {
      'en': 'Allow editing existing payment records',
      'fa': 'اجازه ویرایش سوابق پرداخت موجود',
      'ps': 'د موجود تادیه سوابقو سمولو اجازه',
    },
    'payment.delete': {
      'en': 'Allow deleting payment records',
      'fa': 'اجازه حذف سوابق پرداخت',
      'ps': 'د تادیو سوابقو ړنګولو اجازه',
    },
    // Expense permissions
    'expense.view': {
      'en': 'Allow viewing expense records and details',
      'fa': 'اجازه مشاهده سوابق هزینه و جزئیات',
      'ps': 'د لګښتونو سوابقو او تفصیلاتو لیدلو اجازه',
    },
    'expense.create': {
      'en': 'Allow creating new expense records',
      'fa': 'اجازه ایجاد سوابق هزینه جدید',
      'ps': 'د نوی لګښت سوابق جوړولو اجازه',
    },
    'expense.edit': {
      'en': 'Allow editing existing expense records',
      'fa': 'اجازه ویرایش سوابق هزینه موجود',
      'ps': 'د موجود لګښت سوابقو سمولو اجازه',
    },
    'expense.delete': {
      'en': 'Allow deleting expense records',
      'fa': 'اجازه حذف سوابق هزینه',
      'ps': 'د لګښتونو سوابقو ړنګولو اجازه',
    },
    // Setting permissions
    'setting.view': {
      'en': 'Allow viewing system settings and configurations',
      'fa': 'اجازه مشاهده تنظیمات و پیکربندی سیستم',
      'ps': 'د سیسټم تنظیماتو او ترتیب لیدلو اجازه',
    },
    'setting.create': {
      'en': 'Allow creating new system settings',
      'fa': 'اجازه ایجاد تنظیمات جدید سیستم',
      'ps': 'د نوی سیسټم تنظیماتو جوړولو اجازه',
    },
    'setting.edit': {
      'en': 'Allow editing existing system settings',
      'fa': 'اجازه ویرایش تنظیمات موجود سیستم',
      'ps': 'د موجود سیسټم تنظیماتو سمولو اجازه',
    },
    'setting.delete': {
      'en': 'Allow deleting system settings',
      'fa': 'اجازه حذف تنظیمات سیستم',
      'ps': 'د سیسټم تنظیماتو ړنګولو اجازه',
    },
    // Creditor permissions
    'creditor.view': {
      'en': 'Allow viewing creditor information and balances',
      'fa': 'اجازه مشاهده اطلاعات طلبکاران و موجودی',
      'ps': 'د طلبګارانو معلوماتو او بیلانس لیدلو اجازه',
    },
    'creditor.create': {
      'en': 'Allow creating new creditor records',
      'fa': 'اجازه ایجاد سوابق جدید طلبکار',
      'ps': 'د نوی طلبکار سوابق جوړولو اجازه',
    },
    'creditor.edit': {
      'en': 'Allow editing existing creditor information',
      'fa': 'اجازه ویرایش اطلاعات موجود طلبکار',
      'ps': 'د موجود طلبکار معلوماتو سمولو اجازه',
    },
    'creditor.delete': {
      'en': 'Allow deleting creditor records',
      'fa': 'اجازه حذف سوابق طلبکار',
      'ps': 'د طلبکار سوابقو ړنګولو اجازه',
    },
    // Debtor permissions
    'debtor.view': {
      'en': 'Allow viewing debtor information and balances',
      'fa': 'اجازه مشاهده اطلاعات بدهکاران و موجودی',
      'ps': 'د پوروړو معلوماتو او بیلانس لیدلو اجازه',
    },
    'debtor.create': {
      'en': 'Allow creating new debtor records',
      'fa': 'اجازه ایجاد سوابق جدید بدهکار',
      'ps': 'د نوی پوروړی سوابق جوړولو اجازه',
    },
    'debtor.edit': {
      'en': 'Allow editing existing debtor information',
      'fa': 'اجازه ویرایش اطلاعات موجود بدهکار',
      'ps': 'د موجود پوروړی معلوماتو سمولو اجازه',
    },
    'debtor.delete': {
      'en': 'Allow deleting debtor records',
      'fa': 'اجازه حذف سوابق بدهکار',
      'ps': 'د پوروړی سوابقو ړنګولو اجازه',
    },
    // Report permissions
    'report.journal': {
      'en': 'Allow viewing journal entries and accounting records',
      'fa': 'اجازه مشاهده روزنامچه و سوابق حسابداری',
      'ps': 'د ژورنال تاریخچو او حسابداري سوابقو لیدلو اجازه',
    },
    'report.home': {
      'en': 'Allow viewing home dashboard and summary',
      'fa': 'اجازه مشاهده داشبورد خانه و خلاصه',
      'ps': 'د کور ډشبورډ او لنډیز لیدلو اجازه',
    },
    'report.daily_profit': {
      'en': 'Allow viewing daily profit reports',
      'fa': 'اجازه مشاهده گزارش سود روزانه',
      'ps': 'د ورځني ګټې راپورونو لیدلو اجازه',
    },
    'report.complete_report': {
      'en': 'Allow viewing complete business reports',
      'fa': 'اجازه مشاهده گزارش کامل تجارت',
      'ps': 'د کامل سوداګرۍ راپورونو لیدلو اجازه',
    },
    // Personal account permissions
    'personal_account.view': {
      'en': 'Allow viewing personal account information',
      'fa': 'اجازه مشاهده اطلاعات حساب شخصی',
      'ps': 'د شخصي حساب معلوماتو لیدلو اجازه',
    },
    'personal_account.create': {
      'en': 'Allow creating new personal account records',
      'fa': 'اجازه ایجاد سوابق جدید حساب شخصی',
      'ps': 'د نوی شخصي حساب سوابق جوړولو اجازه',
    },
    'personal_account.edit': {
      'en': 'Allow editing existing personal account information',
      'fa': 'اجازه ویرایش اطلاعات موجود حساب شخصی',
      'ps': 'د موجود شخصي حساب معلوماتو سمولو اجازه',
    },
    'personal_account.delete': {
      'en': 'Allow deleting personal account records',
      'fa': 'اجازه حذف سوابق حساب شخصی',
      'ps': 'د شخصي حساب سوابقو ړنګولو اجازه',
    },
  };

  /// Create PermissionItem from API data
  factory PermissionItem.fromJson(Map<String, dynamic> json) {
    // Map module to category
    final category = _mapModuleToCategory(json['module'] as String? ?? '');

    return PermissionItem(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      module: json['module'] as String? ?? '',
      action: json['action'] as String? ?? '',
      category: category,
    );
  }

  /// Map module name to PermissionCategory
  static PermissionCategory _mapModuleToCategory(String module) {
    switch (module.toLowerCase()) {
      case 'notification':
        return PermissionCategory.notification;
      case 'party':
        return PermissionCategory.party;
      case 'party_role':
        return PermissionCategory.party_role;
      case 'account':
        return PermissionCategory.account;
      case 'customer':
        return PermissionCategory.customer;
      case 'product':
        return PermissionCategory.product;
      case 'sale':
        return PermissionCategory.sale;
      case 'purchase':
        return PermissionCategory.purchase;
      case 'receive':
        return PermissionCategory.receive;
      case 'payment':
        return PermissionCategory.payment;
      case 'expense':
        return PermissionCategory.expense;
      case 'setting':
        return PermissionCategory.setting;
      case 'creditor':
        return PermissionCategory.creditor;
      case 'debtor':
        return PermissionCategory.debtor;
      case 'report':
        return PermissionCategory.report;
      case 'personal_account':
        return PermissionCategory.personal_account;
      default:
        return PermissionCategory.setting;
    }
  }
}
