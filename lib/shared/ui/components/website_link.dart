import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Opens zsquadfitness.se; on web in the same tab, as a way back to the site
Future<void> openWebsite(BuildContext context) async {
  final opened = await launchUrl(
    Uri.parse(AppStrings.websiteUrl),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_self',
  );
  if (!opened && context.mounted) {
    showAppSnackBar(context, message: AppStrings.cantOpenLink);
  }
}

class WebsiteLink extends StatelessWidget {
  const WebsiteLink({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => openWebsite(context),
      icon: const Icon(
        Icons.arrow_back_rounded,
        size: 18,
        color: AppColors.lightGrey,
      ),
      label: Text(AppStrings.backToWebsite, style: AppTextStyles.geist14LG),
    );
  }
}
