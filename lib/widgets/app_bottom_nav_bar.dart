import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app_responsive.dart';
import '../theme/jobtree_theme.dart';

class AppBottomNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const AppBottomNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });
}

/// Bottom nav with animated active pill and optional [itemKeys] for product tours.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppBottomNavItem> items;
  final List<GlobalKey?>? itemKeys;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.itemKeys,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: JobtreeColors.card,
        border: Border(top: BorderSide(color: JobtreeColors.border.withValues(alpha: 0.8))),
        boxShadow: [
          BoxShadow(
            color: JobtreeColors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;
              final color = selected ? JobtreeColors.primary : JobtreeColors.textSecondary;
              final icon = selected && item.activeIcon != null ? item.activeIcon! : item.icon;
              final key = itemKeys != null && index < itemKeys!.length ? itemKeys![index] : null;

              Widget tab = Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(14),
                  splashColor: JobtreeColors.primary.withValues(alpha: 0.08),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(
                      color: selected ? JobtreeColors.primary.withValues(alpha: 0.08) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 24, color: color)
                            .animate(target: selected ? 1 : 0)
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.08, 1.08),
                              duration: 200.ms,
                              curve: Curves.easeOutBack,
                            ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppResponsive.bottomNavLabelFontSize(context).clamp(9, 11),
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: color,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );

              if (key != null) {
                tab = KeyedSubtree(key: key, child: tab);
              }

              return Expanded(child: tab);
            }),
          ),
        ),
      ),
    );
  }
}
