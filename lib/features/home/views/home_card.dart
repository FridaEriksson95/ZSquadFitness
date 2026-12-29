import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zsquadfitness/shared/ui/components/border_card.dart';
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
  static const int _pageSize = 4;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    if (widget.classes.isEmpty) {
      return const SizedBox.shrink();
    }

    final visible = widget.classes.take(_visibleCount).toList();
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
          for (final doc in visible)
            Padding(
              padding: paddingOnlyB5,
              child: ClassCard(
                classData: doc.data(),
                classId: doc.id,
                isBooked: widget.bookedClassIds.contains(doc.id),
              ),
            ),
          if (remaining > 0)
            TextButton(
              onPressed: () => setState(() => _visibleCount += _pageSize),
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
