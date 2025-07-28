// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:jothidam/data/model/user_model.dart';
// import 'package:jothidam/data/respository/account_setup_repo.dart';
// import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
// import 'package:jothidam/utilities/customWidgets/customSnackbar.dart';
//
// import '../../../utilities/colorconstant.dart';
//
// import '../../../utilities/customWidgets/customButtonGradient.dart';
// import '../../../utilities/customWidgets/customTextfield.dart';
// import '../../../utilities/dimensions.dart';
// import '../../../utilities/fontsizes.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// import '../../controllers/setup_account_controller_2.dart';
//
// class AddCardDetail extends StatelessWidget {
//   AddCardDetail({super.key});
//   final AccountSetupProviderController2 cont = Get.find();
//
//   // Focus nodes for form fields
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.kOffWhite,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             CustomHeader(title: AppLocalizations.of(context)!.setupAccount),
//             Container(
//               padding: const EdgeInsets.symmetric(
//                   horizontal: Dimensions.PADDING_SIZE_16, vertical: Dimensions.PADDING_SIZE_16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: Dimensions.PADDING_SIZE_16),
//                   Text(
//                     AppLocalizations.of(context)!.enterName,
//                     style: FontSize.txt14_600,
//                   ),
//                   const SizedBox(height: Dimensions.PADDING_SIZE_8),
//                   CustomTextField(
//                     focusNode: cont.bankNameFocus,
//                     borderColor: AppColors.kTransparent,
//                     keyboardType: TextInputType.name,
//                     bgColor: AppColors.kWhite,
//                     controller: cont.txtBankNameCont,
//                     hintText: "Krishna Hedge",
//                     onFieldSubmitted: (_) {
//                       FocusScope.of(context).requestFocus(cont.bankCardNumberFocus);
//                     },
//                   ),
//                   const SizedBox(height: Dimensions.PADDING_SIZE_10),
//                   Text(
//                     AppLocalizations.of(context)!.enterCardNumber,
//                     style: FontSize.txt14_600,
//                   ),
//                   const SizedBox(height: Dimensions.PADDING_SIZE_8),
//                   CustomTextField(
//                     focusNode: cont.bankCardNumberFocus,
//                     borderColor: AppColors.kTransparent,
//                     keyboardType: TextInputType.number,
//                     bgColor: AppColors.kWhite,
//                     controller: cont.txtBankCardNumberCont,
//                     hintText: "1234 1234 1234 1234",
//                     inputFormatters: [
//                       FilteringTextInputFormatter.digitsOnly,
//                       LengthLimitingTextInputFormatter(19),
//                       CardNumberFormatter(),
//                       // To limit the card number length
//                       // You can create a custom formatter to handle spaces between digits if needed
//                     ],
//                     onFieldSubmitted: (_) {
//                       FocusScope.of(context).requestFocus(cont.bankExpiryDateFocus);
//                     },
//                   ),
//                   const SizedBox(height: Dimensions.PADDING_SIZE_10),
//                   Row(
//                     children: [
//                       Flexible(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               AppLocalizations.of(context)!.expiryDate,
//                               style: FontSize.txt14_600,
//                             ),
//                             const SizedBox(height: Dimensions.PADDING_SIZE_8),
//                             CustomTextField(
//                               focusNode: cont.bankExpiryDateFocus,
//                               borderColor: AppColors.kTransparent,
//                               keyboardType: TextInputType.number,
//                               bgColor: AppColors.kWhite,
//                               controller: cont.txtBankExpiryDateCont,
//                               hintText: "MM/YYYY",
//                               inputFormatters: [
//                                 FilteringTextInputFormatter.digitsOnly,
//                                 LengthLimitingTextInputFormatter(7),
//                                 CardExpiryInputFormatter(),
//                               ],
//                               onFieldSubmitted: (_) {
//                                 FocusScope.of(context).requestFocus(cont.cvcFocus);
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: Dimensions.PADDING_SIZE_10),
//                       Flexible(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               "CVV",
//                               style: FontSize.txt14_600,
//                             ),
//                             const SizedBox(height: Dimensions.PADDING_SIZE_8),
//                             CustomTextField(
//                               focusNode: cont.cvcFocus,
//                               borderColor: AppColors.kTransparent,
//                               keyboardType: TextInputType.number,
//                               bgColor: AppColors.kWhite,
//                               controller: cont.txtCvcCont,
//                               maxLength: 3,
//                               hintText: "123",
//                               inputFormatters: [
//                                 FilteringTextInputFormatter.digitsOnly,
//                               ],
//                               onFieldSubmitted: (_) {
//                                 FocusScope.of(context).unfocus(); // Unfocus the keyboard when done
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_16),
//             child: CustomButtonGradient(
//               onTap: () {
//                 if (cont.txtBankNameCont.text.trim().isNotEmpty &&
//                     cont.txtBankCardNumberCont.text.trim().isNotEmpty &&
//                     cont.txtBankExpiryDateCont.text.trim().isNotEmpty &&
//                     cont.txtCvcCont.text.trim().isNotEmpty) {
//                   cont.userModel.providerBank = ProviderBank(
//                     bankName: cont.txtBankNameCont.text,
//                     bankCardNumber: cont.txtBankCardNumberCont.text,
//                     cardExpiryDate: cont.txtBankExpiryDateCont.text,
//                     cvv: cont.txtCvcCont.text,
//                   );
//                   AccountSetupRepo _accountSetupRepo = Get.find();
//                   _accountSetupRepo.saveUserData(cont.userModel);
//                   cont.update(['PersonalInfoForm5']);
//                   context.pop();
//                 } else {
//                   showCustomSnackBar(context: context, text: 'All fields are mendatory');
//                 }
//               },
//               text: AppLocalizations.of(context)!.addAccount,
//               vertical: 15,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(24),
//                 gradient: const LinearGradient(
//                     colors: AppColors.kDashboardGradient,
//                     stops: [0, 1],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight),
//               ),
//               textColor: AppColors.kWhite,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class CardNumberFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue previousValue,
//     TextEditingValue nextValue,
//   ) {
//     var inputText = nextValue.text;
//
//     if (nextValue.selection.baseOffset == 0) {
//       return nextValue;
//     }
//
//     var bufferString = StringBuffer();
//     for (int i = 0; i < inputText.length; i++) {
//       bufferString.write(inputText[i]);
//       var nonZeroIndexValue = i + 1;
//       if (nonZeroIndexValue % 4 == 0 && nonZeroIndexValue != inputText.length) {
//         bufferString.write(' ');
//       }
//     }
//
//     var string = bufferString.toString();
//     return nextValue.copyWith(
//       text: string,
//       selection: TextSelection.collapsed(
//         offset: string.length,
//       ),
//     );
//   }
// }
//
// // You can create custom formatters if needed
//
// class CardExpiryInputFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
//     var text = newValue.text;
//
//     // Ensure only digits and the slash are entered
//     text = text.replaceAll(RegExp(r'[^\d/]'), '');
//
//     // Add a slash after the month if it's not already there and correct length is reached
//     if (text.length > 2 && !text.contains('/')) {
//       text = text.substring(0, 2) + '/' + text.substring(2);
//     }
//
//     // Prevent entering more than the required characters for MM/YYYY
//     if (text.length > 7) {
//       text = text.substring(0, 7);
//     }
//
//     return TextEditingValue(
//       text: text,
//       selection: TextSelection.collapsed(offset: text.length),
//     );
//   }
// }
