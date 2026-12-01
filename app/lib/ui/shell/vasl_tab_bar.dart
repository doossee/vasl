import 'package:material_ui/material_ui.dart';

import '../core/theme/vasl_theme.dart';
import '../core/theme/vasl_tokens.dart';

typedef VaslTabBarItem = ({Widget icon, String label});

/// The bottom menu: a thin accent line marks the selected tab.
class VaslTabBar extends StatelessWidget {
  const VaslTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  /// Icons take their color and size from [IconTheme].
  final List<VaslTabBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return Material(
      color: colors.background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.hairline, width: VaslSize.hairline),
          ),
        ),
        child: SafeArea(
          top: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: [
                for (final (index, item) in items.indexed)
                  Expanded(
                    child: _Tab(
                      key: Key('tab-$index'),
                      item: item,
                      selected: index == selectedIndex,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final VaslTabBarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final color = selected ? colors.accent : colors.muted;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VaslSpace.s8,
                vertical: VaslSpace.s8,
              ),
              child: Column(
                children: [
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: colors.accent.withValues(
                        alpha: selected ? VaslTint.selected : 0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VaslSpace.s16,
                        vertical: VaslSpace.s4,
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(color: color, size: VaslSize.icon),
                        child: item.icon,
                      ),
                    ),
                  ),
                  const SizedBox(height: VaslSpace.s4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: reduceMotion ? Duration.zero : VaslMotion.short,
              curve: VaslMotion.curve,
              width: selected ? VaslSpace.s48 : 0,
              height: VaslSize.hairline * 2,
              color: colors.accent,
            ),
          ],
        ),
      ),
    );
  }
}
