import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/services/database.dart';
import 'package:zsquadfitness/core/services/pass_service.dart';
import 'package:zsquadfitness/core/utils/date_utils.dart';
import 'package:zsquadfitness/features/profile/widgets/punch_card.dart';
import 'package:zsquadfitness/shared/ui/components/border_card.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// The client's clips and membership, hidden for admins
class PassCard extends StatelessWidget {
  final String uid;

  const PassCard({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: DatabaseService().getUserData(uid),
      builder: (context, userSnap) {
        final user = userSnap.data?.data();
        if (user == null || user['isAdmin'] == true) {
          return const SizedBox.shrink();
        }
        return StreamBuilder<UserPass>(
          stream: PassService().streamPass(uid),
          builder: (context, snapshot) {
            final pass = snapshot.data;
            if (pass == null) return const SizedBox.shrink();
            final seenClips = (user['cardSeenClips'] as num?)?.toInt();
            final hasCard = pass.clips > 0 || seenClips != null;
            final extraClips = pass.clips - (10 - punchedSlots(pass.clips));
            return BorderCard(
              alpha: 0.2,
              margin: marginAll5.copyWith(top: 12, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.myCard, style: AppTextStyles.vidaLoka24T),
                  gapH10,
                  if (hasCard) ...[
                    PunchCard(
                      clips: pass.clips,
                      seenClips: seenClips,
                      onSeen: (clips) => DatabaseService().addUserData({
                        'cardSeenClips': clips,
                      }, uid),
                    ),
                    gapH10,
                  ],
                  Row(
                    children: [
                      const Icon(
                        Icons.confirmation_number_outlined,
                        color: AppColors.neonGreen,
                      ),
                      gapW10,
                      Flexible(
                        child: Text(
                          pass.clips == 0 && hasCard
                              ? AppStrings.cardFull
                              : '${pass.clips} ${AppStrings.clipsLeft}'
                                    '${extraClips > 0 ? '  (${AppStrings.moreClipsPrefix}$extraClips ${AppStrings.moreClipsSuffix})' : ''}',
                          style: AppTextStyles.geist18W,
                        ),
                      ),
                    ],
                  ),
                  gapH5,
                  Row(
                    children: [
                      Icon(
                        Icons.card_membership_rounded,
                        color: pass.isMember
                            ? AppColors.gold
                            : AppColors.lightGrey,
                      ),
                      gapW10,
                      Text(
                        pass.isMember
                            ? '${AppStrings.memberUntil} ${pass.membershipUntil!.shortSv}'
                            : AppStrings.noMembership,
                        style: AppTextStyles.geist18W,
                      ),
                    ],
                  ),
                  gapH10,
                  Text(AppStrings.cardInfo, style: AppTextStyles.geist14LG),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
