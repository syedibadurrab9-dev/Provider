import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';

class CallDuration extends StatefulWidget {
  final bool startTimer;

  const CallDuration({super.key, required this.startTimer});

  @override
  State<CallDuration> createState() => _CallDurationState();
}

class _CallDurationState extends State<CallDuration> {
  Duration _duration = const Duration();
  Timer? _timer;

  _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _duration = Duration(seconds: _duration.inSeconds + 1);
        });
      } else {
        _timer?.cancel();
        _timer = null;
        _duration = const Duration();
      }
    });
  }

  _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _duration = const Duration();
  }

  @override
  Widget build(BuildContext context) {
    if (_timer == null || !widget.startTimer) {
      widget.startTimer ? _startTimer() : _stopTimer();
    }

    String twoDigit(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigit(_duration.inMinutes.remainder(60));
    final seconds = twoDigit(_duration.inSeconds.remainder(60));
    final hours = twoDigit(_duration.inHours.remainder(60));

    return Container(
      height: 34,
      width: 159,
      decoration: BoxDecoration(
          color: Colors.black, borderRadius: BorderRadius.circular(70)),
      child: Container(
        // margin: EdgeInsets.only(left: 10),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              CupertinoIcons.clock,
              size: 18,
              color: AppColors.kWhite,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              '$hours: $minutes: $seconds',
              style: const TextStyle(
                fontFamily: 'Montserrat-SemiBold',
                fontSize: 12,
                color: AppColors.kOffWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
