import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';

class BaseNavItem {
  final String label;
  final String? svgAsset;
  final IconData? icon;
  final IconData? activeIcon;

  const BaseNavItem({
    required this.label,
    this.svgAsset,
    this.icon,
    this.activeIcon,
  }) : assert(svgAsset != null || icon != null, 'Provide svgAsset or icon');
}

class BaseBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BaseNavItem>? items;
  final bool enableHaptics;
  final bool blurBackground;
  final double height;

  const BaseBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items,
    this.enableHaptics = true,
    this.blurBackground = true,
    this.height = 64,
  });

  static List<BaseNavItem> defaultItems(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      BaseNavItem(
        label: l10n.home,
        svgAsset: Assets.icons.icHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      BaseNavItem(
        label: l10n.news,
        svgAsset: Assets.icons.icNews,
        icon: Icons.newspaper_outlined,
        activeIcon: Icons.newspaper_rounded,
      ),
      BaseNavItem(
        label: l10n.medicine,
        svgAsset: Assets.icons.icBaithuoc,
        icon: Icons.medication_outlined,
        activeIcon: Icons.medication_rounded,
      ),
      BaseNavItem(
        label: l10n.library,
        svgAsset: Assets.icons.icLibrary,
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
      ),
      BaseNavItem(
        label: l10n.settings,
        svgAsset: Assets.icons.icSetting,
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
      ),
    ];
  }

  @override
  State<BaseBottomNavigationBar> createState() =>
      _BaseBottomNavigationBarState();
}

class _BaseBottomNavigationBarState extends State<BaseBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final items = widget.items ?? BaseBottomNavigationBar.defaultItems(context);
    final isCupertino = BasePlatform.isCupertino(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = widget.height + bottomInset;

    final surface = tokens.surface.withValues(
      alpha: widget.blurBackground ? 0.88 : 1,
    );
    final border = tokens.border.withValues(alpha: 0.55);

    Widget bar = Container(
      height: barHeight,
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _NavDestination(
                item: items[i],
                selected: widget.currentIndex == i,
                selectedColor: tokens.primary,
                unselectedColor: tokens.hint,
                indicatorColor: tokens.primary.withValues(alpha: 0.12),
                cupertino: isCupertino,
                onTap: () {
                  if (widget.enableHaptics) {
                    HapticFeedback.selectionClick();
                  }
                  widget.onTap(i);
                },
              ),
            ),
        ],
      ),
    );

    if (widget.blurBackground) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: bar,
        ),
      );
    }

    return Material(type: MaterialType.transparency, child: bar);
  }
}

class _NavDestination extends StatelessWidget {
  final BaseNavItem item;
  final bool selected;
  final Color selectedColor;
  final Color unselectedColor;
  final Color indicatorColor;
  final bool cupertino;
  final VoidCallback onTap;

  const _NavDestination({
    required this.item,
    required this.selected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.indicatorColor,
    required this.cupertino,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? selectedColor : unselectedColor;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        splashColor: selectedColor.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.0 : 0.94,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? indicatorColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(cupertino ? 14 : 18),
                  ),
                  child: _NavIcon(item: item, color: color, selected: selected),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontFamily: cupertino ? '.SF Pro Text' : 'Inter',
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final BaseNavItem item;
  final Color color;
  final bool selected;

  const _NavIcon({
    required this.item,
    required this.color,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    const size = 22.0;
    if (item.svgAsset != null) {
      return SvgPicture.asset(
        item.svgAsset!,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    return Icon(
      selected ? (item.activeIcon ?? item.icon!) : item.icon!,
      size: size,
      color: color,
    );
  }
}

/// Legacy alias — prefer [BaseBottomNavigationBar].
typedef CustomBottomNavigationBar = BaseBottomNavigationBar;
