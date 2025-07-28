import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';

import 'package:webview_flutter/webview_flutter.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  late WebViewController controller;
  @override
  void initState() {
    super.initState();
    initializeWebView();
  }

  Future<void> initializeWebView() async {
    String clientId = '6d050b1d-0991-407e-b353-2ebbc5f0701a';
    String redirectUri = Uri.encodeComponent(
        'msauth://com.aarudam.consumer/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // setState(() => isLoading = progress < 100);
          },
          onPageStarted: (String url) {
            log('Page started loading: $url');
          },
          onPageFinished: (String url) async {
            log('Page finished loading: $url');
            setState(() {});
            if (url.contains('b2clogin.com')) {
              // await fillFormAndSubmit();
            }
          },
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {
            log('Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            log('Navigation request: ${request.url}');
            if (request.url.startsWith(
                'msauth://com.aarudam.consumer/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D')) {
              Get.offAll(() => NewLoginScreen());
              Get.snackbar(
                  'Success', 'Password changed successfully. Please login now',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    // await clearWebViewData();
    loadAuthPage();
  }

  void loadAuthPage() {
    String clientId = '559b3aee-5d1f-476d-b2a5-c2f41a447985';
    String redirectUri = Uri.encodeComponent(
        'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D');

    controller.loadRequest(Uri.parse(
        'https://sothidamad.b2clogin.com/tfp/sothidamad.onmicrosoft.com/B2C_1_consumer_policy/oauth2/v2.0/authorize'
        '?client_id=$clientId'
        '&response_type=code'
        '&redirect_uri=$redirectUri'
        '&response_mode=query'
        '&scope=${Uri.encodeComponent('openid profile offline_access')}'
        '&prompt=login'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: Size(double.maxFinite, 110),
          child: CustomHeader(
            title: 'Forget Password',
            onBackPressed: () {
              Get.back();
            },
          )),
      body: WebViewWidget(controller: controller),
    );
  }
}
