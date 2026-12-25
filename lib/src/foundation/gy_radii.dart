/// Corner radii matching the Relics visual spec.
///
/// These values are applied as superellipse squircles unless a component is
/// explicitly circular.
class GyRadii {
  const GyRadii._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double xxl = 34;

  static const double container = 34;
  static const double card = 30;
  static const double listGroup = 28;
  static const double textField = 16;
  static const double chip = 13;
  static const double tag = 9;
  static const double iconBox = 13;

  static const double buttonSm = 12;
  static const double buttonMd = 15;
  static const double buttonLg = 18;

  static const double iconButtonSm = 13;
  static const double iconButtonMd = 17;
  static const double iconButtonLg = 21;

  static const double iconButtonCircleSm = 12;
  static const double iconButtonCircleMd = 15;
  static const double iconButtonCircleLg = 18;

  /// Squircle avatars use ~36% of their size as the corner radius.
  static double avatarSquircle(double size) => size * 0.36;
}
