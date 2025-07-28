import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/forget_password_otp_dialog.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NewForgetPasswordController extends GetxController {
  late WebViewController controller;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool isErrorOccured = false;
  bool isGotCode = false;
  bool proceedToPassword = false;
  bool isLoading = false;
  String mainButtonText = 'Change Password';
  bool sendingCode = false;
  bool emailVerified = false;
  String clientId = '6b9f491d-95c3-4451-96f6-5ef576e6d372';
  String redirectUri = Uri.encodeComponent(
      'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');
  bool isInitialPageLoaded = false;
  bool isForgotPasswordPageLoaded = false;
  Timer? _messageCheckTimer;
  bool isVerificationDialogOpened = false;
  final TextEditingController otpController = TextEditingController();
  bool? isAzureRespondedByEmail;
  bool isNavigatingToPassword = false;
  bool showPasswordFields = true;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    initalizeWebView();
  }

  Future<void> initalizeWebView() async {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {
            log('Page started loading: $url');
            if (emailVerified) {
              isNavigatingToPassword = true;
            }
          },
          onPageFinished: (String url) async {
            log('Page finished loading: $url');

            if (url.contains('b2clogin.com') &&
                !url.contains('claimsexchange=ForgotPassword')) {
              isInitialPageLoaded = true;

              await navigateToForgetPasswordPage();
            } else if (url.contains('claimsexchange=ForgotPassword')) {
              isForgotPasswordPageLoaded = true;
            } else if (url.contains('SelfAsserted/confirmed?csrf_token')) {
              proceedToPassword = true;
              log('Azure password page loaded : $url');
            }
          },
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {
            log('Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            log('Navigation request: ${request.url}');
            if (request.url.startsWith(
                'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D')) {
              Get.closeAllSnackbars();
              Get.dialog(DialogPopup(
                addSpacing: false,
                canCancel: true,
                text: 'Password changed successfully. Please login now',
                onConfirm: () {
                  Get.back();
                  Get.back();
                },
              ));

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    // await clearWebViewData();
    loadAuthPage();
  }

  Future<void> navigateToForgetPasswordPage() async {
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
                              element.id === 'forgotPassword') {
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
                      console.log('Found forget password button:', element);
                      element.click();
                    } else {
                      console.log('forget password element not found after multiple attempts');
                    }
                  });
                })();
              ''');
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
    emailController.text = email;
    return true;
  }

  Future<void> sendVerificationCode() async {
    Get.back();
    Get.closeCurrentSnackbar();
    Get.focusScope?.unfocus();
    sendingCode = true;
    update(['forgetPasswordScreen']);
    log('Email addrss got is ${emailController.text.trim()}');

    try {
      await controller.runJavaScript('''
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
        Timer.periodic(const Duration(milliseconds: 600), (timer) {
      checkMessages();
    });

    Future.delayed(const Duration(seconds: 3), () {
      _messageCheckTimer?.cancel();
    });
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

          if (!isVerificationDialogOpened) {
            isVerificationDialogOpened = true;
            Get.dialog(
                    barrierDismissible: false,
                    ForgetPasswordOtpDialog(email: emailController.text.trim()))
                .then((value) {
              isVerificationDialogOpened = false;
              isLoading = false;
              update(['forgetPasswordScreen']);
            });
          }
        } else {
          isLoading = false;
          update(['forgetPasswordScreen']);
          if (isAzureRespondedByEmail == null) {
            isAzureRespondedByEmail = false;
            Get.snackbar('Error', statusMessage.toString(),
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white);

            addDelayToEmailMessage();
          }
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

  Future<void> addDelayToEmailMessage() async {
    if (isAzureRespondedByEmail != null) {
      await Future.delayed(const Duration(seconds: 5));
      isAzureRespondedByEmail = null;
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

      await Future.delayed(const Duration(seconds: 3));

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
        emailVerified = true;

        isLoading = false;
        sendingCode = false;
        update([
          'otpDialog',
        ]);
        Get.back();
        Get.snackbar(
            'Success', 'Email verified successfully, Please set you password',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        // If continue button exists and is not disabled, click it

        await controller.runJavaScript('''\
          (function() {
            const continueButton = document.querySelector('button[id="continue"]');
            if (continueButton) {
              continueButton.click();
            }
          })();
        ''');
        await Future.delayed(Duration(seconds: 2));
        if (!isNavigatingToPassword) {
          Get.snackbar(
              'Error', 'An account could not be found for the provided Email.',
              colorText: Colors.white, backgroundColor: Colors.red);
          isLoading = false;
          showPasswordFields = false;
          update(['forgetPasswordScreen']);
          return;
        }

        log('Code verification message : ${response['message']}');
        proceedToPassword = true;

        update(['forgetPasswordScreen']);
      } else if (response.toString().contains('code is not valid')) {
        isLoading = false;
        sendingCode = false;

        update(['otpDialog', 'forgetPasswordScreen']);

        Get.snackbar('Error', 'Verification code does not match',
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            colorText: Colors.white);
      } else {
        emailVerified = false;
        sendingCode = false;
        isLoading = false;
        update(['otpDialog', 'forgetPasswordScreen']);

        log('Code verification message : ${response['message']}');
        Get.snackbar('Error', response['message'].toString(),
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      log('Error in verifying code $e');
      emailVerified = false;
      isLoading = false;
      update(['otpDialog']);
    }
  }

  Future<void> resendCode() async {
    Get.focusScope?.unfocus();

    try {
      await controller.runJavaScript('''
      (function() {
       
        const resendButton = document.querySelector('button[id="emailVerificationControl_but_send_new_code"]');
        
        if (resendButton) {
         

   setTimeout(() => {
             resendButton.click();
          }, 500);

        
        }
      })();
    ''');
      Get.snackbar('Success', 'New code has been sent to your email',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      log('Error in sending new code $e');
    }
  }

  bool validatePasswordAndChange() {
    Get.focusScope?.unfocus();
    if (passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      Get.snackbar('Error', 'Password is required',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      Get.snackbar('Error', 'Password does not match',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
    String password = passwordController.text.trim();
    bool hasMinLength = password.length >= 8;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumber = password.contains(RegExp(r'\d'));
    if (hasMinLength && hasUppercase && hasLowercase && hasNumber) {
      changePassword(password);
      return true;
    } else {
      Get.snackbar('Error',
          'Password must contain at least 8 characters, one uppercase letter, one lowercase letter and one number',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return false;
    }
  }

  Future<void> changePassword(String password) async {
    isLoading = true;
    update(['forgetPasswordScreen']);

    try {
      await controller.runJavaScript('''
      (function() {
        const newPasswordInput = document.querySelector('input[id="newPassword"]');
        const confirmPasswordInput = document.querySelector('input[id="reenterPassword"]');
        const createButton = document.querySelector('button[id="continue"]');
        
        if (newPasswordInput && confirmPasswordInput && createButton) {
          newPasswordInput.value = '${password}';
          confirmPasswordInput.value = '${password}';
     setTimeout(() => {
              createButton.click();
          }, 500);

        
        }
      })();
    ''');
    } catch (e) {
      isLoading = false;
      update(['forgetPasswordScreen']);
      Get.snackbar('Error', 'Something went wrong, please try again later',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      log('Error changing password: $e');
    }
  }
}
