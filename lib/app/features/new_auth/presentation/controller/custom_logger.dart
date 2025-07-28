// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:get/get_state_manager/src/simple/get_controllers.dart';

// class CustomLogger extends GetxController {
//   Future<void> sendLog(String message, String fileName) async {
//     return;
//     // await Firebase.initializeApp(
//     //     options: const FirebaseOptions(
//     //         apiKey: 'AIzaSyCVtTdmSpG8lBPXCb0ZwInzPry2x1P939Y',
//     //         appId: '1:673392268288:ios:bf205b5f1311656878f4e5',
//     //         messagingSenderId: '673392268288',
//     //         projectId: 'jothidam-6a4d1',
//     //         storageBucket: 'jothidam-6a4d1.firebasestorage.app'));
//     FirebaseFirestore db = FirebaseFirestore.instance;
//     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//     Map<String, dynamic>? deviceInfoData;
//     Map<String, dynamic>? androidInfoData;
//     await deviceInfo.deviceInfo.then((value) {
//       deviceInfoData = value.data;
//     });
//     await deviceInfo.androidInfo.then((value) {
//       androidInfoData = value.data;
//     });

//     await db.collection('logs').add({
//       'message': message,
//       'fileName': fileName,
//       'deviceBrand': androidInfoData?['brand'],
//       'manufacturer': androidInfoData?['manufacturer'],
//       'android': androidInfoData?['release'],
//       'deviceId': deviceInfoData?['id'],
//       'securityPatch': deviceInfoData?['securityPatch'],
//       'timestamp': DateTime.now().toIso8601String(),
//     });
//   }
// }
