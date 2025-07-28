import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jothidam/app/config/images.dart';

import '../../../../colorconstant.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';

class CustomTextField extends StatefulWidget {
  final double vertical;
  final bool obscureText;
  final GestureTapCallback? onTap;
  final int? maxLines;
  final int? maxLength;
  final TextAlign textAlign;
  final TextEditingController? controller;
  final bool enabled;
  final bool autoCorrect;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final InputCounterWidgetBuilder? buildCounter;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final FormFieldValidator? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final TextInputAction? textInputAction;
  final Widget? suffix;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? prefixIcon;
  final String? hintText;
  final bool isSearch;
  final double horizontal;
  final double? borderRadius;
  final TextAlignVertical? textAlignVertical;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final bool isPass;
  final EdgeInsetsGeometry? contentPadding;
  final bool isDense;
  final Color? bgColor;
  final Color? borderColor;
  final TextCapitalization? textCapitalization;
  final bool isObscure;

  const CustomTextField({
    super.key,
    this.vertical = 8,
    this.obscureText = false,
    this.onTap,
    this.maxLines = 1,
    this.maxLength,
    this.textAlign = TextAlign.start,
    this.controller,
    this.enabled = true,
    this.readOnly = false,
    this.buildCounter,
    this.focusNode,
    this.keyboardType,
    this.validator,
    this.onFieldSubmitted,
    this.autoCorrect = false,
    this.minLines,
    this.onChanged,
    this.onEditingComplete,
    this.inputFormatters,
    this.textInputAction,
    this.suffixIcon,
    this.suffix,
    this.prefix,
    this.prefixIcon,
    this.hintText,
    this.isSearch = false,
    this.textAlignVertical,
    this.style,
    this.hintStyle,
    this.contentPadding,
    this.isPass = false,
    this.isDense = false,
    this.textCapitalization,
    this.horizontal = Dimensions.PADDING_SIZE_12,
    this.bgColor,
    this.borderColor,
    this.borderRadius,
    this.isObscure = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool isPassView = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.bgColor ?? AppColors.kTransparent,
        borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
      ),
      child: TextFormField(
        obscureText: widget.isObscure ? isPassView : widget.obscureText,
        textAlignVertical: widget.textAlignVertical,
        onTap: widget.onTap,
        maxLines: widget.maxLines ?? 1,
        maxLength: widget.maxLength,
        textAlign: widget.textAlign,
        controller: widget.controller,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        inputFormatters: widget.inputFormatters,
        buildCounter: widget.buildCounter ??
            (context,
                {required currentLength,
                required isFocused,
                required maxLength}) {
              return null;
            },
        focusNode: widget.focusNode,
        keyboardType: widget.keyboardType,
        textCapitalization:
            widget.textCapitalization ?? TextCapitalization.words,
        validator: widget.validator,
        onFieldSubmitted: widget.onFieldSubmitted,
        autocorrect: widget.autoCorrect,
        minLines: widget.minLines,
        onChanged: widget.onChanged,
        onEditingComplete: widget.onEditingComplete,
        textInputAction: widget.textInputAction,
        style: widget.style ??
            FontSize.txt16_400.copyWith(
              color: AppColors.kBlack,
            ),
        decoration: InputDecoration(
            contentPadding: widget.contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: widget.horizontal,
                  vertical: widget.vertical,
                ),
            border: InputBorder.none,
            isDense: widget.isDense,
            suffix: widget.suffix,
            hintStyle: widget.hintStyle ??
                FontSize.txt14_600
                    .copyWith(color: AppColors.kGrey.withOpacity(0.5)),
            prefix: widget.prefix,
            prefixIcon: widget.prefixIcon,
            hintText: widget.hintText,
            suffixIcon: widget.isObscure
                ? InkWell(
                    onTap: () {
                      setState(() {
                        isPassView = !isPassView;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        !isPassView
                            ? SvgPicture.asset(ImagesSvg.eyesOn)
                            : SvgPicture.asset(ImagesSvg.eyesOff)
                      ],
                    ),
                  )
                : widget.suffixIcon,
            errorBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              borderSide: BorderSide(
                  width: 1, color: widget.borderColor ?? AppColors.kGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              borderSide: BorderSide(
                  width: 1, color: widget.borderColor ?? AppColors.kGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              borderSide: BorderSide(
                  width: 1,
                  color:
                      widget.borderColor ?? AppColors.kWhite.withOpacity(0.5)),
            )),
      ),
    );
  }
}
