import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class NewLoginController extends GetxController {
  String connectionText = 'Connecting to';
  bool isErrorOccured = false;
  bool isAzurePageLoaded = false;
  String errorDescription = '';
  bool isGotCode = false;
  bool isPreviousFunctionExecuted = true;
  bool canShowSnackbar = true;
  late WebViewController controller;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = true;
  final AuthController authController = Get.find();
  String mainBtnText = 'Sign in';

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    initializeWebView();
  }

  @override
  void dispose() {
    controller.runJavaScript('''
    if (window.currentObserver) {
      window.currentObserver.disconnect();
      window.currentObserver = null;
    }
  ''');

    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String previousJavascriptMessage = '';

  Future<void> initializeWebView() async {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'LoginError',
        onMessageReceived: (JavaScriptMessage message) async {
          log('Login Error Message: ${message.message}');

          // debugger();

          if (message.message != '' && message.message != null) {
            log('Function saw isPreviousFunctionExecuted value as $isPreviousFunctionExecuted');
            // debugger();

            if (isPreviousFunctionExecuted && canShowSnackbar) {
              await Future.delayed(Duration(milliseconds: 600));
              Get.snackbar('Failed to Sign in', message.message,
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white);
              isPreviousFunctionExecuted = false;
              Get.find<AuthController>().updateSigninButton(false);
            } else {
              isPreviousFunctionExecuted = true;
            }
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {
            log('Page started loading: $url');
          },
          onPageFinished: (String url) async {
            log('Page finished loading: $url');
            if (url.contains('b2clogin.com')) {
              connectionText = 'Secured with';
              isLoading = false;
              isAzurePageLoaded = true;

              update(['newLoginScreen']);
              await setupErrorMonitoring();
              //  await fillFormAndSubmit();
            }
          },
          onHttpError: (HttpResponseError error) {
            log('HTTP error');
            isAzurePageLoaded = false;
            isErrorOccured = true;

            connectionText = 'Error while connecting to';
            isLoading = false;

            update(['newLoginScreen']);
          },
          onWebResourceError: (WebResourceError error) {
            log('Web resource error: ${error.description}');
            isErrorOccured = true;
            isAzurePageLoaded = false;
            errorDescription =
                error.description.split('net::')[1].replaceAll('_', ' ');

            connectionText = 'Error while connecting to';
            isLoading = false;

            update(['newLoginScreen']);
          },
          onNavigationRequest: (NavigationRequest request) async {
            isLoading = true;
            canShowSnackbar = false;
            Get.closeAllSnackbars();
            log('Navigation request: ${request.url}');

            if (request.url.startsWith(
                    'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D') &&
                !request.url.contains('?error=')) {
              Get.closeAllSnackbars();
              await controller.runJavaScript('''
    // Clear any existing observers
    if (window.currentObserver) {
      window.currentObserver.disconnect();
      window.currentObserver = null;
    }
  ''');
              Get.find<AuthController>().signInWithInAppWebView(request.url);
              // handleRedirect(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );
    await controller.runJavaScript('''
    // Clear any existing observers
    if (window.currentObserver) {
      window.currentObserver.disconnect();
      window.currentObserver = null;
    }
  ''');

    // await clearWebViewData(); //TODO implement later
    loadAuthPage();
  }

  void loadAuthPage() {
    String clientId = '6b9f491d-95c3-4451-96f6-5ef576e6d372';
    String redirectUri = Uri.encodeComponent(
        'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');

    controller.loadRequest(Uri.parse(
        'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize'
        '?client_id=$clientId'
        '&response_type=code'
        '&redirect_uri=$redirectUri'
        '&response_mode=query'
        '&scope=${Uri.encodeComponent('openid profile offline_access')}'
        '&prompt=login'));
  }

  Future<void> setupErrorMonitoring() async {
    await controller.runJavaScript('''
   
    if (window.currentObserver) {
      window.currentObserver.disconnect();
    }

    function monitorLoginErrors() {
      const form = document.querySelector('form');
      if (form) {
        form.addEventListener('submit', () => {
          setTimeout(() => {
            const errorElement = document.querySelector('.error-text, #error-message, .error-message, [role="alert"]');
            if (errorElement) {
              LoginError.postMessage(errorElement.textContent.trim());
            }
          }, 1000);
        });
      }

      window.currentObserver = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          const errorElement = document.querySelector('.error-text, #error-message, .error-message, [role="alert"]');
          if (errorElement) {
            LoginError.postMessage(errorElement.textContent.trim());
          }
        });
      });

      window.currentObserver.observe(document.body, {
        childList: true,
        subtree: true,
        attributes: true,
        characterData: true
      });
    }

    monitorLoginErrors();
  ''');
  }

  Future<void> fillFormAndSubmit() async {
    if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
      try {
        isErrorOccured = false;
        errorDescription = '';

        update(['newLoginScreen']);

        previousJavascriptMessage = '';

        await controller.runJavaScript('''
      
        (function() {
          // Clean up any existing observers
          if (window.currentObserver) {
            window.currentObserver.disconnect();
          }

        
          document.querySelector('input[type="email"]').value = '${emailController.text}';
          document.querySelector('input[type="password"]').value = '${passwordController.text}';
          
         

    
          let submitButton = document.querySelector('button[type="submit"]');
          if (submitButton) {
           setTimeout(() => {
            submitButton.click();
          }, 600);
        } 
      })()
          
      ''');
        await Future.delayed(const Duration(seconds: 3));
        final errorMessage = await controller.runJavaScriptReturningResult('''

      (function() {
        const errorDiv = document.querySelector('.error.pageLevel');
        if (errorDiv && errorDiv.style.display !== 'none') {
          const errorText = errorDiv.querySelector('p');
          return errorText ? errorText.textContent : '';
        }
        return '';
      })();
      ''');
        log('Login Error: $errorMessage');
        final String decodedErrorMessage = errorMessage.toString();
        if (decodedErrorMessage
            .contains('We can\'t seem to find your account')) {
          Get.find<AuthController>().updateSigninButton(false);
          isLoading = false;
          update(['loginScreen']);
          Get.snackbar('No Account found',
              'We can\'t seem to find your account, please try again',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white);
          return;
        } else if (decodedErrorMessage.contains('Your password is incorrect')) {
          Get.find<AuthController>().updateSigninButton(false);
          isLoading = false;
          update(['loginScreen']);
          Get.snackbar(
              'Wrong password', 'Please verify your password and try again',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white);
          return;
        }
      } catch (e) {
        log('Error filling form: $e');
        Get.find<AuthController>().updateSigninButton(false);

        isErrorOccured = true;
        errorDescription = 'Error occurred while processing login';
        isLoading = false;

        update(['newLoginScreen']);
      }
    }
  }

  Future<void> clearWebViewData() async {
    try {
      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        final webKitController = controller as WebKitWebViewController;
        await webKitController.clearCache();
        await webKitController.clearLocalStorage();
      } else if (WebViewPlatform.instance is AndroidWebViewPlatform) {
        final androidController = controller as AndroidWebViewController;
        await androidController.clearCache();
        await androidController.clearLocalStorage();
      }
    } catch (e) {
      log('Error clearing data: $e');
    }
  }

  void handleLoginError(String message) {
    errorDescription = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    Get.find<AuthController>().updateSigninButton(false);

    log('Login Error and error description variable value: $errorDescription');
  }
}
