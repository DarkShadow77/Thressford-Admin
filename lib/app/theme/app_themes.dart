import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/fonts.dart';

class AppTheme {
  static ColorScheme lightScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
    surface: AppColors.white,
  );
  static ColorScheme darkScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.dark,
    surface: AppColors.dark,
  );
}

const _pageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  },
);

final lightTheme = ThemeData(
  brightness: Brightness.light,
  fontFamily: AppFonts.dmSans,
  colorScheme: AppTheme.lightScheme,
  // Keeps app bars from turning pink when content scrolls under them.
  appBarTheme: AppBarTheme(
    backgroundColor: AppTheme.lightScheme.surface,
    scrolledUnderElevation: 0,
  ),
  pageTransitionsTheme: _pageTransitions,
  useMaterial3: true,
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: AppFonts.dmSans,
  colorScheme: AppTheme.darkScheme,
  // Keeps app bars from turning pink when content scrolls under them.
  appBarTheme: AppBarTheme(
    backgroundColor: AppTheme.darkScheme.surface,
    scrolledUnderElevation: 0,
  ),
  pageTransitionsTheme: _pageTransitions,
  useMaterial3: true,
);
