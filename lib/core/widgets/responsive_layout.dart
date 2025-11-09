import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 768;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 768 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // If we have desktop layout and screen is desktop-sized
    if (size.width >= 1200) {
      return desktop ?? tablet ?? mobile;
    }
    // If we have tablet layout and screen is tablet-sized
    else if (size.width >= 768) {
      return tablet ?? mobile;
    }
    // Default to mobile layout
    else {
      return mobile;
    }
  }
}

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine max width based on screen size
    double containerMaxWidth = maxWidth ?? _getMaxWidth(screenWidth);

    return Center(
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: containerMaxWidth),
        padding: padding ?? _getPadding(screenWidth),
        child: child,
      ),
    );
  }

  double _getMaxWidth(double screenWidth) {
    if (screenWidth >= 1200) {
      return 800; // Desktop: constrained width for better readability
    } else if (screenWidth >= 768) {
      return 600; // Tablet: moderately constrained
    } else {
      return double.infinity; // Mobile: full width
    }
  }

  EdgeInsetsGeometry _getPadding(double screenWidth) {
    if (screenWidth >= 1200) {
      return const EdgeInsets.all(32); // Desktop: more padding
    } else if (screenWidth >= 768) {
      return const EdgeInsets.all(24); // Tablet: moderate padding
    } else {
      return const EdgeInsets.all(16); // Mobile: compact padding
    }
  }
}
