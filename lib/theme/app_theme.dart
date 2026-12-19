import 'dart:math' as math;
import 'package:flutter/material.dart';

class AppTheme {
  // لوحة الألوان المطابقة للتصميم المرجعي
  static const Color primaryGreen = Color(0xFF0B4B33);
  static const Color emeraldMid = Color(0xFF146345);
  static const Color darkGreen = Color(0xFF071D15);
  static const Color gold = Color(0xFFC5A059);
  static const Color lightGold = Color(0xFFEBD396);
  static const Color mushafPaper = Color(0xFFF7F5EE);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF10281F);

  static const LinearGradient emeraldGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF0B4B33), Color(0xFF156949)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFC5A059), Color(0xFFE5C585)],
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: mushafPaper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: Brightness.light,
      primary: primaryGreen,
      secondary: gold,
      surface: mushafPaper,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryGreen,
      foregroundColor: lightGold,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 12,
      indicatorColor: gold.withValues(alpha: 0.22),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? primaryGreen : Colors.grey.shade600,
        );
      }),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: darkGreen,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: Brightness.dark,
      primary: primaryGreen,
      secondary: gold,
      surface: darkSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkGreen,
      foregroundColor: lightGold,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: lightGold,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: darkSurface,
      indicatorColor: gold.withValues(alpha: 0.25),
    ),
  );

  // بطاقة التصميم المرجعي الناعمة بإطار ذهبي رفيع وظل خفيف
  static BoxDecoration ornateFrame({required bool isDark}) {
    return BoxDecoration(
      color: isDark ? darkSurface : cardLight,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: gold.withValues(alpha: isDark ? 0.35 : 0.45),
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.3)
              : const Color(0xFF0B4B33).withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // بطاقة خضراء داكنة فاخرة (مثل بطاقة متابعة الحفظ والآية في التفسير)
  static BoxDecoration emeraldCardDecoration() {
    return BoxDecoration(
      gradient: emeraldGradient,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: gold.withValues(alpha: 0.5), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0B4B33).withValues(alpha: 0.25),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}

// فاصل زخرفي ذهبي يتوسطه شكل معين (موجود في كل شاشات التصميم المرجعي)
class GoldOrnamentDivider extends StatelessWidget {
  final double width;
  const GoldOrnamentDivider({super.key, this.width = 160});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppTheme.gold.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.gold.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// الهيدر المنحني المزخرف بنقوش إسلامية هندسية (العنصر المميز للتصميم المرجعي)
class IslamicCurvedHeader extends StatelessWidget {
  final Widget child;
  final double? height;

  const IslamicCurvedHeader({
    super.key,
    required this.child,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: AppTheme.emeraldGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.gold.withValues(alpha: 0.7),
            width: 2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B4B33).withValues(alpha: 0.25),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _IslamicPatternPainter(),
              ),
            ),
            SafeArea(
              bottom: false,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.lightGold.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const step = 48.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        canvas.drawCircle(Offset(x, y), step * 0.45, paint);
        final rect = Rect.fromCenter(
          center: Offset(x, y),
          width: step * 0.65,
          height: step * 0.65,
        );
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(math.pi / 4);
        canvas.translate(-x, -y);
        canvas.drawRect(rect, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
