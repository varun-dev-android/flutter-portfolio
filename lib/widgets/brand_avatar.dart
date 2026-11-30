import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/portfolio_data.dart';

/// The brand mark used next to the name: the profile photo in a coral-to-
/// peach ring with a small mint "available" dot. Falls back to initials if
/// the photo cannot load.
class BrandAvatar extends StatelessWidget {
  const BrandAvatar({super.key, this.size = 40, this.glow = false});

  final double size;

  /// Adds a soft coral glow, used for the nav bar's hover state.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final Color ring = Theme.of(context).scaffoldBackgroundColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.065),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brand.withValues(alpha: glow ? 0.5 : 0.22),
            blurRadius: glow ? 18 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
              child: ClipOval(
                child: Image.asset(
                  PortfolioData.avatarAsset,
                  fit: BoxFit.cover,
                  cacheWidth: (size * 3).round(),
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.brand,
                    alignment: Alignment.center,
                    child: Text(
                      'AS',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w700,
                        fontSize: size * 0.34,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -size * 0.02,
            bottom: -size * 0.02,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMint,
                border: Border.all(color: ring, width: size * 0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
