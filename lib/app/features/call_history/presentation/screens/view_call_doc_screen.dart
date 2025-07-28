import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/call_history/presentation/screens/doc_screen.dart';
import 'package:jothidam/app/features/doc_upload/model/call_doc.dart';

class ViewCallDocScreen extends StatelessWidget {
  final List<CallDoc> docs;
  const ViewCallDocScreen({super.key, required this.docs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: Size(double.infinity, 110),
          child: CustomHeader(title: 'Call files')),
      body: Container(
          height: double.infinity,
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Get.to(() => DocScreen(url: docs[index].url));
                  },
                  child: Align(
                    alignment: !docs[index].isProvider
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      height: 150,
                      width: 150,
                      margin: docs[index].isProvider
                          ? EdgeInsets.only(left: 5)
                          : EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.grey, width: 1),
                      ),
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: CachedNetworkImage(
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  ),
                              imageUrl: docs[index].url)),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return SizedBox(height: 15);
              },
              itemCount: docs.length)),
    );
  }
}
