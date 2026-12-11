import 'dart:ui';

import 'package:flutter/material.dart';

/// 顶部分类胶囊，与底栏同款玻璃观感：
/// 圆角胶囊 + 18px 背景模糊 + 0.78 透明度 + 高亮块滑动。
///
/// 分类可能很长，内部横向滚动；高亮块随滚动一起移动（放在滚动内容里）。
class GlassChipBar extends StatelessWidget {
  const GlassChipBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.itemWidth = 76,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onSelected;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(24);
    final scroll = ScrollController();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.78),
              borderRadius: radius,
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: SingleChildScrollView(
              controller: scroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(4),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOutCubic,
                    left: itemWidth * selected,
                    top: 0,
                    bottom: 0,
                    width: itemWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        SizedBox(
                          width: itemWidth,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelected(i),
                            child: Center(
                              child: Text(
                                items[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: i == selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == selected
                                      ? colors.onSecondaryContainer
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
