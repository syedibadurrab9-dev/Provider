import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/otp_verification_dialog.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

class NewSignupController extends GetxController {
  String loaderMessage = 'Initializing... ';
  String clientId = '6b9f491d-95c3-4451-96f6-5ef576e6d372';
  String redirectUri = Uri.encodeComponent(
      'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  TextEditingController otpController = TextEditingController();
  late WebViewController controller;
  bool isLoading = false;
  bool isErrorOccured = false;
  Timer? _messageCheckTimer;
  bool isCodeVerified = false;
  bool proceedToPassword = false;
  bool isVerificationDialogOpened = false;
  bool isSignupPageLoaded = false;
  String mainButtonText = 'Get started';
  bool? isAzureRespondedByEmail;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    isAzureRespondedByEmail = null;
    loadAzurePage();
  }

  bool isEmailAddressValid(String email) {
    if (email.isEmpty) {
      Get.snackbar('Error', 'Email is required',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Invalid email address',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
    return true;
  }

  Future<void> sendVerificationCode() async {
    Get.focusScope?.unfocus();
    Get.back();
    isLoading = true;
    update(['button']);
    isVerificationDialogOpened = false;

    log('Email addrss got is ${emailController.text.trim()}');

    try {
      await controller.runJavaScript('''
        (function() {
          const emailInput = document.querySelector('input[id="email"]');
          const sendCodeButton = document.querySelector('button[aria-label="Send verification code"]');
          
          if (emailInput && sendCodeButton) {
            emailInput.value = '${emailController.text.trim()}';
           
          }
             setTimeout(() => {
              sendCodeButton.click();
            
          }, 500);
        })();
      ''');
      isAzureRespondedByEmail = null;
      startMessageChecking();
    } catch (e) {
      log('Error sending verification code: $e');
    }
  }

  void startMessageChecking() {
    _messageCheckTimer?.cancel();
    _messageCheckTimer =
        Timer.periodic(const Duration(milliseconds: 700), (timer) {
      checkMessages();
    });

    Future.delayed(const Duration(seconds: 5), () {
      _messageCheckTimer?.cancel();
    });
  }

  Future<void> addDelayToEmailMessage() async {
    if (isAzureRespondedByEmail != null) {
      await Future.delayed(const Duration(seconds: 5));
      isAzureRespondedByEmail = null;
    }
  }

  Future<void> checkMessages() async {
    try {
      final result = await controller.runJavaScriptReturningResult('''
      (function() {
        function getVisibleMessage() {
        
          const successElement = document.getElementById('emailVerificationControl_success_message');
          if (successElement && 
              successElement.getAttribute('aria-hidden') === 'false' &&
              successElement.textContent.includes('verified')) {
            return {
              text: successElement.textContent,
              type: 'success'
            };
          }
          
          const selectors = [
            '#emailVerificationControl_info_message',
            '#emailVerificationControl_error_message',
            '#emailVerificationControl_label',
            '.error',
            '[role="alert"]'
          ];
          
          for (const selector of selectors) {
            const elements = document.querySelectorAll(selector);
            for (const element of elements) {
              if (element && 
                  element.textContent && 
                  element.style.display !== 'none' && 
                  element.getAttribute('aria-hidden') !== 'true') {
                return {
                  text: element.textContent,
                  type: element.className.includes('error') || 
                        element.id.includes('error') ? 'error' : 
                        element.id.includes('success') ? 'success' : 'info'
                };
              }
            }
          }
          return null;
        }
        
        return getVisibleMessage();
      })();
    ''');

      if (result != null && result.toString() != 'null') {
        final message = json.decode(result.toString());
        log('Got JS message ${message.toString()}');

        var statusMessage = message['text'];
        if (message['type'] == 'success' &&
            message['text'].toLowerCase().contains('code has been sent')) {
          log('Code sent successfully');

          isLoading = false;
          isAzureRespondedByEmail = true;
          addDelayToEmailMessage();

          update(['signupScreen']);

          if (!isVerificationDialogOpened) {
            isVerificationDialogOpened = true;
            Get.dialog(
                    barrierDismissible: false,
                    OtpVerificationDialog(email: emailController.text.trim()))
                .then((value) {
              isVerificationDialogOpened = false;
            });
          }
        } else {
          isLoading = false;
          update(['signupScreen']);
          if (isAzureRespondedByEmail == null) {
            isAzureRespondedByEmail = false;
            Get.snackbar('Error', statusMessage.toString(),
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white);

            addDelayToEmailMessage();
          }
          return;
        }

        if (message['type'] == 'success' &&
            message['text'].toLowerCase().contains('verified')) {
          log(statusMessage.toString());
          Get.focusScope?.unfocus();

          isLoading = false;
          Get.back();

          proceedToPassword = true;
          mainButtonText = 'Create Account';
          update(['button', 'signupScreen']);
        } else if (message['type'] == 'error') {
          isLoading = false;
          update(['otpDialog']);
          Get.snackbar('Error', statusMessage.toString(),
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white);
        }
      }
    } catch (e) {
      log('Error checking messages: $e');
    }
  }

  Future<void> verifyCode() async {
    Get.focusScope?.unfocus();
    isLoading = true;
    update(['otpDialog']);
    log('Got verification code ${otpController.text}');
    String code = otpController.text.trim();

    try {
      await controller.runJavaScript('''
      (function() {
        const codeInput = document.querySelector('input[id="emailVerificationCode"]');
        const verifyButton = document.querySelector('button[id="emailVerificationControl_but_verify_code"]');
        
        if (codeInput && verifyButton) {
          codeInput.value = '$code';

   setTimeout(() => {
             verifyButton.click();
          }, 500);

        
        }
      })();
    ''');

      await Future.delayed(const Duration(seconds: 10));

      final result = await controller.runJavaScriptReturningResult('''
      (function() {
        // Check for success message
        const successElement = document.getElementById('emailVerificationControl_success_message');
        if (successElement && 
            successElement.getAttribute('aria-hidden') === 'false' &&
            successElement.textContent.includes('verified')) {
          return { status: 'success', message: successElement.textContent };
        }
        
        // Check for error message
        const errorElement = document.getElementById('emailVerificationControl_error_message');
        if (errorElement && 
            errorElement.getAttribute('aria-hidden') === 'false' &&
            errorElement.style.display !== 'none') {
          return { status: 'error', message: errorElement.textContent };
        }
        
        // Check if password fields are visible (another way to verify success)
        const passwordField = document.querySelector('input[aria-label="New Password"]');
        if (passwordField && window.getComputedStyle(passwordField).display !== 'none') {
          return { status: 'success', message: 'Email verified successfully' };
        }
        
        return { status: 'error', message: 'Verification code is not valid' };
      })();
    ''');

      final response = json.decode(result.toString());
      log('Verification response: $response');

      if (response['status'] == 'success' &&
          response['message'].toString().toLowerCase().contains('verified')) {
        isCodeVerified = true;

        isLoading = false;
        update([
          'otpDialog',
        ]);
        Get.back();
        Get.snackbar(
            'Success', 'Email verified successfully, Please set you password',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white);

        log('Code verification message : ${response['message']}');
        proceedToPassword = true;

        update(['signupScreen', 'button']);
      } else if (response.toString().contains('code is not valid')) {
        isLoading = false;

        update(['otpDialog']);

        Get.snackbar('Error', 'Verification code does not match',
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            colorText: Colors.white);
      } else {
        isCodeVerified = false;
        isLoading = false;
        update(['otpDialog']);

        log('Code verification message : ${response['message']}');
        Get.snackbar('Error', response['message'].toString(),
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      log('Error in verifying code $e');
    }
  }

  void resendCode() async {
    try {
      await controller.runJavaScript('''
      (function() {
       
        const verifyButton = document.querySelector('button[id="emailVerificationControl_but_send_new_code"]');
         setTimeout(() => {
             verifyButton.click();
          }, 500);
        
      
      })();
    ''');
      startMessageChecking();
    } catch (e) {
      log('Error in sending new code $e');
    }
  }

  bool validatePassword(String password) {
    bool hasMinLength = password.length >= 8;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumber = password.contains(RegExp(r'\d'));

    if (hasMinLength && hasUppercase && hasLowercase && hasNumber) {
      return true;
    } else {
      Get.snackbar(
          'Error',
          'Password must contain at least 8 characters, '
              'one uppercase letter, one lowercase letter, and one number',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
  }

  Future<void> createAccount() async {
    isLoading = true;
    update(['signupScreen']);

    try {
      await controller.runJavaScript('''
      (function() {
        const newPasswordInput = document.querySelector('input[id="newPassword"]');
        const confirmPasswordInput = document.querySelector('input[id="reenterPassword"]');
        const createButton = document.querySelector('button[type="submit"]');
        
        if (newPasswordInput && confirmPasswordInput && createButton) {
          newPasswordInput.value = '${passwordController.text}';
          confirmPasswordInput.value = '${passwordController.text}';
     setTimeout(() => {
              createButton.click();
          }, 500);

        
        }
      })();
    ''');
      log('password entered');
    } catch (e) {
      log('Error creating account: $e');
    }
  }

  Future<void> loadAzurePage() async {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {
            log('Page started loading: $url');
          },
          onPageFinished: (String url) async {
            log('Page finished loading: $url');
            if (url.contains('b2clogin.com') &&
                !url.contains('CombinedSigninAndSignup')) {
              // Start with signup flow
              log('Azure login page loaded now navigating to signup page');

              await Future.delayed(const Duration(milliseconds: 800));
              await navigateToSignupPage();
            }
            if (url.contains('CombinedSigninAndSignup')) {
              log('we are on sign up page');
              isSignupPageLoaded = true;
              loaderMessage = 'Powered by Azure ';
              update(['signupScreen']);
            }
          },
          onHttpError: (HttpResponseError error) {
            Get.snackbar('Something went wrong',
                'We are having trouble connecting to our server, please try again',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white);
            isSignupPageLoaded = false;
            isErrorOccured = true;
            mainButtonText = 'Tap to retry';
            update(['signupScreen']);
          },
          onWebResourceError: (WebResourceError error) {
            Get.snackbar('Something went wrong',
                'We are having trouble connecting to our server, please try again',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white);
            isSignupPageLoaded = false;
            isErrorOccured = true;
            mainButtonText = 'Tap to retry';
            log('Error: ${error.description}');
            update(['signupScreen']);
          },
          onNavigationRequest: (NavigationRequest request) {
            log('Navigation request: ${request.url}');
            if (request.url.startsWith('msauth://com.aarudam.provider') &&
                request.url.contains('code=')) {
              log('Code received');
              performAutoLogin(request.url);

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    loadAuthPage();
  }

  void performAutoLogin(String url) async {
    log('Redirect URL: $url');
    Uri uri = Uri.parse(url);
    String? code = uri.queryParameters['code'];

    if (code != null) {
      log('Code received: $code');

      isLoading = false;
      try {
        final response = await http.post(
          Uri.parse(
              'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/token'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'grant_type': 'authorization_code',
            'client_id': clientId,
            'scope': 'openid profile offline_access',
            'code': code,
            'redirect_uri': redirectUri,
          },
        );

        if (response.statusCode == 200) {
          await controller.clearLocalStorage();
          await controller.clearCache();
          final String token =
              json.decode(response.body)['id_token'].toString();
          log('Token is: $token');
          Get.dialog(DialogPopup(
            text: 'Account created\nPerforming auto login...',
            onConfirm: null,
            canCancel: false,
            showHeader: false,
            showProgressIndicator: true,
          ));

          Get.find<AuthController>().performAutoLogin(token);
        } else {
          throw Exception('Token exchange failed: ${response.statusCode}');
        }
      } catch (e) {
        log('Error: $e');
      }
    }
  }

  void loadAuthPage() {
    controller.loadRequest(Uri.parse(
        'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize'
        '?client_id=$clientId'
        '&response_type=code'
        '&redirect_uri=$redirectUri'
        '&response_mode=query'
        '&scope=${Uri.encodeComponent('openid profile offline_access')}'
        '&prompt=login'));
  }

  Future<void> navigateToSignupPage() async {
    await controller.runJavaScript('''
                (function() {
                  function waitForElement() {
                    return new Promise((resolve) => {
                      let attempts = 0;
                      const maxAttempts = 10;
                      
                      function check() {
                        attempts++;
                        const elements = document.querySelectorAll('a, button');
                        let signupElement = null;
                        
                        for (let element of elements) {
                          const text = (element.textContent || '').toLowerCase();
                          if (
                              element.id === 'createAccount') {
                            signupElement = element;
                            break;
                          }
                        }
                        
                        if (signupElement) {
                          resolve(signupElement);
                        } else if (attempts < maxAttempts) {
                          setTimeout(check, 500);
                        } else {
                          resolve(null);
                        }
                      }
                      
                      check();
                    });
                  }

                  waitForElement().then((element) => {
                    if (element) {
                      console.log('Found signup element:', element);
                      element.click();
                    } else {
                      console.log('Signup element not found after multiple attempts');
                    }
                  });
                })();
              ''');
  }
}
