import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/services/price_service.dart';
import 'package:zsquadfitness/shared/ui/components/custom_textfield.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Lets admins change the prices shown in the booking dialog and on the website
class EditPricesDialog extends StatefulWidget {
  final Prices prices;

  const EditPricesDialog({super.key, required this.prices});

  static Future<void> show(BuildContext context) async {
    final prices = await PriceService().streamPrices().first;
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => EditPricesDialog(prices: prices),
    );
  }

  @override
  State<EditPricesDialog> createState() => _EditPricesDialogState();
}

class _EditPricesDialogState extends State<EditPricesDialog> {
  late final TextEditingController _singleController;
  late final TextEditingController _tenCardController;
  late final TextEditingController _membershipController;
  late final TextEditingController _termsController;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _singleController = TextEditingController(text: '${widget.prices.single}');
    _tenCardController = TextEditingController(
      text: '${widget.prices.tenCard}',
    );
    _membershipController = TextEditingController(
      text: '${widget.prices.membership}',
    );
    _termsController = TextEditingController(
      text: widget.prices.membershipTerms,
    );
  }

  @override
  void dispose() {
    _singleController.dispose();
    _tenCardController.dispose();
    _membershipController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final single = int.tryParse(_singleController.text.trim());
    final tenCard = int.tryParse(_tenCardController.text.trim());
    final membership = int.tryParse(_membershipController.text.trim());
    if (single == null || tenCard == null || membership == null) {
      setState(() => _error = AppStrings.invalidPrice);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await PriceService().savePrices(
        Prices(
          single: single,
          tenCard: tenCard,
          membership: membership,
          membershipTerms: _termsController.text
              .trim()
              .characters
              .take(60)
              .toString(),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(context, message: AppStrings.pricesSaved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = e.toString();
      });
    }
  }

  Widget _priceField(TextEditingController controller, String label) {
    return CustomTextfield(
      labelText: label,
      labelStyle: AppTextStyles.geist18T,
      controller: controller,
      keyboardType: TextInputType.number,
      restrictToDigits: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.editPrices, style: AppTextStyles.vidaLoka24T),
      backgroundColor: AppColors.background.withValues(alpha: 1.0),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _priceField(_singleController, AppStrings.priceSingleLabel),
              gapH10,
              _priceField(_tenCardController, AppStrings.priceTenCardLabel),
              gapH10,
              _priceField(
                _membershipController,
                AppStrings.priceMembershipLabel,
              ),
              gapH10,
              CustomTextfield(
                labelText: AppStrings.membershipTermsLabel,
                labelStyle: AppTextStyles.geist18T,
                controller: _termsController,
              ),
              if (_error != null) ...[
                gapH5,
                Text(
                  _error!,
                  style: AppTextStyles.vidaLoka14LG.copyWith(
                    color: AppColors.neonPink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(
            AppStrings.cancel,
            style: AppTextStyles.geist14W.copyWith(color: AppColors.neonPink),
          ),
        ),
        TextButton(
          onPressed: _isSaving ? null : _save,
          child: Text(
            _isSaving ? AppStrings.saving : AppStrings.save,
            style: AppTextStyles.geist14W.copyWith(color: AppColors.neonGreen),
          ),
        ),
      ],
    );
  }
}
