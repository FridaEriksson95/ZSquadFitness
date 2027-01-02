import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/services/pass_service.dart';
import 'package:zsquadfitness/core/utils/date_utils.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Lets the admin fill up clips and membership after the client has paid
class PassDialog extends StatelessWidget {
  final String uid;
  final String name;
  final String email;

  const PassDialog({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
  });

  static Future<void> show(
    BuildContext context, {
    required String uid,
    required String name,
    required String email,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => PassDialog(uid: uid, name: name, email: email),
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, message: '${AppStrings.passUpdateFailed} $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = PassService();

    return AlertDialog(
      backgroundColor: AppColors.background.withValues(alpha: 1.0),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppTextStyles.vidaLoka24T),
          Text(email, style: AppTextStyles.geist14LG),
        ],
      ),
      content: SizedBox(
        width: 360,
        child: StreamBuilder<UserPass>(
          stream: service.streamPass(uid),
          builder: (context, snapshot) {
            final pass = snapshot.data;
            if (pass == null) return SizedBox(height: 160, child: cpi);

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.clips, style: AppTextStyles.vidaLoka20G),
                Row(
                  children: [
                    IconButton(
                      tooltip: '-1',
                      onPressed: pass.clips > 0
                          ? () => _run(context, () => service.addClips(uid, -1))
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.neonPink,
                    ),
                    Text('${pass.clips}', style: AppTextStyles.geist22W),
                    IconButton(
                      tooltip: '+1',
                      onPressed: () =>
                          _run(context, () => service.addClips(uid, 1)),
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.neonGreen,
                    ),
                    const Spacer(),
                    OutlinedButton(
                      style: outlinedButtonNG,
                      onPressed: () =>
                          _run(context, () => service.addClips(uid, 10)),
                      child: Text(AppStrings.addTenCard),
                    ),
                  ],
                ),
                gapH15,
                Text(AppStrings.membership, style: AppTextStyles.vidaLoka20G),
                gapH5,
                Text(
                  pass.isMember
                      ? '${AppStrings.memberUntil} ${pass.membershipUntil!.shortSv}'
                      : AppStrings.noMembership,
                  style: AppTextStyles.geist16W,
                ),
                gapH10,
                Row(
                  children: [
                    OutlinedButton(
                      style: outlinedButtonNG,
                      onPressed: () => _run(
                        context,
                        () => service.extendMembership(uid, pass),
                      ),
                      child: Text(AppStrings.extendMembership),
                    ),
                    gapW10,
                    if (pass.membershipUntil != null)
                      TextButton(
                        onPressed: () =>
                            _run(context, () => service.endMembership(uid)),
                        child: Text(
                          AppStrings.endMembership,
                          style: AppTextStyles.geist14W.copyWith(
                            color: AppColors.neonPink,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.close,
            style: AppTextStyles.geist14W.copyWith(color: AppColors.neonGreen),
          ),
        ),
      ],
    );
  }
}
