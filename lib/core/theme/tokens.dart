import 'package:flutter/material.dart';

/// Design tokens — product spec §7 + wireframes.md §2/§10.
///
/// CONTRAST FIX (wireframes §10.2): white text on coral #FF7A59 is ~2.6:1 and
/// fails WCAG AA. Primary CTAs use deep-navy text on coral (~4.5:1, passes AA).
class AppColors {
  AppColors._();

  static const primary = Color(0xFF0B3C5D); // deep navy
  static const primary2 = Color(0xFF1D7A8C); // teal
  static const accent = Color(0xFFFF7A59); // coral CTA
  static const onAccent = Color(0xFF0B3C5D); // navy on coral — AA-compliant
  static const bg = Color(0xFFF7F8FA);
  static const bgDark = Color(0xFF0F172A);
  static const surface = Colors.white;
  static const text = Color(0xFF111827);
  static const textMuted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const chipBg = Color(0xFFEDEFF2);

  // Status colors (spec §7)
  static const active = Color(0xFF16A34A);
  static const underOffer = Color(0xFFF59E0B);
  static const sold = Color(0xFFDC2626);
  static const draft = Color(0xFF9CA3AF);

  // Soft tint backgrounds for badges/chips (avoids runtime opacity blends)
  static const activeBg = Color(0xFFE9F7EF);
  static const warnBg = Color(0xFFFEF3E2);
  static const dangerBg = Color(0xFFFDEAEA);
  static const neutralBg = Color(0xFFF1F2F4);
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

class AppRadius {
  AppRadius._();
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;
}

/// Type scale (Inter): 12 / 14 / 16 / 20 / 28 — spec §7.
class AppText {
  AppText._();
  static const caption = 12.0;
  static const body = 14.0;
  static const subtitle = 16.0;
  static const title = 20.0;
  static const display = 28.0;
}
