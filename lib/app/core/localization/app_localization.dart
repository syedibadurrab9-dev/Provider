import 'package:get/get.dart';
import 'package:jothidam/app/core/localization/ta_in/ta_in_translations.dart';

import 'en_us/en_us_translations.dart';

class AppLocalization extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': enUs,
        'ta_IN': taIn,
      };
}
