// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:get/get.dart';
// import 'package:jothidam/app/features/auth/presentation/screens/verify_otp_screen.dart';

// import 'package:jothidam/app/features/auth/presentation/widgets/customAppBarr.dart';
// import 'package:jothidam/app/features/auth/presentation/widgets/customButton.dart';
// import 'package:jothidam/app/config/dimensions.dart';
// import 'package:jothidam/app/config/fontsizes.dart';
// import 'package:jothidam/app/config/images.dart';

// import '../../../../config/colorconstant.dart';
// import '../../../../core/widgets/customButtonGradient.dart';

// class OtpOkayScreen extends StatelessWidget {
//   const OtpOkayScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: const CustomAppBar(
//           titleStr: '',
//         ),
//         body: Container(
//           padding: const EdgeInsets.symmetric(
//               horizontal: Dimensions.PADDING_SIZE_16),
//           child: Column(
//             children: [
//               Dimensions.PADDING_SIZE_20.spaceY,

//               Image.asset(
//                 ImagesPng.optOkay,
//                 scale: 2,
//               ),
//               Dimensions.PADDING_SIZE_20.spaceY, // Add your asset image here
//               Text(
//                 AppLocalizations.of(context)!.checkYourMobile,
//                 style: FontSize.txt18_600.copyWith(color: AppColors.kBlack),
//               ),
//               Dimensions.PADDING_SIZE_10.spaceY,
//               Row(
//                 children: [
//                   const Spacer(
//                     flex: 2,
//                   ),
//                   Flexible(
//                     flex: 4,
//                     child: Text(
//                       AppLocalizations.of(context)!.sentOtpToMobile,
//                       textAlign: TextAlign.center,
//                       style: FontSize.txt12_500
//                           .copyWith(color: AppColors.kGraphite),
//                     ),
//                   ),
//                   const Spacer(
//                     flex: 2,
//                   ),
//                 ],
//               ),
//               Dimensions.PADDING_SIZE_32.spaceY,
//               Dimensions.PADDING_SIZE_24.spaceY,
//               CustomButtonGradient(
//                 onTap: () {
//                   Get.offAll(() => const VerifyOtpScreen());
//                 },
//                 text: AppLocalizations.of(context)!.okay,
//                 vertical: 15,
//                 textColor: AppColors.kWhite,
//               ),
//               Dimensions.PADDING_SIZE_20.spaceY,
//               CustomButton(
//                 onTap: () {},
//                 text: AppLocalizations.of(context)!.skipLaterConfirm,
//                 textColor: AppColors.kGraphite,
//                 bgColor: AppColors.kTransparent,
//                 borderColor: AppColors.kWhite,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
