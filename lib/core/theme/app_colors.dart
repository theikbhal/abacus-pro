import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFF6C3FE8);
  static const primaryLight = Color(0xFF9B7EFF);
  static const primaryDark = Color(0xFF3D1E96);
  static const secondary = Color(0xFFFF6B9D);
  static const secondaryLight = Color(0xFFFF9EC7);
  static const accent = Color(0xFF00D4AA);
  static const accentLight = Color(0xFF5CFFD8);

  static const background = Color(0xFF0F0A2E);
  static const surface = Color(0xFF1A1046);
  static const surfaceLight = Color(0xFF252060);
  static const card = Color(0xFF221A50);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB8B0D4);
  static const textHint = Color(0xFF6A6190);

  static const success = Color(0xFF00D4AA);
  static const warning = Color(0xFFFFB84D);
  static const error = Color(0xFFFF4757);
  static const info = Color(0xFF4DABFF);

  static const gold = Color(0xFFFFD700);
  static const silver = Color(0xFFC0C0C0);
  static const bronze = Color(0xFFCD7F32);

  static const streakOrange = Color(0xFFFF8C00);
  static const xpPurple = Color(0xFFB44DFF);

  static const abacusFrame = Color(0xFF8B6B3F);
  static const abacusRod = Color(0xFFA0845C);
  static const abacusBeadEarth = Color(0xFFFF6B9D);
  static const abacusBeadHeaven = Color(0xFF4DABFF);
  static const abacusBeadEarthShadow = Color(0xFFCC4470);
  static const abacusBeadHeavenShadow = Color(0xFF3388CC);

  static const gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const gradientSunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const gradientOcean = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  static const gradientGold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, Color(0xFFFF8C00)],
  );

  static const gradientBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0F0A2E), Color(0xFF1A1046), Color(0xFF0F0A2E)],
  );
}
