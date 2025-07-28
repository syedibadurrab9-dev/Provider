import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../colorconstant.dart';
import '../../../../fontsizes.dart';

class SingleTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onEditingCompleted;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isMulti;
  final bool autofocus;
  final bool enabled;
  final String? errorText;
  final String? label;
  final Widget? suffix;
  final Widget? prefix;
  final String? hintText;
  final TextStyle style;
  final int? maxLength;
  final double? borderRadius;

  const SingleTextField(
      {super.key,
      this.controller,
      this.validator,
      this.keyboardType = TextInputType.number,
      this.focusNode,
      this.isMulti = false,
      this.readOnly = false,
      this.autofocus = false,
      this.errorText,
      this.label,
      this.suffix,
      this.prefix,
      this.enabled = true,
      this.onEditingCompleted,
      this.hintText,
      this.onSubmitted,
      this.maxLength,
      this.onChanged,
      this.style = FontSize.txt12_500,
      this.borderRadius});

  @override
  _SingleTextFieldState createState() => _SingleTextFieldState();
}

class _SingleTextFieldState extends State<SingleTextField> {
  late RxBool text;

  @override
  void initState() {
    super.initState();
    text = (widget.controller?.text.isEmpty ?? true).obs;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      text.value = widget.controller?.text.isEmpty ?? true;
      return Flexible(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.kGraphite.withOpacity(0.1),
            borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            maxLength: widget.maxLength ?? 1,
            keyboardType: widget.keyboardType,
            textAlign: TextAlign.center,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: widget.style,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                borderSide: BorderSide(
                  width: 1,
                  color:
                      !text.value ? AppColors.kTransparent : AppColors.kWhite,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                borderSide: BorderSide(
                  width: 1,
                  color:
                      !text.value ? AppColors.kTransparent : AppColors.kWhite,
                ),
              ),
              counterText: "",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                borderSide: BorderSide(
                  width: 1,
                  color:
                      !text.value ? AppColors.kTransparent : AppColors.kWhite,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
