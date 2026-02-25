import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Widget logo aplikasi POSin
/// Logo ini dapat digunakan di splash screen, login screen, atau tempat lain
class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? primaryColor;
  final Color? accentColor;

  const AppLogo({
    super.key,
    this.size = 120.0,
    this.showText = true,
    this.primaryColor,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final primary = primaryColor ?? AppTheme.primaryColor;
    final accent = accentColor ?? AppTheme.accentColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo Icon
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primary, accent],
            ),
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.3),
                blurRadius: size * 0.2,
                offset: Offset(0, size * 0.1),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background pattern
              CustomPaint(
                size: Size(size, size),
                painter: _LogoPatternPainter(
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              // Main icon
              Icon(
                Icons.point_of_sale_rounded,
                size: size * 0.5,
                color: Colors.white,
              ),
              // Badge "in"
              Positioned(
                right: size * 0.05,
                bottom: size * 0.05,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size * 0.08,
                    vertical: size * 0.03,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(size * 0.1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'in',
                    style: TextStyle(
                      fontSize: size * 0.15,
                      fontWeight: FontWeight.bold,
                      color: primary,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showText) ...[
          SizedBox(height: size * 0.2),
          // App name
          Text(
            'POSin',
            style: TextStyle(
              fontSize: size * 0.3,
              fontWeight: FontWeight.bold,
              color: primary,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: size * 0.05),
          // Tagline
          Text(
            'Point of Sale Indonesia',
            style: TextStyle(
              fontSize: size * 0.12,
              color: Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
        ],
      ],
    );
  }
}

/// Custom painter untuk membuat pattern di background logo
class _LogoPatternPainter extends CustomPainter {
  final Color color;

  _LogoPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw grid pattern
    final spacing = size.width / 6;

    // Vertical lines
    for (int i = 1; i < 6; i++) {
      canvas.drawLine(
        Offset(spacing * i, spacing),
        Offset(spacing * i, size.height - spacing),
        paint,
      );
    }

    // Horizontal lines
    for (int i = 1; i < 6; i++) {
      canvas.drawLine(
        Offset(spacing, spacing * i),
        Offset(size.width - spacing, spacing * i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LogoPatternPainter oldDelegate) => false;
}

/// Animated version of AppLogo untuk splash screen
class AnimatedAppLogo extends StatefulWidget {
  final double size;
  final VoidCallback? onAnimationComplete;

  const AnimatedAppLogo({
    super.key,
    this.size = 120.0,
    this.onAnimationComplete,
  });

  @override
  State<AnimatedAppLogo> createState() => _AnimatedAppLogoState();
}

class _AnimatedAppLogoState extends State<AnimatedAppLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimation();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.8, curve: Curves.easeIn),
      ),
    );

    _rotationAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
  }

  void _startAnimation() {
    _controller.forward().then((_) {
      if (widget.onAnimationComplete != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          widget.onAnimationComplete?.call();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: AppLogo(size: widget.size),
            ),
          ),
        );
      },
    );
  }
}
