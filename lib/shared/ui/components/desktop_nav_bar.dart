import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/utils/email_launcher.dart';
import 'package:zsquadfitness/shared/ui/components/website_link.dart';
import 'package:zsquadfitness/shared/ui/theme/app_assets.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class DesktopNavItem {
  final int index;
  final IconData icon;
  final String label;

  const DesktopNavItem(this.index, this.icon, this.label);
}

/// Top menu used instead of the bottom navigation on wide screens
class DesktopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final List<DesktopNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DesktopNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(84);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      padding: paddingH16,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.neonGreen.withValues(alpha: 0.18),
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onTap(1),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              // LogoText.png is square with empty space around the text
              child: Image.asset(
                AppAssets.logoText,
                width: 170,
                height: 78,
                fit: BoxFit.cover,
                alignment: const Alignment(0, 0.1),
              ),
            ),
          ),
          const Spacer(),
          for (final item in items) ...[
            _NavButton(
              item: item,
              selected: item.index == currentIndex,
              onTap: () => onTap(item.index),
            ),
            gapW12,
          ],
          TextButton.icon(
            onPressed: () => openWebsite(context),
            icon: const Icon(
              Icons.language_rounded,
              color: AppColors.lightGrey,
              size: 22,
            ),
            label: Text(
              AppStrings.navWebsite,
              style: AppTextStyles.geist16LG.copyWith(
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          gapW12,
          IconButton(
            icon: Icon(
              Icons.email_rounded,
              color: AppColors.neonGreen.withValues(alpha: 0.8),
            ),
            onPressed: () => openEmail(context),
            tooltip: AppStrings.contactUs,
            iconSize: 28,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final DesktopNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.neonGreen : AppColors.lightGrey;
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        backgroundColor: selected
            ? AppColors.neonGreen.withValues(alpha: 0.12)
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: borderRadius24),
      ),
      icon: Icon(item.icon, color: color, size: 24),
      label: Text(
        item.label,
        style: AppTextStyles.geist16LG.copyWith(
          color: color,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
