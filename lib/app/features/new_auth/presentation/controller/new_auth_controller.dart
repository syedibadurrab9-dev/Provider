import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

class NewAuthController extends GetxController {
  WebViewController? controller;
  final pageController = PageController();
  final emailController = TextEditingController();
  RxBool isLoading = false.obs;
  RxBool isEmailValid = true.obs;
  RxBool isPasswordValid = true.obs;
  RxBool isConfirmPasswordValid = true.obs;
  RxBool isOTPValid = true.obs;
  RxString fieldValidationMessage = ''.obs;
  final otpController = TextEditingController();
  RxBool isAzureLoginPageLoaded = false.obs;
  RxBool isAzureSignUpPageLoaded = false.obs;
  Timer? _messageCheckTimer;
  RxBool isCodeVerified = false.obs;
  bool isMovedToCodePage = false;
  bool isMovedToPasswordPage = false;
  final TextEditingController passwordController = TextEditingController();
  bool isNewCodeSent = false;

  void waitForNewCode() async {
    await Future.delayed(const Duration(seconds: 5));
    if (isNewCodeSent) {
      isNewCodeSent = false;
    } else {
      return;
    }
  }

  Future<void> loadAzurePage() async {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) async {
            log('Page started loading: $url');
          },
          onPageFinished: (String url) async {
            log('Page finished loading: $url');

            if (url.contains('b2clogin.com') &&
                !url.contains('CombinedSigninAndSignup')) {
              // Start with signup flow
              log('Azure login page loaded now navigating to signup page');

              isAzureLoginPageLoaded.value = true;
              await Future.delayed(Duration(milliseconds: 800));
              await navigateToSignupPage();
            }
            if (url.contains('CombinedSigninAndSignup')) {
              log('we are on sign up page');

              isAzureSignUpPageLoaded.value = true;
            }
          },
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {
            log('Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            log('Navigation request: ${request.url}');
            if (request.url.startsWith(
                    'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D') &&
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
      StorageController().saveAzureCode(code);

      Get.dialog(DialogPopup(
        showHeader: false,
        text: 'Account created\nPerforming auto login...',
        onConfirm: null,
        canCancel: false,
        showProgressIndicator: true,
      ));
      await controller?.clearLocalStorage();
      await controller?.clearCache();
      isLoading.value = false;
      try {
        final response = await http.post(
          Uri.parse(
              'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize/token'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'grant_type': 'authorization_code',
            'client_id': '6b9f491d-95c3-4451-96f6-5ef576e6d372',
            'scope': 'openid profile offline_access',
            'code': code,
            'redirect_uri':
                'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D',
          },
        );

        if (response.statusCode == 200) {
          final String token =
              json.decode(response.body)['id_token'].toString();
          log('Token is: $token');

          // Get.find<AuthController>().performAutoLogin(token);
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
    String clientId = '6b9f491d-95c3-4451-96f6-5ef576e6d372';
    String redirectUri = Uri.encodeComponent(
        'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');

    controller?.loadRequest(Uri.parse(
        'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize'
        '?client_id=$clientId'
        '&response_type=code'
        '&redirect_uri=$redirectUri'
        '&response_mode=query'
        '&scope=${Uri.encodeComponent('openid profile offline_access')}'
        '&prompt=login'));
  }

  Future<void> navigateToSignupPage() async {
    await controller?.runJavaScript('''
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

  bool isEmailAddressValid(String email) {
    if (email.isEmpty) {
      fieldValidationMessage.value = 'Email is required';
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      fieldValidationMessage.value = 'Invalid email address';
      return false;
    }
    return true;
  }

  Future<void> sendVerificationCode() async {
    Get.back();
    Get.focusScope?.unfocus();
    isLoading.value = true;
    log('Email addrss got is ${emailController.text.trim()}');

    try {
      await controller?.runJavaScript('''
        (function() {
          const emailInput = document.querySelector('input[type="email"]');
          const sendCodeButton = document.querySelector('button[aria-label="Send verification code"]');
          
          if (emailInput && sendCodeButton) {
            emailInput.value = '${emailController.text.trim()}';
           
          }
             setTimeout(() => {
              sendCodeButton.click();
            
          }, 500);
        })();
      ''');
      startMessageChecking();
    } catch (e) {
      log('Error sending verification code: $e');
    }
  }

  void startMessageChecking() {
    _messageCheckTimer?.cancel();
    _messageCheckTimer =
        Timer.periodic(const Duration(milliseconds: 500), (timer) {
      checkMessages();
    });

    Future.delayed(const Duration(seconds: 5), () {
      _messageCheckTimer?.cancel();
    });
  }

  Future<void> checkMessages() async {
    try {
      final result = await controller?.runJavaScriptReturningResult('''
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
          if (pageController.page == 0) {
            proceedToPageTwo();
          } else {
            if (!isNewCodeSent) {
              Get.snackbar('Success', 'Code has been sent to your inbox',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white);
              isNewCodeSent = true;
              waitForNewCode();
            }
          }
        } else {
          isLoading.value = false;
          fieldValidationMessage.value = message['text'].toString();
        }

        if (message['type'] == 'success' &&
            message['text'].toLowerCase().contains('verified')) {
          log(statusMessage.toString());
        } else if (message['type'] == 'error') {}
      }
    } catch (e) {
      log('Error checking messages: $e');
    }
  }

  void disposeWebView() async {
    controller?.runJavaScript('''
    if (window.currentObserver) {
      window.currentObserver.disconnect();
      window.currentObserver = null;
    }
  ''');
  }

  bool validateOtp(String otp) {
    if (otp.length > 6 || otp.length < 6 || otp.isEmpty) {
      fieldValidationMessage.value = 'Invalid OTP';
      return false;
    }
    Get.focusScope?.unfocus();
    return true;
  }

  Future<void> verifyCode() async {
    isLoading.value = true;
    fieldValidationMessage.value = '';

    try {
      await controller?.runJavaScript('''
      (function() {
        const codeInput = document.querySelector('input[aria-label="Verification Code"]');
        const verifyButton = document.querySelector('button[aria-label="Verify code"]');
        
        if (codeInput && verifyButton) {
          codeInput.value = '${otpController.text}';

   setTimeout(() => {
             verifyButton.click();
          }, 500);

        
        }
      })();
    ''');

      await Future.delayed(const Duration(seconds: 3));

      final result = await controller?.runJavaScriptReturningResult('''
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
        isCodeVerified.value = true;

        log('Code verification message : ${response['message']}');
        proceedToPageThree();
      } else if (response.toString().contains('does not match')) {
        fieldValidationMessage.value = 'Invalid OTP';
        isLoading.value = false;
      } else {
        isCodeVerified.value;
        log('Code verification message : ${response['message']}');
      }
    } catch (e) {
      log('Error in verifying code $e');
    }
  }

  bool validatePassword(String password) {
    const String validationHint = '❌ Weak password';

    bool hasMinLength = password.length >= 8;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumber = password.contains(RegExp(r'\d'));

    if (hasMinLength && hasUppercase && hasLowercase && hasNumber) {
      fieldValidationMessage.value = '✅ Password is strong.';
      return true;
    } else {
      fieldValidationMessage.value = validationHint;
      return false;
    }
  }

  void resendCode() async {
    try {
      await controller?.runJavaScript('''
      (function() {
       
        const verifyButton = document.querySelector('button[aria-label="Send new code"]');
         setTimeout(() => {
             verifyButton.click();
          }, 500);
        
      
      })();
    ''');
      startMessageChecking();
      //   await Future.delayed(const Duration(seconds: 3));

      //   final result = await controller?.runJavaScriptReturningResult('''
      //   (function() {
      //     // Check for success message
      //     const successElement = document.getElementById('emailVerificationControl_success_message');
      //     if (successElement &&
      //         successElement.getAttribute('aria-hidden') === 'false' &&
      //         successElement.textContent.includes('verified')) {
      //       return { status: 'success', message: successElement.textContent };
      //     }

      //     // Check for error message
      //     const errorElement = document.getElementById('emailVerificationControl_error_message');
      //     if (errorElement &&
      //         errorElement.getAttribute('aria-hidden') === 'false' &&
      //         errorElement.style.display !== 'none') {
      //       return { status: 'error', message: errorElement.textContent };
      //     }

      //     // Check if password fields are visible (another way to verify success)
      //     const passwordField = document.querySelector('input[aria-label="New Password"]');
      //     if (passwordField && window.getComputedStyle(passwordField).display !== 'none') {
      //       return { status: 'success', message: 'Email verified successfully' };
      //     }

      //     return { status: 'error', message: 'Verification code is not valid' };
      //   })();
      // ''');

      //   final response = json.decode(result.toString());
      //   log('Resend code response: $response');

      //   if (response['status'] == 'success' &&
      //       response['message']
      //           .toString()
      //           .toLowerCase()
      //           .contains('has been sent')) {
      //     log('Resend Code verification message : ${response['message']}');
      //   } else {
      //     log('Resend Code verification message : ${response['message']}');
      //   }
    } catch (e) {
      log('Error in sending new code $e');
    }
  }

  Future<void> createAccount() async {
    isLoading.value = true;
    fieldValidationMessage.value = '';

    try {
      await controller?.runJavaScript('''
      (function() {
        const newPasswordInput = document.querySelector('input[aria-label="New Password"]');
        const confirmPasswordInput = document.querySelector('input[aria-label="Confirm New Password"]');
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
      await Future.delayed(Duration(seconds: 4));
      final result = await controller?.runJavaScriptReturningResult('''
      (function() {
        const errorElement = document.getElementById('claimVerificationServerError');
        if (errorElement && 
            errorElement.style.display !== 'none' && 
            errorElement.getAttribute('aria-hidden') === 'false') {
          return {
            hasError: true,
            message: errorElement.textContent
          };
        }
        return {
          hasError: false,
          message: ''
        };
      })();
    ''');
      if (result != null) {
        final response = json.decode(result.toString());
        if (response['hasError']) {
          log('Account creation error: ${response['message']}');

          // Update the UI to show the error message
          fieldValidationMessage.value = 'User already exists';
          isLoading.value = false;
        } else {
          log('No error detected, account creation might be successful');
        }
      }
    } catch (e) {
      log('Error creating account: $e');
    }
  }

  void proceedToPageThree() {
    if (!isMovedToPasswordPage) {
      isMovedToPasswordPage = true;
      isLoading.value = false;

      fieldValidationMessage.value = '';
      pageController.nextPage(
          duration: Duration(milliseconds: 1000), curve: Curves.ease);
    }
  }

  void proceedToPageTwo() async {
    if (!isMovedToCodePage) {
      isMovedToCodePage = true;
      pageController.nextPage(
          duration: Duration(milliseconds: 1000), curve: Curves.ease);
      isLoading.value = false;
      fieldValidationMessage.value = '';
    }
  }
}
