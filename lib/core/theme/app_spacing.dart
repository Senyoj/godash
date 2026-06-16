/// Spacing and border-radius token system for Godash.
/// Keeps layout consistent without magic numbers in widgets.
abstract final class AppSpacing {
  // ── Spacing scale ─────────────────────────────────────────────────────────────
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // ── Page / section padding ────────────────────────────────────────────────────
  static const double pagePadding = 24.0;
  static const double bottomNavHeight = 100.0; // clearance for floating nav bar

  // ── Border radii ─────────────────────────────────────────────────────────────
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  static const double radiusXxl = 32.0;
  static const double radiusFull = 999.0; // pill shape
}
