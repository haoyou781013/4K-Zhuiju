import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 悬浮玻璃底栏（与 HY聊天室同款）：
/// 圆角 40 胶囊、18px 背景模糊、0.78 透明度、高亮块 280ms 跟随。
///
/// 与聊天室版本的差别：原版用 PageView 的连续 position 驱动高亮块，
/// 这里的页面切换是 IndexedStack（无滑动），所以用 AnimatedPositioned
/// 直接跟随 selectedIndex，视觉节奏保持一致。
class GlassBottomBar extends StatelessWidget {
  const GlassBottomBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.position,
  });

  final List<({String label, IconData icon, IconData active})> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// 页面连续位置（PageView 滑动驱动）：提供时高亮块实时跟随，
  /// 不提供时退回 AnimatedPositioned 点击动画。
  final ValueListenable<double>? position;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final backgroundColor = colors.surface;
    final labelSize = Theme.of(context).textTheme.labelSmall?.fontSize ?? 11;
    final height = math.max(
        64.0, 52 + MediaQuery.textScalerOf(context).scale(labelSize));
    final radius = BorderRadius.circular(40);

    return SafeArea(
      top: false,
      left: false,
      right: false,
      maintainBottomViewPadding: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: backgroundColor.withValues(alpha: 0.78),
                      borderRadius: radius,
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth =
                            constraints.maxWidth / tabs.length;
                        return Stack(
                          children: [
                            if (position != null)
                              ValueListenableBuilder<double>(
                                valueListenable: position!,
                                builder: (context, pos, _) {
                                  final clamped =
                                      pos.clamp(0.0, (tabs.length - 1).toDouble());
                                  return Positioned(
                                    left: itemWidth * clamped,
                                    top: 0,
                                    bottom: 0,
                                    width: itemWidth,
                                    child: _highlight(colors),
                                  );
                                },
                              )
                            else
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeInOutCubic,
                                left: itemWidth * selectedIndex,
                                top: 0,
                                bottom: 0,
                                width: itemWidth,
                                child: _highlight(colors),
                              ),
                            Row(
                              children: [
                                for (var i = 0; i < tabs.length; i++)
                                  Expanded(child: _destination(context, i)),
                              ],
                            ),
                          ],
                        );
                      },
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

  Widget _highlight(ColorScheme colors) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.secondaryContainer.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(27),
        ),
      );

  Widget _destination(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    final tab = tabs[index];
    final selected = index == selectedIndex;
    final foreground =
        selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(27),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        onTap: () => onSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? tab.active : tab.icon,
                size: 23, color: foreground),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
