import 'package:flutter/material.dart';
import 'package:jothidam/utilities/customWidgets/customButtonGradient.dart';

class FirstTimeLoginScreen extends StatelessWidget {
  const FirstTimeLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Spacer(flex: 2),
            Image.asset(
              'assets/formalities.png', // Ensure you have this image in your assets
              height: 150,
            ),
            const Spacer(flex: 1),
            const Text(
              'Hello Ram!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You are almost there',
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Finish your first time login formalities.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const Spacer(flex: 2),
            CustomButtonGradient(onTap: () {}, text: 'Go Home'),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
