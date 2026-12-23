import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// Subtle ambient canvas behind Liquid Glass surfaces so frosted glass
/// refracts soft architectural depth in both Dark Mode and Light Mode.
class LiquidGlassBackdrop extends StatelessWidget {
  final Widget child;

  const LiquidGlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
      ),
      child: Stack(
        children: [
          // Soft ambient top-right warm matte-gold glow
          Positioned(
            top: -120,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withAlpha(isDark ? 26 : 22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(isDark ? 34 : 28),
                      blurRadius: 120,
                      spreadRadius: 40,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Soft ambient bottom-left cool sapphire/navy mist
          Positioned(
            bottom: -140,
            left: -100,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFF60A5FA))
                      .withAlpha(isDark ? 22 : 20),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF93C5FD))
                          .withAlpha(isDark ? 28 : 26),
                      blurRadius: 130,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Interactive Apple Liquid Glass pill chip (for grade selectors & filters).
class LiquidGlassChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const LiquidGlassChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<LiquidGlassChip> createState() => _LiquidGlassChipState();
}

class _LiquidGlassChipState extends State<LiquidGlassChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        scale: _pressed ? 0.93 : 1.0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.isSelected
                      ? [
                          AppColors.primaryLight.withAlpha(isDark ? 190 : 210),
                          AppColors.primary.withAlpha(isDark ? 175 : 205),
                        ]
                      : (isDark
                          ? [
                              Colors.white.withAlpha(34),
                              Colors.white.withAlpha(12),
                            ]
                          : [
                              Colors.white.withAlpha(175),
                              Colors.white.withAlpha(105),
                            ]),
                ),
                border: Border.all(
                  width: 1.3,
                  color: widget.isSelected
                      ? Colors.white.withAlpha(200)
                      : (isDark
                          ? Colors.white.withAlpha(75)
                          : Colors.white.withAlpha(245)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isSelected
                        ? AppColors.primary.withAlpha(85)
                        : Colors.black.withAlpha(isDark ? 40 : 14),
                    blurRadius: widget.isSelected ? 16 : 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight:
                      widget.isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: widget.isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : const Color(0xFF1E293B)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Apple-style Liquid Glass surface with frosted blur, specular rim highlight,
/// and subtle refractive depth.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final Color? tintColor;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.margin,
    this.blurSigma = 22,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTint = tintColor ??
        (isDark
            ? const Color(0xFF142442).withAlpha(115)
            : Colors.white.withAlpha(135));
    final rimTop = isDark
        ? Colors.white.withAlpha(105)
        : Colors.white.withAlpha(245);
    final rimBottom = isDark
        ? Colors.white.withAlpha(24)
        : AppColors.primary.withAlpha(45);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 90 : 20),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.35, 1.0],
                colors: [
                  Colors.white.withAlpha(isDark ? 42 : 175),
                  baseTint,
                  baseTint.withAlpha((baseTint.a * 255 * 0.72).round()),
                ],
              ),
              border: Border.all(
                width: 1.35,
                color: rimTop,
              ),
              boxShadow: [
                BoxShadow(
                  color: rimBottom,
                  blurRadius: 2,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Descriptor for a Liquid Glass navigation destination.
class LiquidNavDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const LiquidNavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Apple Phone-app style Liquid Glass bottom navigation bar.
/// Supports both tapping and pressing & dragging a finger across items:
/// a translucent water-droplet glass lens glides, stretches, and snaps
/// smoothly under the finger.
class LiquidGlassNavBar extends StatefulWidget {
  final List<LiquidNavDestination> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const LiquidGlassNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _posAnim;

  double _currentPos = 0;
  double _dragVelocityStretch = 0;
  bool _isDragging = false;
  int _lastHapticIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentPos = widget.selectedIndex.toDouble();
    _lastHapticIndex = widget.selectedIndex;
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _posAnim = AlwaysStoppedAnimation(_currentPos);
  }

  @override
  void didUpdateWidget(covariant LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.selectedIndex != widget.selectedIndex) {
      _animateTo(widget.selectedIndex.toDouble());
      _lastHapticIndex = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    final start = _currentPos;
    _posAnim = Tween<double>(begin: start, end: target).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    )..addListener(() {
        setState(() {
          _currentPos = _posAnim.value;
          _dragVelocityStretch *= 0.85;
        });
      });
    _animCtrl.forward(from: 0);
  }

  double _dxToLogicalPos(double dx, double width, bool isRtl) {
    final count = widget.items.length;
    final itemWidth = width / count;
    final raw = (dx / itemWidth) - 0.5;
    final clamped = raw.clamp(0.0, (count - 1).toDouble());
    return isRtl ? (count - 1) - clamped : clamped;
  }

  void _handleDragStart(DragStartDetails details, double width, bool isRtl) {
    _animCtrl.stop();
    setState(() {
      _isDragging = true;
      _currentPos = _dxToLogicalPos(details.localPosition.dx, width, isRtl);
    });
    HapticFeedback.lightImpact();
  }

  void _handleDragUpdate(DragUpdateDetails details, double width, bool isRtl) {
    final nextPos = _dxToLogicalPos(details.localPosition.dx, width, isRtl);
    final delta = (nextPos - _currentPos).abs();
    final nearest = nextPos.round().clamp(0, widget.items.length - 1);
    if (nearest != _lastHapticIndex) {
      _lastHapticIndex = nearest;
      HapticFeedback.selectionClick();
      widget.onSelect(nearest);
    }
    setState(() {
      _currentPos = nextPos;
      _dragVelocityStretch = (delta * 2.8).clamp(0.0, 0.36);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final target = _currentPos.round().clamp(0, widget.items.length - 1);
    setState(() {
      _isDragging = false;
      _dragVelocityStretch = 0;
    });
    _animateTo(target.toDouble());
    if (target != widget.selectedIndex) {
      widget.onSelect(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.items.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: LiquidGlassContainer(
        borderRadius: BorderRadius.circular(32),
        blurSigma: 26,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalWidth = constraints.maxWidth;
            final itemWidth = totalWidth / count;

            // Convert logical position (0..count-1) to visual left offset
            final visualIndex =
                isRtl ? (count - 1) - _currentPos : _currentPos;
            final pillWidth = itemWidth * (1 + _dragVelocityStretch);
            final pillLeft = (visualIndex * itemWidth) -
                ((pillWidth - itemWidth) / 2);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  _handleDragStart(d, totalWidth, isRtl),
              onHorizontalDragUpdate: (d) =>
                  _handleDragUpdate(d, totalWidth, isRtl),
              onHorizontalDragEnd: _handleDragEnd,
              child: SizedBox(
                height: 60,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // ── Liquid Water-Droplet Lens ──────────────────────────
                    Positioned(
                      left: pillLeft.clamp(0.0, totalWidth - pillWidth),
                      top: _isDragging ? -3 : 2,
                      bottom: _isDragging ? -3 : 2,
                      width: pillWidth,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 150),
                        scale: _isDragging ? 1.10 : 1.0,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.45, 1.0],
                              colors: isDark
                                  ? [
                                      Colors.white.withAlpha(95),
                                      AppColors.primaryLight.withAlpha(55),
                                      AppColors.primary.withAlpha(38),
                                    ]
                                  : [
                                      Colors.white.withAlpha(230),
                                      Colors.white.withAlpha(115),
                                      AppColors.primary.withAlpha(42),
                                    ],
                            ),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withAlpha(135)
                                  : Colors.white.withAlpha(255),
                              width: 1.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary
                                    .withAlpha(_isDragging ? 110 : 60),
                                blurRadius: _isDragging ? 22 : 14,
                                spreadRadius: _isDragging ? 2 : 0,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── Nav Items ──────────────────────────────────────────
                    Row(
                      children: List.generate(count, (i) {
                        final item = widget.items[i];
                        final distance = (_currentPos - i).abs();
                        final proximity = (1.0 - distance).clamp(0.0, 1.0);
                        final isActive = i == widget.selectedIndex;

                        final activeColor = isDark
                            ? AppColors.primaryLight
                            : AppColors.primaryDark;
                        final inactiveColor = isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF475569);
                        final color = Color.lerp(
                            inactiveColor, activeColor, proximity)!;

                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onSelect(i);
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Transform.scale(
                                  scale: 1.0 + (proximity * 0.12),
                                  child: Icon(
                                    isActive ? item.activeIcon : item.icon,
                                    color: color,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10.5,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Vertical Liquid Glass dock for Tablet sidebar with drag-to-scrub droplet.
class LiquidGlassVerticalNav extends StatefulWidget {
  final List<LiquidNavDestination> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const LiquidGlassVerticalNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  State<LiquidGlassVerticalNav> createState() => _LiquidGlassVerticalNavState();
}

class _LiquidGlassVerticalNavState extends State<LiquidGlassVerticalNav>
    with SingleTickerProviderStateMixin {
  static const double _itemHeight = 46.0;
  late AnimationController _animCtrl;
  double _currentPos = 0;
  bool _isDragging = false;
  double _stretch = 0;
  int _lastHaptic = 0;

  @override
  void initState() {
    super.initState();
    _currentPos = widget.selectedIndex.toDouble();
    _lastHaptic = widget.selectedIndex;
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void didUpdateWidget(covariant LiquidGlassVerticalNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.selectedIndex != widget.selectedIndex) {
      _animateTo(widget.selectedIndex.toDouble());
      _lastHaptic = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    final start = _currentPos;
    final anim = Tween<double>(begin: start, end: target).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    );
    void listener() {
      setState(() {
        _currentPos = anim.value;
        _stretch *= 0.85;
      });
    }

    anim.addListener(listener);
    _animCtrl.forward(from: 0).whenComplete(() => anim.removeListener(listener));
  }

  double _dyToPos(double dy) {
    return ((dy / _itemHeight) - 0.5)
        .clamp(0.0, (widget.items.length - 1).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final count = widget.items.length;
    final totalHeight = count * _itemHeight;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (d) {
        _animCtrl.stop();
        setState(() {
          _isDragging = true;
          _currentPos = _dyToPos(d.localPosition.dy);
        });
        HapticFeedback.lightImpact();
      },
      onVerticalDragUpdate: (d) {
        final next = _dyToPos(d.localPosition.dy);
        final delta = (next - _currentPos).abs();
        final nearest = next.round().clamp(0, count - 1);
        if (nearest != _lastHaptic) {
          _lastHaptic = nearest;
          HapticFeedback.selectionClick();
          widget.onSelect(nearest);
        }
        setState(() {
          _currentPos = next;
          _stretch = (delta * 1.8).clamp(0.0, 0.25);
        });
      },
      onVerticalDragEnd: (_) {
        final target = _currentPos.round().clamp(0, count - 1);
        setState(() {
          _isDragging = false;
          _stretch = 0;
        });
        _animateTo(target.toDouble());
        if (target != widget.selectedIndex) {
          widget.onSelect(target);
        }
      },
      child: SizedBox(
        height: totalHeight,
        child: Stack(
          children: [
            // Droplet Pill (clear watery refraction lens)
            Positioned(
              left: 8,
              right: 8,
              top: (_currentPos * _itemHeight) + 2 - (_stretch * 14),
              height: (_itemHeight - 4) * (1 + _stretch),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 140),
                scale: _isDragging ? 1.06 : 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: isDark
                          ? [
                              Colors.white.withAlpha(85),
                              AppColors.primaryLight.withAlpha(48),
                              AppColors.primary.withAlpha(32),
                            ]
                          : [
                              Colors.white.withAlpha(225),
                              Colors.white.withAlpha(110),
                              AppColors.primary.withAlpha(40),
                            ],
                    ),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(125)
                          : Colors.white.withAlpha(255),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(_isDragging ? 95 : 48),
                        blurRadius: _isDragging ? 18 : 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Items
            Column(
              children: List.generate(count, (i) {
                final item = widget.items[i];
                final proximity =
                    (1.0 - (_currentPos - i).abs()).clamp(0.0, 1.0);
                final isActive = i == widget.selectedIndex;
                final activeColor =
                    isDark ? AppColors.primaryLight : AppColors.primaryDark;
                final inactiveColor = isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF475569);
                final color = Color.lerp(inactiveColor, activeColor, proximity)!;

                return SizedBox(
                  height: _itemHeight,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onSelect(i);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Transform.scale(
                            scale: 1.0 + (proximity * 0.1),
                            child: Icon(
                              isActive ? item.activeIcon : item.icon,
                              color: color,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
