import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';

/// Open email app to send email from app
Future<void> openEmail(BuildContext context) async {
  final Uri emailUri = Uri(
    scheme: AppStrings.mailTo,
    path: AppStrings.zSquadMail,
    query: '${AppStrings.subject}=${Uri.encodeComponent(AppStrings.zSquadApp)}',
  );

  try {
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        showAppSnackBar(context, message: AppStrings.cantOpenEmail);
      }
    }
  } catch (e) {
    debugPrint('${AppStrings.errorOpeningEmail} $e');
    if (context.mounted) {
      showAppSnackBar(context, message: AppStrings.errorOpeningEmailMessage);
    }
  }
}

/// For Admin to open all emails to clients
Future<void> openEmailToClients(
  BuildContext context, {
  required List<String> emails,
  String? subject,
}) async {
  final validEmails = emails
      .where((e) => e.isNotEmpty && e != AppStrings.unknown && e.contains('@'))
      .toList();
  if (validEmails.isEmpty) {
    if (context.mounted) {
      showAppSnackBar(context, message: AppStrings.noEmailsToSendTo);
    }
    return;
  }
  // queryParameters would encode spaces as '+', which mail apps show literally
  final emailUri = Uri(
    scheme: AppStrings.mailTo,
    path: validEmails.join(','),
    query: subject != null
        ? '${AppStrings.subject}=${Uri.encodeComponent(subject)}'
        : null,
  );
  try {
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        showAppSnackBar(context, message: AppStrings.cantOpenEmail);
      }
    }
  } catch (e) {
    debugPrint('${AppStrings.errorOpeningEmail} $e');
    if (context.mounted) {
      showAppSnackBar(context, message: AppStrings.errorOpeningEmailMessage);
    }
  }
}
