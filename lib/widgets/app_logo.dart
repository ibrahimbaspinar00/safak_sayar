import 'package:flutter/material.dart';

import '../config/app_assets.dart';
import '../theme/app_theme_tokens.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 56,
    this.framed = true,
    this.padding = 8,
  });

  final double size;
  final bool framed;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;

    final logoImage = Image.asset(
      AppAssets.logo,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (!framed) {
      return logoImage;
    }

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: tokens.badgeBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: logoImage,
    );
  }
}
