class ApiConstants {
  // KEYS
  static const String baseUrl =
      "https://providerdev-cfaxhjhafycydmg4.centralindia-01.azurewebsites.net/aarudam";
  // static const String BASE_URL2 =
  //     "https://jothidamgateway.runasp.net/gateway/"; //Provider keyword for file upload, profiderProfile,
  static const String POSTPROVIDER = "/provider/ProviderProfile/";
  static const String POSTPROVIDERFILE = "/provider/ProviderProfile/upload";
  static const String PUTPROVIDER = "/provider/ProviderProfile/update-provider";
  static const String GetPROVIDER =
      "/provider/ProviderProfile/provider-profile/";
  static const String Register = "/Account/Register";
  static const String Validate = "/Account/ValidateUser";
  static const String Login = "/Account/Login";

// static const String PURCHASEKEY_IOS = "appl_yhazeExCNmkzkvNwFSRaxRkMySg";
// static const String PURCHASEKEY_ANDRIOD = "goog_IdVUIgNlTsdwdMjRiFCscLZLMvg";
// static const String TOKEN = "Token";
}

class LocalConstants {
  static const String AccountSetup = 'Account_setup';
  static const String CurrentPageIndex = 'CurrentPageIndex';
  static const String CurrentPageIndex2 = 'CurrentPageIndex2';
  static const String VerificationStatus = 'VerificationStatus';
  static const String TokenData = 'TokenData';
  static const String LoginModel = 'LoginModel';
  static const String Language_Code = 'language_code';
  static const String Fcm_Token = 'Fcm_Token';
}

class RouteConstant {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String verifyOtp = '/verifyOtp';
  static const String verificationSuccessPage = '/VerificationSuccessPage';
  static const String verifyOtpOkay = '/verifyOtpOkay';
  static const String accountSetup = '/accountSetup';
  static const String accountSetup2 = '/accountSetup2';
  static const String verifySuccessScreen = '/verifySuccessScreen';
  static const String termsAndConditions = '/termsAndConditions';
  static const String setCharges = '/setCharges';
  static const String splashScreen = '/splashScreen';
  static const String setAvailability = '/setAvailability';
  static const String manageAvailability = '/manageAvailability';
  static const String manageProfile = '/manageProfile';
  static const String callHistory = '/callHistory';
  static const String transactionDetail = '/transactionDetail';
  static const String myMeetings = '/myMeetings';
  static const String videoPage = '/videoPage';
  static const String videoStreamScreen = '/videoStreamScreen';
  static const String receivingCall = '/receivingCall';
  static const String customReceivingCall = '/customReceivingCall';
  static const String customIncomingCallScreen = '/customIncomingCallScreen';
  static const String customInitCallFromNotification =
      '/customInitCallFromNotification';
  static const String customIncomingInitScreen = '/customIncomingInitScreen';
  static const String customUnderDevelopmentScreen =
      '/customUnderDevelopmentScreen';

  static const String callScreen = '/callScreen';
}
