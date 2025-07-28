import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_forget_password_controller.dart';

import 'dart:async';

import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_signup_controller.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/controllers/init_main_controllers.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

class ForgetPasswordOtpDialog extends StatefulWidget {
  final String email;
  ForgetPasswordOtpDialog({super.key, required this.email});
  final newForgetPasswordController = Get.find<NewForgetPasswordController>();

  @override
  _ForgetPasswordOtpDialogState createState() =>
      _ForgetPasswordOtpDialogState();
}

class _ForgetPasswordOtpDialogState extends State<ForgetPasswordOtpDialog> {
  bool isOtpEntered = false;
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(
    6,
    (index) => FocusNode(),
  );

  late Timer _timer;
  int _timeLeft = 60;

  // Scroll controller to adjust content when keyboard appears
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _startTimer();

    for (int i = 0; i < 6; i++) {
      _controllers[i].addListener(() {
        _handleTextChange(i);
      });

      // Add focus listeners to ensure visible input fields
      _focusNodes[i].addListener(() {
        if (_focusNodes[i].hasFocus) {
          _scrollToVisible();
        }
      });
    }

    // Add post-frame callback to ensure proper initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes[0].canRequestFocus) {
        FocusScope.of(context).requestFocus(_focusNodes[0]);
      }
    });
  }

  // Method to scroll content to ensure OTP fields are visible
  void _scrollToVisible() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        final double offset = 150.0; // Adjust this value as needed
        if (_scrollController.position.pixels < offset) {
          _scrollController.animateTo(
            offset,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timer.cancel();
        }
      });
    });
  }

  void _handleTextChange(int index) {
    final text = _controllers[index].text;

    if (text.isNotEmpty) {
      if (index < 5) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
        setState(() {
          isOtpEntered = false;
        });
      } else {
        FocusScope.of(context).unfocus();
        isOtpEntered = true;
        setState(() {});

        // _validateOtp();
      }
    }
  }

  void _validateOtp() {
    final otp = _controllers.map((controller) => controller.text).join();
    if (otp.length == 6) {
      if (kDebugMode) {
        print('Complete OTP: $otp');
      }
      widget.newForgetPasswordController.otpController.text = otp;
      widget.newForgetPasswordController.verifyCode();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }

    _timer.cancel();
    _scrollController.dispose();

    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _maskEmail(String email) {
    if (email.isEmpty) return '';

    final parts = email.split('@');
    if (parts.length != 2) return email;

    String localPart = parts[0];
    String domain = parts[1];

    String maskedLocal;
    if (localPart.length <= 3) {
      maskedLocal = localPart;
    } else {
      maskedLocal = localPart.substring(0, 3) + '*' * (localPart.length - 3);
    }

    String maskedDomain;
    if (domain.length <= 5) {
      maskedDomain = domain;
    } else {
      maskedDomain =
          '*' * (domain.length - 5) + domain.substring(domain.length - 5);
    }

    return '$maskedLocal@$maskedDomain';
  }

  @override
  Widget build(BuildContext context) {
    // Get the keyboard height to adjust padding
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Center(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 10),
          // Adjust the dialog position when keyboard appears
          transform: Matrix4.translationValues(
              0.0, keyboardHeight > 0 ? -keyboardHeight * 0.2 : 0.0, 0.0),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Material(
            borderRadius: BorderRadius.circular(20),
            child: GetBuilder<NewForgetPasswordController>(
              id: 'otpDialog',
              builder: (controller) {
                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView(
                    controller: _scrollController,
                    shrinkWrap: true,
                    children: [
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 150,
                        width: 150,
                        child: Image.asset(
                            fit: BoxFit.contain,
                            'assets/improved_signup/verification_code_sent.png'),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Verify Email',
                        style: FontSize.txt18_600,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Code sent to ${_maskEmail(widget.email)}',
                        textAlign: TextAlign.center,
                        style: FontSize.txt14_500.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        _formatTime(_timeLeft),
                        style: FontSize.txt24_600.copyWith(fontSize: 28),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 30),

                      // OTP Input Boxes
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(
                            6,
                            (index) => _buildOtpDigitBox(index),
                          ),
                        ),
                      ),
                      if (isOtpEntered)
                        Container(
                          margin: EdgeInsets.only(top: 10),
                          child: CustomButtonGradient(
                              onTap: () {
                                _validateOtp();
                              },
                              text: 'Verify'),
                        ),

                      if (controller.isLoading)
                        Column(
                          children: const [
                            SizedBox(height: 20),
                            CircularProgressIndicator(
                              strokeCap: StrokeCap.round,
                              strokeAlign: -2,
                            ),
                          ],
                        ),

                      const SizedBox(height: 10),

                      // Resend OTP button
                      Center(
                        child: TextButton(
                          onPressed: _timeLeft > 0
                              ? null
                              : () {
                                  setState(() {
                                    _timeLeft = 120;
                                    _startTimer();
                                  });
                                },
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "Didn't receive code? ",
                                  style: FontSize.txt12_500
                                      .copyWith(color: AppColors.kGraphite),
                                ),
                                TextSpan(
                                  text: "Resend",
                                  style: FontSize.txt14_600.copyWith(
                                      color: _timeLeft <= 0
                                          ? AppColors.kBlue
                                          : Colors.grey),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      FocusScope.of(context).unfocus();
                                      if (_timeLeft <= 0) {
                                        controller.resendCode();
                                        setState(() {
                                          _timeLeft = 120;
                                          _startTimer();
                                        });
                                      }
                                    },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Add extra space at bottom to ensure everything is visible when keyboard appears
                      SizedBox(height: keyboardHeight > 0 ? 200 : 20),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpDigitBox(int index) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.12,
      height: MediaQuery.of(context).size.width * 0.12,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: FontSize.txt20_600,
        decoration: const InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
        ),
        onChanged: (value) {
          if (value.isEmpty && index > 0) {
            FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
          }
        },
      ),
    );
  }
}
