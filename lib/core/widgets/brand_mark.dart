import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final frameSize = compact ? 84.0 : 172.0;
    final outerRadius = compact ? 26.0 : 42.0;
    final innerRadius = compact ? 20.0 : 34.0;

    return Container(
      width: frameSize,
      height: frameSize,
      padding: EdgeInsets.all(compact ? 6 : 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(outerRadius),
        gradient: const LinearGradient(
          colors: [
            BrandTheme.panelSoft,
            BrandTheme.night,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: BrandTheme.cyan.withValues(alpha: 0.34),
        ),
        boxShadow: [
          BoxShadow(
            color: BrandTheme.mint.withValues(alpha: compact ? 0.16 : 0.2),
            blurRadius: compact ? 18 : 34,
            spreadRadius: compact ? 0 : 2,
          ),
          BoxShadow(
            color: BrandTheme.cyan.withValues(alpha: compact ? 0.12 : 0.18),
            blurRadius: compact ? 26 : 48,
            spreadRadius: compact ? 1 : 4,
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(innerRadius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(innerRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/branding/beeact_logo.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      BrandTheme.night.withValues(alpha: 0.02),
                      BrandTheme.night.withValues(alpha: compact ? 0.2 : 0.12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
