import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';

class DialogPopup extends StatelessWidget {
  final VoidCallback? onConfirm;
  final String? text;
  bool? canCancel;
  bool? showProgressIndicator;
  bool? addSpacing;
  bool? showHeader;
  DialogPopup(
      {super.key,
      this.onConfirm,
      this.text = 'Confirm this action',
      this.canCancel = true,
      this.showProgressIndicator = false,
      this.showHeader = true,
      this.addSpacing = false});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: ShapeBorder.lerp(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          margin: addSpacing! ? const EdgeInsets.symmetric(vertical: 30) : null,
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: showHeader!
                    ? Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Spacer(),
                          Text('Message',
                              style: FontSize.txt14_600.copyWith(fontSize: 18)),
                          Spacer(),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              height: 25,
                              width: 25,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      width: 2, color: Colors.black)),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Image.asset('assets/png/cross.png'),
                              ),
                            ),
                          )
                        ],
                      )
                    : SizedBox.shrink(),
              ),
              if (showHeader!)
                Divider(
                  color: Colors.grey,
                ),
              SizedBox(height: 5),
              Text(text!,
                  style: FontSize.txt14_600
                      .copyWith(fontSize: 14, color: Colors.grey)),
              SizedBox(height: 20),
              if (!showProgressIndicator!)
                CustomButtonGradient(
                    onTap: () async {
                      if (onConfirm != null) {
                        await Future.delayed(const Duration(milliseconds: 300));
                        onConfirm!();
                      } else {
                        Get.back();
                      }
                    },
                    text: 'confirm'.tr),
              if (showProgressIndicator!)
                const CircularProgressIndicator(
                  color: AppColors.kBlue,
                  strokeCap: StrokeCap.round,
                  strokeAlign: -3,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
