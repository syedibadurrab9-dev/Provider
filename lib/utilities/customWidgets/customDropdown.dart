import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../colorconstant.dart';
import '../dimensions.dart';
import '../fontsizes.dart';
import '../images.dart';

class CustomDropdown<T> extends StatefulWidget {
  final List<T> items;
  final T? selectedValue;
  final ValueChanged<T?> onChanged;
  final FocusNode? focusNode;
  final String hint;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;
  final bool selectMeditation;

  const CustomDropdown(
      {Key? key,
      required this.items,
      required this.onChanged,
      required this.hint,
      this.selectedValue,
      this.focusNode,
      this.hintStyle,
      this.textStyle,
      this.selectMeditation = false})
      : super(key: key);

  @override
  _CustomDropdownState<T> createState() => _CustomDropdownState<T>();
}

class _CustomDropdownState<T> extends State<CustomDropdown<T>> {
  T? _dropdownValue;

  @override
  void initState() {
    super.initState();
    _dropdownValue = widget.selectedValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.PADDING_SIZE_16,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.kWhite),
      ),
      child: DropdownButton<T>(
        focusNode: widget.focusNode,
        padding: EdgeInsets.zero,
        itemHeight: 48,
        menuMaxHeight: 250,
        isExpanded: true,
        style: widget.textStyle ?? FontSize.txt14_600.copyWith(color: AppColors.kBlack),
        value: _dropdownValue,
        icon: SvgPicture.asset(
          ImagesSvg.downArrow,
          color: widget.selectMeditation ? AppColors.kWhite : AppColors.kBlack,
        ),
        items: [
          if (_dropdownValue == null)
            DropdownMenuItem<T>(
              value: null,
              child: Text(
                widget.hint,
                style: widget.hintStyle ?? FontSize.txt15_400.copyWith(color: AppColors.kOffWhite),
              ),
            ),
          ...widget.items.map<DropdownMenuItem<T>>((T value) {
            return DropdownMenuItem<T>(
              value: value,
              child: Text(
                value.toString(),
                style: widget.textStyle ?? FontSize.txt14_600.copyWith(color: AppColors.kBlack),
              ),
            );
          }).toList(),
        ],
        underline: Container(),
        onChanged: (T? value) {
          setState(() {
            _dropdownValue = value;
          });
          widget.onChanged(value);
        },
      ),
    );
  }
}

class DropDownModel {
  String text;
  String value;
  DropDownModel({required this.text, required this.value});
}
