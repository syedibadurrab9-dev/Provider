

// class FeedBackScreen extends StatelessWidget {
//   final String name;
//   final String imgUrl;
//   final String callDuration;
 
//   final DateTime dateTime;

//   const FeedBackScreen(
//       {super.key,
//       required this.name,
//       required this.imgUrl,
//       required this.callDuration,

//       required this.dateTime,
//       });

//   @override
//   Widget build(BuildContext context) {

//     return Scaffold(
//       backgroundColor: const Color.fromARGB(242, 255, 255, 255),
//       appBar: PreferredSize(
//           preferredSize: Size(double.infinity, 150),
//           child: CustomHeader(
//             title: 'Give Feedback',
//             onBackPressed: () {
//               Get.back();
//             },
//           )),
//       body: SingleChildScrollView(
//           child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//               margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
//               padding: const EdgeInsets.only(
//                   left: 15, right: 15, top: 10, bottom: 10),
//               color: AppColors.kWhite,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       SizedBox(
//                         height: 80,
//                         width: 80,
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(80 / 2),
//                           child: imgUrl != ''?  CachedNetworkImage(
//                             imageUrl: imgUrl,
//                             fit: BoxFit.cover,
//                             placeholder: (context, url) => const CircleAvatar(
//                               backgroundColor: Colors.transparent,
//                               radius: 25,
//                               child: CircularProgressIndicator(),
//                             ),
//                             imageBuilder: (context, imageProvider) =>
//                                 CircleAvatar(
//                               backgroundImage: imageProvider,
//                               radius: 25,
//                             ),
//                           ) : ,
//                         ),
//                       ),
//                       const SizedBox(
//                         width: 12,
//                       ),
//                       Container(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               textAlign: TextAlign.start,
//                               name,
//                               style: TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontFamily: 'Montserrat',
//                                   fontSize: 16),
//                             ),
//                             const SizedBox(
//                               height: 5,
//                             ),
//                             Row(
//                               children: [
//                                 Icon(Icons.calendar_today_outlined,
//                                 size: 15,),
//                                 Text(
//                                   textAlign: TextAlign.start,
//                                   // '24 May 2024 ● 02:00 - 04:30',
//                                   '${dateTime.day} ${DatetimeFormatter.getMonthName(dateTime.month)} ${dateTime.year}',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.w600,
//                                       fontFamily: 'Montserrat',
//                                       fontSize: 14),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(
//                               height: 5,
//                             ),
//                             Row(
//                               children: [
//                                 Image.asset(
//                                     scale: 3.5,
//                                     'assets/call_history_buttons/duration.png'),
//                                 const SizedBox(
//                                   width: 3,
//                                 ),
//                                 Text(
//                                   textAlign: TextAlign.start,
//                                   '$callDuration',
//                                   style: TextStyle(
//                                       fontWeight: FontWeight.w600,
//                                       fontFamily: 'Montserrat',
//                                       fontSize: 14),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       )
//                     ],
//                   ),
//                   // const Padding(
//                   //   padding: EdgeInsets.all(8.0),
//                   //   child: Divider(
//                   //     color: Colors.grey,
//                   //   ),
//                   // ),
//                   // Text(
//                   //   textAlign: TextAlign.start,
//                   //   'Total amount charged CAD $deductedCharges',
//                   //   style: TextStyle(
//                   //       fontFamily: 'Montserrat',
//                   //       fontWeight: FontWeight.bold,
//                   //       fontSize: 15,
//                   //       color: Color.fromRGBO(51, 51, 153, 1)),
//                   // )
//                 ],
//               )),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Text('How was the service?',
//                 style: TextStyle(
//                     fontFamily: 'Montserrat',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.black)),
//           ),
//           Container(
//             color: AppColors.kWhite,
//             width: double.infinity,
//             margin: const EdgeInsets.only(left: 10, right: 10),
//             padding:
//                 const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(left: 5, bottom: 5),
//                   child: Text('Communication level',
//                       style: TextStyle(
//                           fontFamily: 'Montserrat',
//                           fontWeight: FontWeight.w600,
//                           fontSize: 12,
//                           color: Color.fromRGBO(112, 112, 112, 1))),
//                 ),
//                 RatingBar.builder(
//                   unratedColor: Color.fromRGBO(233, 235, 239, 1),
//                   itemSize: 27,
//                   initialRating: 0,
//                   minRating: 1,
//                   direction: Axis.horizontal,
//                   allowHalfRating: false,
//                   itemCount: 5,
//                   itemPadding: EdgeInsets.symmetric(horizontal: 3.0),
//                   itemBuilder: (context, _) => Icon(
//                     Icons.star,
//                     color: Color.fromRGBO(248, 206, 27, 1),
//                   ),
//                   onRatingUpdate: (rating) {
//                     print(rating);
//                   },
//                 ),
//                 SizedBox(
//                   height: 10,
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(left: 5, bottom: 5),
//                   child: Text('Quality of service',
//                       style: TextStyle(
//                           fontFamily: 'Montserrat',
//                           fontWeight: FontWeight.w600,
//                           fontSize: 12,
//                           color: Color.fromRGBO(112, 112, 112, 1))),
//                 ),
//                 RatingBar.builder(
//                   unratedColor: Color.fromRGBO(233, 235, 239, 1),
//                   itemSize: 27,
//                   initialRating: 0,
//                   minRating: 1,
//                   direction: Axis.horizontal,
//                   allowHalfRating: false,
//                   itemCount: 5,
//                   itemPadding: EdgeInsets.symmetric(horizontal: 3.0),
//                   itemBuilder: (context, _) => Icon(
//                     Icons.star,
//                     color: Color.fromRGBO(248, 206, 27, 1),
//                   ),
//                   onRatingUpdate: (rating) {
//                     print(rating);
//                   },
//                 ),
//                 SizedBox(
//                   height: 10,
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(left: 5, bottom: 5),
//                   child: Text('Value of service',
//                       style: TextStyle(
//                           fontFamily: 'Montserrat',
//                           fontWeight: FontWeight.w600,
//                           fontSize: 12,
//                           color: Color.fromRGBO(112, 112, 112, 1))),
//                 ),
//                 RatingBar.builder(
//                   unratedColor: Color.fromRGBO(233, 235, 239, 1),
//                   itemSize: 27,
//                   initialRating: 0,
//                   minRating: 1,
//                   direction: Axis.horizontal,
//                   allowHalfRating: false,
//                   itemCount: 5,
//                   itemPadding: EdgeInsets.symmetric(horizontal: 3.0),
//                   itemBuilder: (context, _) => Icon(
//                     Icons.star,
//                     color: Color.fromRGBO(248, 206, 27, 1),
//                   ),
//                   onRatingUpdate: (rating) {
//                     print(rating);
//                   },
//                 )
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Text('Describe ',
//                     style: TextStyle(
//                         fontFamily: 'Montserrat',
//                         fontWeight: FontWeight.w600,
//                         fontSize: 15,
//                         color: Colors.black)),
//                 Text('(Optional)',
//                     style: TextStyle(
//                         fontFamily: 'Montserrat',
//                         fontWeight: FontWeight.w400,
//                         fontSize: 15,
//                         color: Color.fromRGBO(112, 112, 112, 1))),
//               ],
//             ),
//           ),
//           Container(
//             color: AppColors.kWhite,
//             width: double.infinity,
//             margin: const EdgeInsets.only(left: 10, right: 10),
//             padding:
//                 const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
//             child: TextField(
//               maxLines: 6,
//               decoration: InputDecoration(border: InputBorder.none),
//             ),
//           ),
//         ],
//       )),
//       bottomNavigationBar: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
//         height: 50,
//         child: CustomButtonGradient(
//             onTap: () {
//               Get.back();
//             },
//             text: 'Submit'),
//       ),
//     );
//   }
// }
