import 'package:flutter/material.dart';

import '../colorconstant.dart';

ThemeData light = ThemeData(
  fontFamily: 'Poppins',
  primaryColor: AppColors.kPrimaryDark,
  secondaryHeaderColor: AppColors.kPrimaryDark,
  scaffoldBackgroundColor: AppColors.kOffWhite,
  disabledColor: const Color(0xFFA0A4A8),
  brightness: Brightness.light,
  useMaterial3: true,
  hintColor: AppColors.kGrey,
  cardColor: AppColors.kWhite,
  // textButtonTheme: TextButtonThemeData(
  //   style: TextButton.styleFrom(foregroundColor: AppColors.kPrimary),
  // ),
  // elevatedButtonTheme: ElevatedButtonThemeData(
  //   style: ElevatedButton.styleFrom(
  //     foregroundColor: AppColors.kWhite,
  //     backgroundColor: AppColors.kPrimary,
  //   ),
  // ),
  appBarTheme: const AppBarTheme(
    color: AppColors.kPrimary,
    iconTheme: IconThemeData(color: AppColors.kWhite),
    titleTextStyle: TextStyle(
      color: AppColors.kWhite,
      fontFamily: 'Poppins',
      fontSize: 20,
    ),
  ),
  // inputDecorationTheme: InputDecorationTheme(
  //   filled: true,
  //   fillColor: AppColors.kGrey.withOpacity(0.1),
  //   enabledBorder: OutlineInputBorder(
  //     borderSide: const BorderSide(color: AppColors.kGrey),
  //     borderRadius: BorderRadius.circular(8),
  //   ),
  //   focusedBorder: OutlineInputBorder(
  //     borderSide: const BorderSide(color: AppColors.kPrimary),
  //     borderRadius: BorderRadius.circular(8),
  //   ),
  //   errorBorder: OutlineInputBorder(
  //     borderSide: const BorderSide(color: Colors.red),
  //     borderRadius: BorderRadius.circular(8),
  //   ),
  // ),
  colorScheme: ColorScheme.fromSwatch().copyWith(
    primary: AppColors.kPrimary,
    secondary: AppColors.kPrimary,
    error: const Color(0xFFE84D4F),
    brightness: Brightness.light, // Set this to match the brightness of the theme
  ),
);

ThemeData dark = ThemeData(
  fontFamily: 'Poppins',
  primaryColor: const Color(0xFFffbd5c),
  secondaryHeaderColor: const Color(0xFF010d75),
  disabledColor: const Color(0xFF6f7275),
  brightness: Brightness.dark,
  hintColor: const Color(0xFFbebebe),
  cardColor: Colors.black,
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: const Color(0xFFffbd5c)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.black,
      backgroundColor: const Color(0xFFffbd5c),
    ),
  ),
  appBarTheme: const AppBarTheme(
    color: Color(0xFF010d75),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontFamily: 'Poppins',
      fontSize: 20,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF6f7275).withOpacity(0.1),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Color(0xFF6f7275)),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Color(0xFFffbd5c)),
      borderRadius: BorderRadius.circular(8),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Color(0xFFdd3135)),
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  colorScheme: ColorScheme.fromSwatch().copyWith(
    primary: const Color(0xFFffbd5c),
    secondary: const Color(0xFFffbd5c),
    error: const Color(0xFFdd3135),
    brightness: Brightness.dark, // Set this to match the brightness of the theme
  ),
);
