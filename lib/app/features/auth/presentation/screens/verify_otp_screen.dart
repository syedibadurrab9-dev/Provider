// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:get/get.dart';
// import 'package:jothidam/app/features/account_setup_1/presentation/screens/account_setup.dart';

// import 'package:jothidam/app/features/auth/presentation/controllers/auth_controller.dart';
// import 'package:jothidam/app/features/auth/presentation/widgets/customAppBarr.dart';
// import 'package:jothidam/app/config/dimensions.dart';

// import '../../../../config/colorconstant.dart';
// import '../widgets/SingleTextField.dart';
// import '../../../../core/widgets/customButtonGradient.dart';
// import '../widgets/gradient_text.dart';
// import '../../../../config/fontsizes.dart';

// class VerifyOtpScreen extends StatelessWidget {
//   const VerifyOtpScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final AuthController authController = Get.find<AuthController>();

//     return Scaffold(
//       appBar: const CustomAppBar(
//         titleStr: '',
//       ),
//       body: GestureDetector(
//         onTap: () {
//           FocusScope.of(context).unfocus();
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: <Widget>[
//               Text(AppLocalizations.of(context)!.verifyNumber,
//                   style: FontSize.txt18_600.copyWith(color: AppColors.kBlack)),
//               Dimensions.PADDING_SIZE_10.spaceY,
//               Text("${AppLocalizations.of(context)!.codeSentTo} +91*******718",
//                   style: FontSize.txt12_500
//                     ..copyWith(color: AppColors.kGraphite)),
//               Dimensions.PADDING_SIZE_30.spaceY,
//               Obx(() => Text(
//                     "${(authController.start ~/ 60).toString().padLeft(2, '0')}:${(authController.start % 60).toString().padLeft(2, '0')}",
//                     style: FontSize.txt38_600,
//                   )),
//               Dimensions.PADDING_SIZE_30.spaceY,
//               Row(
//                 children: List.generate(
//                   4,
//                   (index) => SingleTextField(
//                     focusNode: authController.focusNodes[index],
//                     controller: authController.textEditingController[index],
//                     style: FontSize.txt22_600.copyWith(
//                       color: AppColors.kBlack,
//                     ),
//                     onChanged: (value) async {
//                       if (value.length == 1 ||
//                           (value.length == 4 && int.tryParse(value) != null)) {
//                         if (value.length == 4) {
//                           for (int i = 0; i < value.length; i++) {
//                             if (i <
//                                 authController.textEditingController.length) {
//                               authController.textEditingController[i].text =
//                                   value[i];
//                             }
//                           }
//                         }
//                       }
//                       if (value.isEmpty && index > 0) {
//                         Future.delayed(const Duration(milliseconds: 1), () {
//                           FocusScope.of(context).requestFocus(
//                               authController.focusNodes[index - 1]);
//                         });
//                       } else if (index == 4 && value.length == 1) {
//                         Future.delayed(const Duration(milliseconds: 1), () {
//                           FocusScope.of(context).unfocus();
//                         });
//                       } else if (value.length == 1) {
//                         Future.delayed(const Duration(milliseconds: 1), () {
//                           FocusScope.of(context).requestFocus(
//                               authController.focusNodes[index + 1]);
//                         });
//                         authController.update();
//                       }
//                       authController.allFieldsFilled.value =
//                           authController.areAllFieldsFilled(
//                               authController.textEditingController);
//                     },
//                   ),
//                 ),
//               ),
//               Dimensions.PADDING_SIZE_36.spaceY,
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     "${AppLocalizations.of(context)!.didNotReceiveCode}?",
//                     style: FontSize.txt14_600.copyWith(color: AppColors.kBlack),
//                   ),
//                   GradientText(
//                     " ${AppLocalizations.of(context)!.resend}",
//                     style: FontSize.txt14_600,
//                     gradient: const LinearGradient(
//                       colors: AppColors.kAppGradient,
//                       stops: [0, 0.3],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                   ),
//                 ],
//               ),
//               Dimensions.PADDING_SIZE_36.spaceY,
//               Obx(() => CustomButtonGradient(
//                     onTap: () {
//                       FocusScope.of(context).unfocus();
//                       Get.offAll(() => const AccountSetupProvider());

//                       if (authController.allFieldsFilled.value) {}
//                     },
//                     text: AppLocalizations.of(context)!.verifyAndCreateAccount,
//                     vertical: 15,
//                     isLoader: authController.isLoading.value,
//                     textColor: AppColors.kWhite,
//                   )),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
