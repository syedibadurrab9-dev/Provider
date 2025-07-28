import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/support/presentation/controllers/contact_support_controller.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String expandedFaqSubtitle = '';
  int expandedFaqIndex = 0;
  void expandFaq(int index) {
    setState(() {
      expandedFaqSubtitle =
          Get.find<ContactSupportController>().faqs[index]['subtitle'] ?? '';
      expandedFaqIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: const Size(double.infinity, 110),
          child: CustomHeader(
            title: 'FAQs',
            onBackPressed: () {
              Get.back();
            },
          )),
      body: SingleChildScrollView(
          child: Column(
        children: [
          buildIcon(),
          buildHeader(),
          buildSearch(),
          buildItemsSection()
        ],
      )),
    );
  }

  Widget buildIcon() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 15),
        height: 196,
        width: 196,
        child: Image.asset('assets/faq/faq.gif'),
      ),
    );
  }

  Widget buildHeader() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'How can we help?',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                fontFamily: 'Montserrat'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: Get.mediaQuery.size.width * 0.7,
            child: const Text(
              softWrap: true,
              textAlign: TextAlign.center,
              'Welcome to our app support. Ask anything. Our support community can help you find answers to all your queries',
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Color.fromRGBO(112, 112, 112, 1),
                  fontSize: 11,
                  fontFamily: 'Montserrat'),
            ),
          )
        ],
      ),
    );
  }

  Widget buildSearch() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      width: double.maxFinite,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: CustomSearchView(
              fillColor: Colors.white,
              hintStyle:
                  TextStyle(color: Colors.grey, fontFamily: 'Montserrat'),
              hintText: "Search", // Translated text
              contentPadding: EdgeInsets.fromLTRB(14, 10, 10, 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildItemsSection() {
    final c = Get.find<ContactSupportController>();
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: c.faqs.length,
          itemBuilder: (context, index) {
            return AnimatedContainer(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)),
                duration: const Duration(milliseconds: 500),
                child: ListTile(
                  title: Row(
                    children: [
                      Text(
                        c.faqs[index]['title'] ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            fontFamily: 'Montserrat'),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          expandFaq(index);
                        },
                        child: Icon(
                          expandedFaqIndex == index
                              ? Icons.keyboard_arrow_up_outlined
                              : Icons.keyboard_arrow_down_outlined,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                  subtitle: expandedFaqIndex == index
                      ? Container(
                          margin: const EdgeInsets.only(
                              bottom: 10, right: 25, top: 5),
                          child: Text(
                            c.faqs[index]['subtitle'] ?? '',
                            style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Color.fromRGBO(112, 112, 112, 1),
                                fontSize: 11,
                                fontFamily: 'Montserrat'),
                          ),
                        )
                      : const SizedBox.shrink(),
                ));
          }),
    );
  }
}

class CustomSearchView extends StatelessWidget {
  const CustomSearchView({
    super.key,
    this.alignment,
    this.width,
    this.boxDecoration,
    this.scrollPadding,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textStyle,
    this.textInputType = TextInputType.text,
    this.maxLines,
    this.hintText,
    this.hintStyle,
    this.prefix,
    this.prefixConstraints,
    this.suffix,
    this.suffixConstraints,
    this.contentPadding,
    this.borderDecoration,
    this.fillColor,
    this.filled = true,
    this.validator,
    this.onSubmit,
    this.onChanged,
  });

  final Alignment? alignment;
  final double? width;
  final BoxDecoration? boxDecoration;
  final EdgeInsets? scrollPadding;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextStyle? textStyle;
  final TextInputType? textInputType;
  final int? maxLines;
  final String? hintText;
  final TextStyle? hintStyle;
  final Widget? prefix;
  final BoxConstraints? prefixConstraints;
  final Widget? suffix;
  final BoxConstraints? suffixConstraints;
  final EdgeInsets? contentPadding;
  final InputBorder? borderDecoration;
  final Color? fillColor;
  final Function(String)? onSubmit;
  final bool filled;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return alignment != null
        ? Align(
            alignment: alignment ?? Alignment.center,
            child: searchViewWidget,
          )
        : searchViewWidget;
  }

  Widget get searchViewWidget => Container(
        width: width ?? double.infinity,
        decoration: boxDecoration,
        child: TextFormField(
          // scrollPadding: EdgeInsets.only(
          //   bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
          // ),
          controller: controller,
          focusNode: focusNode,
          onTapOutside: (event) {
            if (focusNode != null) {
              focusNode?.unfocus();
            } else {
              FocusManager.instance.primaryFocus?.unfocus();
            }
          },
          autofocus: autofocus,
          onFieldSubmitted: (String value) {
            onSubmit?.call(value);
          },
          style: textStyle ?? TextStyle(fontSize: 14),
          keyboardType: textInputType,
          maxLines: maxLines ?? 1,
          decoration: decoration,
          validator: validator,
          onChanged: (String value) {
            onChanged?.call(value);
          },
        ),
      );

  InputDecoration get decoration => InputDecoration(
        hintText: hintText ?? "",
        hintStyle: hintStyle ?? TextStyle(fontSize: 14),
        prefixIcon: prefix ??
            Padding(
              padding: EdgeInsets.only(left: 15),
              child: IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.search_rounded,
                  color: Colors.grey,
                  size: 22,
                ),
              ),
            ),
        suffixIcon: suffix ??
            Padding(
              padding: EdgeInsets.only(right: 15),
              child: IconButton(
                onPressed: () {
                  controller?.clear();
                  Get.focusScope?.unfocus();
                },
                icon: Icon(
                  Icons.clear,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
        prefixIconConstraints:
            prefixConstraints ?? BoxConstraints(maxHeight: 40),
        suffixIconConstraints:
            suffixConstraints ?? BoxConstraints(maxHeight: 40),
        isDense: true,
        contentPadding: contentPadding ?? EdgeInsets.all(10),
        fillColor: fillColor ?? AppColors.kBlue,
        filled: filled,
        border: borderDecoration ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
        enabledBorder: borderDecoration ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
        focusedBorder: borderDecoration ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.kBlue,
                width: 1,
              ),
            ),
      );
}
