import 'package:flutter/material.dart';

class NotificationHelper {
  static OverlayEntry? _currentEntry;
  static GlobalKey<_ModernToastState>? _currentStateKey;

  /// Hiển thị thông báo dạng overlay từ trên xuống với animation mượt và hiện đại
  static void show(
    BuildContext context,
    String message, {
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!context.mounted) return;

    // Tắt thông báo hiện tại ngay lập tức nếu có để hiện thông báo mới
    if (_currentEntry != null) {
      try {
        _currentEntry!.remove();
      } catch (_) {}
      _currentEntry = null;
      _currentStateKey = null;
    }

    final overlay = Overlay.of(context);
    final key = GlobalKey<_ModernToastState>();
    _currentStateKey = key;

    final entry = OverlayEntry(
      builder: (context) {
        return _ModernToastWidget(
          key: key,
          message: message,
          type: type,
          duration: duration,
          onDismissed: () {
            // Chỉ xóa entry này nếu nó vẫn đang là active entry
            if (_currentStateKey == key) {
              try {
                _currentEntry?.remove();
              } catch (_) {}
              _currentEntry = null;
              _currentStateKey = null;
            }
          },
        );
      },
    );

    _currentEntry = entry;
    overlay.insert(entry);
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
}

enum NotificationType {
  success,
  error,
  warning,
  info,
}

class _ModernToastWidget extends StatefulWidget {
  final String message;
  final NotificationType type;
  final Duration duration;
  final VoidCallback onDismissed;

  const _ModernToastWidget({
    super.key,
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_ModernToastWidget> createState() => _ModernToastState();
}

class _ModernToastState extends State<_ModernToastWidget> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _progressController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  bool _isDismissing = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();

    // Controller cho slide-in/out
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    // Fade, Slide, Scale transitions
    _fadeAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack, // bounce nhẹ ở cuối khi hạ xuống
      reverseCurve: Curves.easeInCubic, // trượt lên nhanh
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ));

    // Controller cho progress bar chạy lùi từ 1.0 về 0.0
    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // Lắng nghe sự kiện của progress bar
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        // Khi progress kết thúc (về 0.0), tiến hành ẩn thông báo
        dismiss();
      }
    });

    // Bắt đầu chạy hiệu ứng
    _slideController.forward().then((_) {
      if (mounted && !_isDismissing && !_isPaused) {
        _progressController.reverse(from: 1.0);
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void dismiss({bool immediate = false}) {
    if (_isDismissing) return;
    
    if (immediate) {
      _isDismissing = true;
      widget.onDismissed();
      return;
    }

    if (mounted) {
      setState(() {
        _isDismissing = true;
      });
      _progressController.stop();
      _slideController.reverse().then((_) {
        widget.onDismissed();
      });
    }
  }

  void _pauseTimer() {
    if (_isDismissing || _isPaused) return;
    setState(() {
      _isPaused = true;
    });
    _progressController.stop();
  }

  void _resumeTimer() {
    if (_isDismissing || !_isPaused) return;
    setState(() {
      _isPaused = false;
    });
    _progressController.reverse(from: _progressController.value);
  }

  @override
  Widget build(BuildContext context) {
    // Styling configurations based on NotificationType
    final Map<NotificationType, List<Color>> gradientColors = {
      NotificationType.success: [const Color(0xFF10B981), const Color(0xFF059669)],
      NotificationType.error: [const Color(0xFFEF4444), const Color(0xFFDC2626)],
      NotificationType.warning: [const Color(0xFFF59E0B), const Color(0xFFD97706)],
      NotificationType.info: [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
    };

    final Map<NotificationType, Color> bgColors = {
      NotificationType.success: const Color(0xFFECFDF5), // emerald-50
      NotificationType.error: const Color(0xFFFEF2F2), // red-50
      NotificationType.warning: const Color(0xFFFFFBEB), // amber-50
      NotificationType.info: const Color(0xFFEFF6FF), // blue-50
    };

    final Map<NotificationType, Color> borderColors = {
      NotificationType.success: const Color(0xFFA7F3D0), // emerald-200
      NotificationType.error: const Color(0xFFFCA5A5), // red-200
      NotificationType.warning: const Color(0xFFFDE68A), // amber-200
      NotificationType.info: const Color(0xFFBFDBFE), // blue-200
    };

    final Map<NotificationType, Color> textColors = {
      NotificationType.success: const Color(0xFF065F46), // emerald-800
      NotificationType.error: const Color(0xFF991B1B), // red-800
      NotificationType.warning: const Color(0xFF92400E), // amber-800
      NotificationType.info: const Color(0xFF1E40AF), // blue-800
    };

    final Map<NotificationType, IconData> icons = {
      NotificationType.success: Icons.check_circle_rounded,
      NotificationType.error: Icons.error_rounded,
      NotificationType.warning: Icons.warning_rounded,
      NotificationType.info: Icons.info_rounded,
    };

    final Map<NotificationType, String> titles = {
      NotificationType.success: 'Thành công',
      NotificationType.error: 'Có lỗi xảy ra',
      NotificationType.warning: 'Cảnh báo',
      NotificationType.info: 'Thông tin',
    };

    final currentType = widget.type;
    final themeGradient = gradientColors[currentType] ?? [Colors.grey, Colors.grey];
    final themeBg = bgColors[currentType] ?? Colors.white;
    final themeBorder = borderColors[currentType] ?? Colors.grey.shade300;
    final themeText = textColors[currentType] ?? Colors.black87;
    final themeIcon = icons[currentType] ?? Icons.info_outline;
    final themeTitle = titles[currentType] ?? 'Thông báo';

    final topPadding = MediaQuery.of(context).padding.top + 12;

    return Positioned(
      top: topPadding,
      left: 16,
      right: 16,
      child: SafeArea(
        top: false,
        child: MouseRegion(
          onEnter: (_) => _pauseTimer(),
          onExit: (_) => _resumeTimer(),
          child: GestureDetector(
            onTapDown: (_) => _pauseTimer(),
            onTapUp: (_) => _resumeTimer(),
            onTapCancel: () => _resumeTimer(),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Dismissible(
                    key: UniqueKey(),
                    direction: DismissDirection.up,
                    onDismissed: (_) {
                      widget.onDismissed();
                    },
                    child: Material(
                      color: Colors.transparent,
                      elevation: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: themeBg.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: themeBorder, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: (gradientColors[currentType]?.first ?? Colors.black).withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: themeGradient,
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: themeGradient.first.withValues(alpha: 0.3),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        themeIcon,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            themeTitle,
                                            style: TextStyle(
                                              color: themeText,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            widget.message,
                                            style: TextStyle(
                                              color: themeText.withValues(alpha: 0.85),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => dismiss(),
                                        borderRadius: BorderRadius.circular(20),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          child: Icon(
                                            Icons.close_rounded,
                                            color: themeText.withValues(alpha: 0.5),
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _progressController,
                                builder: (context, child) {
                                  return Align(
                                    alignment: Alignment.bottomLeft,
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: _progressController.value,
                                      child: Container(
                                        height: 3.5,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: themeGradient,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
