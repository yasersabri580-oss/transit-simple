import 'package:dropdown_flutter/custom_dropdown.dart';
import 'package:flutter/material.dart';

extension CustomDropdownTheme on ThemeData {
  CustomDropdownDecoration get dropdownDecoration => CustomDropdownDecoration(
    closedFillColor: inputDecorationTheme.fillColor,
    expandedFillColor: inputDecorationTheme.fillColor,
    headerStyle: textTheme.bodyLarge,
    hintStyle: textTheme.bodyLarge?.copyWith(color: hintColor),
    listItemStyle: textTheme.bodyMedium,
    closedBorder: Border.all(
      width: 1.0,
      color: brightness == Brightness.dark
          ? const Color.fromARGB(137, 65, 64, 64)
          : Colors.white54,
    ),

    closedShadow: [
      BoxShadow(
        color: shadowColor.withOpacity(0.1),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
    searchFieldDecoration: SearchFieldDecoration(
      hintStyle: TextStyle(color: hintColor),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
