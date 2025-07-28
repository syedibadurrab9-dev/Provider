// import 'package:flutter/material.dart';

// import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
// import 'package:jothidam/app/core/widgets/customButtonGradient.dart';

// import 'package:jothidam/app/features/calling/presentation/widgets/going_to_dashboard_dialog.dart';

// class CallEndedScreen extends StatelessWidget {
//   const CallEndedScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: PreferredSize(
//           preferredSize: const Size(double.infinity, 200),
//           child: CustomHeader(onBackPressed: () {}, title: 'Call ended')),
//       body: Column(
//         mainAxisSize: MainAxisSize.max,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 100),
//             child: CustomButtonGradient(
//                 onTap: () async {
//                   showDialog(
//                     barrierDismissible: false,
//                     context: context,
//                     builder: (context) {
//                       return const GoingToDashboardDialog();
//                     },
//                   );
//                 },
//                 text: 'Back to Dashboard'),
//           )
//         ],
//       ),
//     );
//   }
// }
