# Permission Module — Localization Keys

Add the following keys to your `.arb` files (en / fa / ps).

| Key                             | English                                  | Farsi (fa)                              | Pashto (ps)                          |
|---------------------------------|------------------------------------------|-----------------------------------------|--------------------------------------|
| `rolePermissions`               | Role Permissions                         | مجوزهای نقش                             | د رول اجازتونه                       |
| `roles`                         | Roles                                    | نقش‌ها                                   | رولونه                               |
| `permissions`                   | Permissions                              | مجوزات                                  | اجازتونه                             |
| `userRoles`                     | User Roles                               | نقش‌های کاربر                            | د کاربر رولونه                       |
| `selectRole`                    | Select Role                              | انتخاب نقش                              | رول غوره کړئ                         |
| `selectUser`                    | Select User                              | انتخاب کاربر                            | کاربر غوره کړئ                       |
| `selectRoleToManagePermissions` | Select a role to manage its permissions  | نقشی انتخاب کنید تا مجوزات آن را مدیریت کنید | رول وټاکئ ترڅو مجوزات یې اداره کړئ |
| `selectUserToManageRoles`       | Select a user to manage roles            | کاربری انتخاب کنید تا نقش‌های آن را مدیریت کنید | کاربر وټاکئ ترڅو رولونه یې اداره کړئ |
| `noPermissionsFound`            | No permissions found                     | مجوزی یافت نشد                          | هیڅ اجازه ونه موندله                |
| `noRolesFound`                  | No roles found                           | نقشی یافت نشد                           | هیڅ رول ونه موندل شو                |
| `permissionAssignedSuccess`     | Permission assigned successfully         | مجوز با موفقیت اختصاص یافت              | اجازه بریالۍ سره ورکړل شوه           |
| `permissionRemovedSuccess`      | Permission removed successfully          | مجوز با موفقیت حذف شد                   | اجازه بریالۍ سره لرې شوه             |
| `roleAssignedSuccess`           | Role assigned successfully               | نقش با موفقیت اختصاص یافت               | رول بریالۍ سره ورکړل شو              |
| `roleRemovedSuccess`            | Role removed successfully                | نقش با موفقیت حذف شد                    | رول بریالۍ سره لرې شو                |
| `search`                        | Search                                   | جستجو                                   | لټون                                 |
| `enterUserId`                   | Enter user ID                            | شناسه کاربر را وارد کنید                 | د کاربر ID دننه کړئ                  |
| `refresh`                       | Refresh                                  | بارگذاری مجدد                           | تازه کول                             |

## Replacing hardcoded strings in generated files

Search for comments like `// context.l10n.X` in the generated files and replace:

```dart
// Before (hardcoded)
const Text('Roles & Permissions')
// After
Text(context.l10n.rolePermissions)

// Before
// ToastKit.success(context.l10n.permissionAssignedSuccess)
// After
ToastKit.success(context.l10n.permissionAssignedSuccess);
```
