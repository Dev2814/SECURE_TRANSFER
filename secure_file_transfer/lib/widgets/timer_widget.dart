// Theme 1 ======================================================================================================================

// import 'dart:async';
// import 'package:flutter/material.dart';
//
// class SessionTimer extends StatefulWidget {
//   final int durationSeconds;
//   const SessionTimer({super.key, required this.durationSeconds});
//
//   @override
//   State<SessionTimer> createState() => _SessionTimerState();
// }
//
// class _SessionTimerState extends State<SessionTimer> {
//   late int _timeLeft;
//   Timer? _timer;
//
//   @override
//   void initState() {
//     super.initState();
//     _timeLeft = widget.durationSeconds;
//     _startTimer();
//   }
//
//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_timeLeft > 0) {
//         if (mounted) {
//           setState(() => _timeLeft--);
//         }
//       } else {
//         _timer?.cancel();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isLowTime = _timeLeft < 30;
//     final Color accentColor = isLowTime ? Colors.red : const Color(0xFF00FFC2);
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         // Using the new .withValues(alpha: ...) method
//         color: accentColor.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: accentColor,
//           width: 0.5,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.timer_outlined, size: 14, color: accentColor),
//           const SizedBox(width: 5),
//           Text(
//             "ACTIVE: ${_timeLeft}s",
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.bold,
//               color: accentColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// Theme 2 ======================================================================================================================

import 'dart:async';
import 'package:flutter/material.dart';

class SessionTimer extends StatefulWidget {
  final int durationSeconds;
  const SessionTimer({super.key, required this.durationSeconds});
  @override
  State<SessionTimer> createState() => _SessionTimerState();
}

class _SessionTimerState extends State<SessionTimer> {
  late int _timeLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.durationSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) { if (mounted) setState(() => _timeLeft--); }
      else { _timer?.cancel(); }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final bool isLow = _timeLeft < 30;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isLow ? Colors.redAccent.withValues(alpha: 0.1) : const Color(0xFFE2E8F0).withValues(alpha: 0.05),
        border: Border.all(color: isLow ? Colors.redAccent : Colors.white12, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_clock_outlined, size: 14, color: isLow ? Colors.redAccent : const Color(0xFFE2E8F0)),
          const SizedBox(width: 10),
          Text("NODE TTL: ${_timeLeft}s", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isLow ? Colors.redAccent : const Color(0xFFE2E8F0), letterSpacing: 1.5)),
        ],
      ),
    );
  }
}