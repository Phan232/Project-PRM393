import 'package:flutter/material.dart';

class NotificationHelper {
  /// Hiển thị thông báo banner từ trên xuống với animation mượt
  /// [message]: Nội dung thông báo
  /// [type]: Loại thông báo (success, error, warning, info)
  static void show(
    BuildContext context,
    String message, {
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Kiểm tra context còn mounted không
    if (!context.mounted) return;
    
    final color = _getColorForType(type);
    final icon = _getIconForType(type);

    ScaffoldMessenger.of(context).clearMaterialBanners();
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        backgroundColor: color,
        elevation: 4,
        shadowColor: Colors.black26,
        content: Row(
          children: [
            // Icon với animation scale
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
            ),
            const SizedBox(width: 12),
            // Text với fade animation
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 10 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Nút đóng với hover effect
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );

    // Tự động ẩn sau [duration] với animation
    Future.delayed(duration, () {
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
      }
    });
  }

  /// Hiển thị thông báo thành công
  static void success(BuildContext context, String message) {
    show(context, message, type: NotificationType.success);
  }

  /// Hiển thị thông báo lỗi
  static void error(BuildContext context, String message) {
    show(context, message, type: NotificationType.error, duration: const Duration(seconds: 4));
  }

  /// Hiển thị thông báo cảnh báo
  static void warning(BuildContext context, String message) {
    show(context, message, type: NotificationType.warning);
  }

  /// Hiển thị thông báo thông tin
  static void info(BuildContext context, String message) {
    show(context, message, type: NotificationType.info);
  }

  static Color _getColorForType(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return const Color(0xFF10B981); // Green-500
      case NotificationType.error:
        return const Color(0xFFEF4444); // Red-500
      case NotificationType.warning:
        return const Color(0xFFF59E0B); // Amber-500
      case NotificationType.info:
        return const Color(0xFF3B82F6); // Blue-500
    }
  }

  static IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return Icons.check_circle_rounded;
      case NotificationType.error:
        return Icons.error_rounded;
      case NotificationType.warning:
        return Icons.warning_rounded;
      case NotificationType.info:
        return Icons.info_rounded;
    }
  }
}

enum NotificationType {
  success,
  error,
  warning,
  info,
}
