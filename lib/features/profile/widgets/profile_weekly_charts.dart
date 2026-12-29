import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/features/profile/helpers/profile_stats_helper.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Weekly bar chart used for user completed class statistics
class ProfileWeeklyCharts extends StatelessWidget {
  final List<int> counts;
  final List<DateTime> weeks;

  const ProfileWeeklyCharts({
    super.key,
    required this.counts,
    required this.weeks,
  });

  @override
  Widget build(BuildContext context) {
    final maxCount = counts.isEmpty
        ? 1
        : counts.reduce((a, b) => a > b ? a : b);
    final maxY = maxCount < 2 ? 2 : maxCount;
    const chartHeight = 140.0;
    final labelStyle = counts.length > 8
        ? AppTextStyles.geist14W.copyWith(fontSize: 11)
        : AppTextStyles.geist14W;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(counts.length, (i) {
        final value = counts[i];
        final h = (value / maxY) * chartHeight;

        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: duration350,
                height: h.clamp(4.0, chartHeight),
                margin: marginHorizon6,
                decoration: boxStatisticChartsT,
              ),
              gapH5,
              Text(
                'v${ProfileStatsHelper.isoWeekNumber(weeks[i])}',
                style: labelStyle,
                maxLines: 1,
              ),
            ],
          ),
        );
      }),
    );
  }
}
