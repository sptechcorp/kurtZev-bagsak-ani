import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../guides/tour_target.dart';
import 'motion.dart';

/// One destination in an [AppNavBar].
class AppNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// Spoken by TalkBack when it says more than [label] ("Shop location map").
  final String? semanticLabel;

  /// When set, a "How it works" guide can point at this tab.
  final String? tourId;

  const AppNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.semanticLabel,
    this.tourId,
  });
}

/// The bottom navigation bar for both Buyer and Seller mode, so switching
/// modes changes the destinations, never the way the bar looks or works.
///
/// The active destination sits in a soft green pill with a filled icon. The
/// pill fades rather than the icon growing, because tabs are switched many
/// times a day. Each item is tagged `ValueKey('$keyPrefix-$label')`.
class AppNavBar extends StatelessWidget {
  final List<AppNavItem> items;

  /// The highlighted item; null when the current screen is none of them.
  final int? selectedIndex;

  final ValueChanged<int> onTap;

  /// Prefix of each item's key, e.g. "buyer-nav" → `buyer-nav-Map`.
  final String keyPrefix;

  /// After the items, e.g. Anita's face (in the bar, never over the content).
  final Widget? trailing;

  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.keyPrefix,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _tour(
                      items[i].tourId,
                      _NavButton(
                        itemKey: ValueKey('$keyPrefix-${items[i].label}'),
                        item: items[i],
                        selected: i == selectedIndex,
                        onTap: () => onTap(i),
                      ),
                    ),
                  ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                    child: trailing,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  /// Put on the item's Semantics node, so tests and tools can read its
  /// selected state through the key.
  final Key itemKey;

  const _NavButton({
    required this.itemKey,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryGreen : AppColors.secondaryText;

    return Semantics(
      key: itemKey,
      button: true,
      selected: selected,
      label: item.semanticLabel ?? item.label,
      excludeSemantics: true,
      child: PressScale(
        pressedScale: 0.94,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: AppMotion.reduced(context)
                        ? Duration.zero
                        : AppMotion.fast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.elevatedSurface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Icon(
                      selected ? item.activeIcon : item.icon,
                      size: 26,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  // Labels follow the phone's text size up to 1.3x, the
                  // most five labels fit side by side on a 360dp phone; only
                  // past that do they shrink to fit.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: context.text.labelMedium!.copyWith(
                        color: color,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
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

Widget _tour(String? id, Widget child) => id == null ? child : TourTarget(id: id, child: child);
