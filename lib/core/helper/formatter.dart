
class AppFormatter{
 static String? normalizePhoneToAfghanFormat(String raw) {
  // Remove all non-digit characters
  String digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
  
  if (digitsOnly.isEmpty) return null;
  
  // If the number starts with '93' (Afghanistan country code) and total length is 11 (93 + 9 digits)
  if (digitsOnly.startsWith('93') && digitsOnly.length == 11) {
    // Replace '93' with '0' → 10 digits
    return '0${digitsOnly.substring(2)}';
  }
  
  // If it already starts with '0' and has exactly 10 digits, keep as is
  if (digitsOnly.startsWith('0') && digitsOnly.length == 10) {
    return digitsOnly;
  }
  
  // If it has 9 digits and does NOT start with '0' (e.g., '792411172')
  if (digitsOnly.length == 9 && !digitsOnly.startsWith('0')) {
    return '0$digitsOnly';
  }
  
  // If it has 10 digits but starts with something else (e.g., '7924111720') – unlikely,
  // but we can force add leading 0 and drop last digit? Better to return null for invalid.
  // For safety, you may decide to return null or attempt to fix.
  
  return null; // Format not recognized
}
}