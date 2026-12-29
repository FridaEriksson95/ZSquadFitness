import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class PrivacyPolicyLink extends StatelessWidget {
  final String? prefix;

  const PrivacyPolicyLink({super.key, this.prefix});

  Future<void> _open(BuildContext context) async {
    final opened = await launchUrl(
      // On web the policy is served next to the app, whichever domain it runs on
      kIsWeb
          ? Uri.base.resolve(AppStrings.privacyPolicyPath)
          : Uri.parse(AppStrings.privacyPolicyUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      showAppSnackBar(context, message: AppStrings.cantOpenLink);
    }
  }

  @override
  Widget build(BuildContext context) {
    final linkStyle = AppTextStyles.geist14LG.copyWith(
      color: AppColors.neonGreen,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.neonGreen,
    );
    return GestureDetector(
      onTap: () => _open(context),
      child: Text.rich(
        TextSpan(
          style: AppTextStyles.geist14LG,
          children: [
            if (prefix != null) TextSpan(text: '$prefix '),
            TextSpan(text: AppStrings.privacyPolicy, style: linkStyle),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
