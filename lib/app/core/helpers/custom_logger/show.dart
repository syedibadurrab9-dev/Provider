
import 'package:flutter/foundation.dart';

class Show {
  static const bool _show = true;
  static void log(String? id, String message, bool isError) {
    if (_show && kDebugMode) {
      String s2 = '';
      if (isError) {
        s2 = 'Type : ERROR';
      } else {
        s2 = 'Type: LOG';
      }
    }
  }
}
