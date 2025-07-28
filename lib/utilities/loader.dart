import 'package:flutter/material.dart';

import 'colorconstant.dart';
class Loader extends StatelessWidget {
  final Color color;
  const Loader({super.key,this.color= AppColors.kWhite});

  @override
  Widget build(BuildContext context) {
    return  CircularProgressIndicator(
  color: color,
  strokeWidth: 1,
);
  }
}
