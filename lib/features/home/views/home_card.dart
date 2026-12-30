import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zsquadfitness/shared/ui/components/border_card.dart';
import 'package:zsquadfitness/shared/ui/components/responsive_layout.dart';
import 'package:zsquadfitness/shared/ui/extensions/context_extensions.dart';
import 'package:zsquadfitness/features/home/views/class_card.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class HomeCard extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> classes;
  final Set<String> bookedClassIds;

  const HomeCard({
    super.key,
    required this.classes,
    required this.bookedClassIds,
  });

  @override
  State<HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<HomeCard> {
  int? _visibleCount;

  @override
  Widget build(BuildContext context) {
    if (widget.classes.isEmpty) {
      return const SizedBox.shrink();
    }

    // Fill whole rows of the two-column desktop grid
    final pageSize = context.isWide ? 6 : 4;
    final visibleCount = _visibleCount ?? pageSize;
    final visible = widget.classes.take(visibleCount).toList();
    final remaining = widget.classes.length - visible.length;

    return BorderCard(
      margin: marginAll8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(child: goldLineLeft),
              gapW12,
              Text(
                AppStrings.upcomingClasses,
                style: AppTextStyles.vidaLoka32G,
                textAlign: TextAlign.center,
              ),
              gapW12,
              goldLineRight,
            ],
          ),
          gapH10,
          ResponsiveGrid(
            minItemWidth: 400,
            spacing: 12,
            children: [
              for (final doc in visible)
                ClassCard(
                  classData: doc.data(),
                  classId: doc.id,
                  isBooked: widget.bookedClassIds.contains(doc.id),
                ),
            ],
          ),
          if (remaining > 0)
            TextButton(
              onPressed: () =>
                  setState(() => _visibleCount = visibleCount + pageSize),
              child: Text(
                '${AppStrings.showMoreClasses} ($remaining)',
                style: AppTextStyles.geist16LG.copyWith(
                  color: AppColors.neonGreen,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.neonGreen,
                ),
              ),
            ),
          gapH5,
        ],
      ),
    );
  }
}
