import 'package:flutter/material.dart';

/// MK Logo widget that displays the logo from image assets.
/// Shows the original icon colors without any tinting.
/// Use [variant] to select the appropriate logo for the background:
///   - 'icon' (default): Blue background icon (ikon.png)
///   - 'dark': Dark navy outline on transparent (for light backgrounds)
///   - 'white': White outline on transparent (for dark backgrounds)
class MKLogo extends StatelessWidget {
  final double size;
  final String variant;

  const MKLogo({
    super.key,
    this.size = 60,
    this.variant = 'icon',
    @Deprecated('Use variant instead') Color? color,
  });

  /// Convenience constructor for the white-outline variant (dark backgrounds)
  const MKLogo.white({super.key, this.size = 60}) : variant = 'white';

  /// Convenience constructor for the dark-outline variant (light backgrounds)
  const MKLogo.dark({super.key, this.size = 60}) : variant = 'dark';

  @override
  Widget build(BuildContext context) {
    String assetPath;
    switch (variant) {
      case 'white':
        assetPath = 'assets/images/mk_logo_white.png';
        break;
      case 'dark':
        assetPath = 'assets/images/mk_logo_dark.png';
        break;
      default:
        assetPath = 'assets/images/ikon.png';
    }

    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
