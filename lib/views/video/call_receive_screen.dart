import 'package:flutter/material.dart';
import 'package:jothidam/utilities/app_size.dart';
import 'package:jothidam/utilities/dimensions.dart';

class CallScreen extends StatefulWidget {
  @override
  _CallScreenState createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> with SingleTickerProviderStateMixin {
  double swipePosition = 0.0; // Controls the vertical drag position
  bool callAccepted = true; // True if the swipe reaches call acceptance threshold
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late double initialSwipePosition; // Tracks the starting position of the button

  @override
  void initState() {
    super.initState();

    // Initialize the animation controller for the call button's pulsating effect
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true); // Repeat the animation back and forth

    // Initialize scale animation for the swipe button
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        body: Container(
          width: AppSizes.screenWidth,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueGrey.shade900, Colors.blueGrey.shade600],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Dimensions.PADDING_SIZE_24.spaceY,
              // Profile Image
              CircleAvatar(
                radius: 70,
                backgroundImage:
                    NetworkImage('https://www.example.com/profile.jpg'), // Replace with your image
              ),
              SizedBox(height: 20),
              // Name
              Text(
                "Shreepad Bhat",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                "Incoming Call",
                style: TextStyle(fontSize: 18, color: Colors.white54),
              ),
              SizedBox(height: 20),
              // Swipe Up to Answer text
              Text(
                "Swipe up to answer",
                style: TextStyle(fontSize: 18, color: Colors.white54),
              ),
              Spacer(),
              // Swipe button area
              Stack(
                alignment: Alignment.center,
                children: [
                  // Pulsating background effect
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Container(
                        height: 160,
                        width: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: callAccepted
                                  ? Colors.green.withOpacity(_animationController.value)
                                  : Colors.red.withOpacity(_animationController.value),
                              blurRadius: 30,
                              spreadRadius: 20,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Swipe button
                  GestureDetector(
                    onVerticalDragStart: (details) {
                      initialSwipePosition = details.localPosition.dy;
                    },
                    onVerticalDragUpdate: (details) {
                      setState(() {
                        swipePosition = details.localPosition.dy - initialSwipePosition;
                        swipePosition = swipePosition.clamp(-150.0, 150.0);

                        if (swipePosition < -100) {
                          callAccepted = true;
                        } else if (swipePosition > 100) {
                          callAccepted = false;
                        }
                      });
                    },
                    onVerticalDragEnd: (details) {
                      setState(() {
                        if (swipePosition < -100) {
                          _acceptCall();
                        } else if (swipePosition > 100) {
                          _endCall();
                        }
                        swipePosition = 0.0;
                      });
                    },
                    child: Transform.translate(
                      offset: Offset(0, swipePosition),
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: callAccepted
                                  ? [Colors.greenAccent, Colors.green]
                                  : [Colors.redAccent, Colors.red],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.phone,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 50),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  void _acceptCall() {
    print("Call accepted");
    // Add your call screen navigation or logic here
  }

  void _endCall() {
    print("Call rejected");
    // Add your end call logic here
  }
}

//
//
// import 'package:flutter/material.dart';
//
// class CallScreen extends StatefulWidget {
//   @override
//   _CallScreenState createState() => _CallScreenState();
// }
//
// class _CallScreenState extends State<CallScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   double _swipeOffset = 0.0; // Tracks the vertical position of the button
//   bool callAccepted = false; // false by default, changes when swipe is completed
//   final double swipeLimit = 200.0; // Limit for how far the button can be swiped
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Initialize the animation controller for button feedback
//     _animationController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 1000),
//     )..repeat(reverse: true); // Creates the pulsating effect
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final height = MediaQuery.of(context).size.height;
//     final initialButtonPosition = height * 0.75;
//
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         body: Stack(
//           alignment: Alignment.center,
//           children: [
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 // Profile Image
//                 CircleAvatar(
//                   radius: 60,
//                   backgroundImage: NetworkImage(
//                     'https://www.example.com/profile.jpg',
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 // Name of Caller
//                 Text(
//                   "Shreepad Bhat",
//                   style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 10),
//                 // Reply button (optional)
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     // Reply action
//                   },
//                   icon: Icon(Icons.mail_outline, color: Colors.white),
//                   label: Text('Reply'),
//                   style: ElevatedButton.styleFrom(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             // Swipe button area
//             Positioned(
//               top: initialButtonPosition - _swipeOffset, // Update position dynamically
//               child: GestureDetector(
//                 onVerticalDragUpdate: (details) {
//                   setState(() {
//                     // Move the button based on user's swipe
//                     _swipeOffset -= details.primaryDelta!;
//                     _swipeOffset = _swipeOffset.clamp(-swipeLimit, swipeLimit); // Limits the swipe distance
//                     callAccepted = _swipeOffset < 0; // If swiped up, accept the call, else reject
//                   });
//                 },
//                 onVerticalDragEnd: (details) {
//                   setState(() {
//                     if (_swipeOffset.abs() >= swipeLimit * 0.7) {
//                       if (callAccepted) {
//                         _acceptCall(); // Call is accepted when swiped far enough up
//                       } else {
//                         _endCall(); // Call is rejected if swiped far enough down
//                       }
//                     }
//                     _resetPosition(); // Reset button position to original after swipe
//                   });
//                 },
//                 child: Transform.scale(
//                   scale: 1 + 0.1 * _animationController.value, // Elastic feedback
//                   child: Container(
//                     height: 100,
//                     width: 100,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: callAccepted
//                             ? [Colors.green, Colors.lightGreenAccent]
//                             : [Colors.red, Colors.redAccent],
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                       ),
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.3),
//                           blurRadius: 12,
//                           spreadRadius: 8,
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       Icons.call,
//                       color: Colors.white,
//                       size: 40,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _resetPosition() {
//     // Smoothly return the button to the original position
//     setState(() {
//       _swipeOffset = 0.0;
//     });
//   }
//
//   void _acceptCall() {
//     print("Call accepted");
//     setState(() {
//       callAccepted = true;
//     });
//     // Navigate to call screen or handle acceptance
//   }
//
//   void _endCall() {
//     print("Call ended");
//     setState(() {
//       callAccepted = false;
//     });
//     // Handle call rejection logic here
//   }
// }
