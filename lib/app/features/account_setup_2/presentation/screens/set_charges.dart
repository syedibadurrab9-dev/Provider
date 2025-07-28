import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';

import '../controllers/setup_account_controller_2.dart';
import '../../../../config/colorconstant.dart';

class SetChargesScreen extends StatelessWidget {
  SetChargesScreen({super.key});

  final AccountSetupProviderController2 controller = Get.find();

  // Focus nodes for form fields

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: Dimensions.PADDING_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set Charges',
              style: FontSize.txt14_600,
            ),
            const SizedBox(height: 8),
            GetBuilder<AccountSetupProviderController2>(
              builder: (controller) => CustomTextField(
                focusNode: controller.chargeFocus,
                controller: controller.txtChargesCont,
                borderColor: AppColors.kGrey,
                keyboardType: TextInputType.number,
                // Only allow number input
                onChanged: (value) {
                  log('Value : $value');
                  controller.updateSelectedCharge(int.parse(value));
                  controller.txtChargesCont.text = (value.toString());
                  if (value.isEmpty) {
                    controller.txtChargesCont.text = '0';
                  } else {
                    controller.txtPercentage.text =
                        '₹${((double.parse(value)) / 60).toStringAsFixed(1)}/min';
                  }
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+')),
                  // Only allow digits
                ],
                onFieldSubmitted: (_) {
                  FocusScope.of(context)
                      .requestFocus(controller.percentageFocus);
                },
              ),
            ),
            const SizedBox(height: 16),
            GetBuilder<AccountSetupProviderController2>(
                id: 'chargeButtons',
                builder: (controller) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _buildChargeButton(5000, controller)),
                      Expanded(child: _buildChargeButton(8000, controller)),
                      Expanded(child: _buildChargeButton(10000, controller)),
                      Dimensions.PADDING_SIZE_5.spaceX,
                    ],
                  );
                }),
            const SizedBox(height: 24),
            const Text(
              'Per minute charges',
              style: FontSize.txt14_600,
            ),
            const SizedBox(height: 8),
            CustomTextField(
              focusNode: controller.percentageFocus,
              controller: controller.txtPercentage,
              borderColor: AppColors.kGrey,
              readOnly: true,
              keyboardType: TextInputType.number,
              // Only allow number input
              // inputFormatters: [
              //   FilteringTextInputFormatter.allow(RegExp(r'^\d+')),
              //   // Only allow digits
              // ],
              onChanged: (value) {
                // if (value.isNotEmpty && !value.contains('%')) {
                //   controller.txtPercentage.text = '$value%';
                //   controller.txtPercentage.selection =
                //       TextSelection.fromPosition(
                //     TextPosition(
                //         offset: controller.txtPercentage.text.length - 1),
                //   );
                // } else if (value.isEmpty) {
                //   controller.txtPercentage.text = '';
                // }
              },
              onFieldSubmitted: (_) {
                FocusScope.of(context).unfocus(); // Unfocus when done
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildChargeButton(
      int amount, AccountSetupProviderController2 controller) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: controller.selectedCharge != amount
              ? AppColors.kGraphite
              : AppColors.kRoyalBlue,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text('₹$amount',
          style: FontSize.txt14_400.copyWith(
            color: controller.selectedCharge != amount
                ? AppColors.kGraphite
                : AppColors.kRoyalBlue,
          )),
      onPressed: () {
        log('Value : $amount');

        controller.txtPercentage.text =
            '₹${(double.parse(amount.toString()) / 60).toStringAsFixed(1)}/min';
        controller.updateSelectedCharge(amount);
        controller.txtChargesCont.text = amount.toString();
      },
    );
  }
}
