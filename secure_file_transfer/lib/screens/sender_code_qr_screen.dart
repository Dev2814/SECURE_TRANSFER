// Theme 1 ======================================================================================================================

// import 'dart:convert';
// import 'dart:async';
// import 'dart:typed_data';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
//
//
// class SenderCodeQRScreen extends StatefulWidget {
//   final String otp;
//   final String qrBase64;
//   final int expiresIn;
//   final String downloadUrl;
//   final String otpHash;
//
//   const SenderCodeQRScreen({
//     super.key,
//     required this.otp,
//     required this.qrBase64,
//     required this.expiresIn,
//     required this.downloadUrl,
//     required this.otpHash,
//   });
//
//   @override
//   State<SenderCodeQRScreen> createState() => _SenderCodeQRScreenState();
// }
//
// class _SenderCodeQRScreenState extends State<SenderCodeQRScreen> {
//   late Uint8List _qrBytes;
//   late Timer _expiryTimer;
//   late Timer _statusTimer;
//   late int _remaining;
//   String _transferStatus = "Waiting for receiver...";
//   bool _isCompleted = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _qrBytes = base64Decode(widget.qrBase64);
//     _remaining = widget.expiresIn;
//
//     // Countdown Timer
//     _expiryTimer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (_remaining <= 0) {
//         t.cancel();
//         if (mounted) setState(() {});
//       } else {
//         if (mounted) setState(() => _remaining--);
//       }
//     });
//
//     // Backend Polling
//     _statusTimer = Timer.periodic(const Duration(seconds: 3), (t) {
//       _checkStatus();
//     });
//   }
//
//   // --- SUCCESS NOTIFICATION POPUP ---
//   void _showSuccessPopup() {
//     final overlay = Overlay.of(context);
//     late OverlayEntry overlayEntry;
//
//     overlayEntry = OverlayEntry(
//       builder: (context) => _AnimatedTopPopup(
//         title: "File Downloaded!",
//         message: "The receiver has successfully saved your files.",
//         isError: false,
//         onDismiss: () => overlayEntry.remove(),
//       ),
//     );
//
//     overlay.insert(overlayEntry);
//   }
//
//   Future<void> _checkStatus() async {
//     if (_isCompleted) return;
//     try {
//       final url = Uri.parse("http://192.168.31.25:2814/files/transfer/status/${widget.otpHash}");
//       final response = await http.get(url);
//
//       if (!mounted) return;
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         String status = data["status"];
//
//         if (status == "completed" || status == "Transfer completed") {
//           HapticFeedback.lightImpact();
//
//           setState(() {
//             _transferStatus = "Transfer Complete!";
//             _isCompleted = true;
//             _statusTimer.cancel();
//             _expiryTimer.cancel(); // STOP TIMERS
//           });
//           _showSuccessPopup(); // SHOW NOTIFICATION
//         } else if (status == "available") {
//           setState(() => _transferStatus = "Ready for pickup...");
//         } else if (status == "invalid") {
//           setState(() => _transferStatus = "Transfer Expired");
//           _statusTimer.cancel();
//           _expiryTimer.cancel();
//         }
//       }
//     } catch (e) {
//       debugPrint("Status check failed: $e");
//     }
//   }
//
//   @override
//   void dispose() {
//     _expiryTimer.cancel();
//     _statusTimer.cancel();
//     super.dispose();
//   }
//
//   String get _timeText {
//     if (_isCompleted) return "Transfer finalized";
//     if (_remaining <= 0) return "OTP Expired";
//     final m = _remaining ~/ 60;
//     final s = _remaining % 60;
//     return "Expires in ${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isExpired = _remaining <= 0 && !_isCompleted;
//
//     return Scaffold(
//       backgroundColor: const Color(0xFF080E17),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       // --- WRAPPING IN SCROLL VIEW TO PREVENT YELLOW LINES (OVERFLOW) ---
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Ready to Send.",
//                 style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                       _timeText,
//                       style: TextStyle(
//                         color: _isCompleted
//                             ? Colors.greenAccent
//                             : (isExpired ? Colors.redAccent : Colors.white54),
//                         fontWeight: (isExpired || _isCompleted) ? FontWeight.bold : FontWeight.normal,
//                       )
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: _isCompleted
//                           ? Colors.green.withValues(alpha: 0.2)
//                           : const Color(0xFF00C8FF).withValues(alpha: 0.2),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       _transferStatus.toUpperCase(),
//                       style: TextStyle(
//                         color: _isCompleted ? Colors.greenAccent : const Color(0xFF00C8FF),
//                         fontSize: 11,
//                         fontWeight: FontWeight.w900,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 40),
//
//               // --- OTP BOX WITH BLUR ---
//               AnimatedContainer(
//                 duration: const Duration(milliseconds: 500),
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 50),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF101A2D),
//                   borderRadius: BorderRadius.circular(24),
//                   border: Border.all(
//                     color: _isCompleted
//                         ? Colors.greenAccent.withValues(alpha: 0.5)
//                         : (isExpired ? Colors.redAccent.withValues(alpha: 0.5) : Colors.transparent),
//                     width: 2,
//                   ),
//                 ),
//                 child: Center(
//                   child: ImageFiltered(
//                     imageFilter: ImageFilter.blur(
//                       sigmaX: _isCompleted ? 12.0 : 0.0,
//                       sigmaY: _isCompleted ? 12.0 : 0.0,
//                     ),
//                     child: Text(
//                       widget.otp,
//                       style: TextStyle(
//                         fontSize: 56,
//                         fontWeight: FontWeight.bold,
//                         color: _isCompleted ? Colors.greenAccent : const Color(0xFF00C8FF),
//                         letterSpacing: 8,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 40),
//               Center(
//                 child: Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     AnimatedOpacity(
//                       duration: const Duration(milliseconds: 500),
//                       opacity: (_isCompleted || isExpired) ? 0.05 : 1.0,
//                       child: Container(
//                         padding: const EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         child: Image.memory(
//                           _qrBytes,
//                           width: 200,
//                           height: 200,
//                           fit: BoxFit.contain,
//                         ),
//                       ),
//                     ),
//                     if (_isCompleted)
//                       const Icon(Icons.check_circle_rounded, size: 100, color: Colors.greenAccent),
//                     if (isExpired)
//                       const Icon(Icons.timer_off_outlined, size: 100, color: Colors.redAccent),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 60), // Space instead of Spacer
//
//               // --- RESEND BUTTON ---
//               if (_isCompleted || isExpired)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 30),
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 60,
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _isCompleted ? const Color(0xFF00C8FF) : Colors.redAccent,
//                         foregroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                       ),
//                       child: const Text(
//                         "RESEND OR PICK NEW FILES",
//                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // --- ANIMATED POPUP COMPONENT ---
// class _AnimatedTopPopup extends StatefulWidget {
//   final String title;
//   final String message;
//   final bool isError;
//   final VoidCallback onDismiss;
//
//   const _AnimatedTopPopup({required this.title, required this.message, required this.isError, required this.onDismiss});
//
//   @override
//   State<_AnimatedTopPopup> createState() => _AnimatedTopPopupState();
// }
//
// class _AnimatedTopPopupState extends State<_AnimatedTopPopup> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<Offset> _offsetAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
//     _offsetAnimation = Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
//     _controller.forward();
//     Timer(const Duration(milliseconds: 3500), () {
//       if (mounted) _controller.reverse().then((_) => widget.onDismiss());
//     });
//   }
//
//   @override
//   void dispose() { _controller.dispose(); super.dispose(); }
//
//   @override
//   Widget build(BuildContext context) {
//     final Color themeColor = widget.isError ? Colors.redAccent : const Color(0xFF00C8FF);
//     return Positioned(
//       top: 60, left: 20, right: 20,
//       child: SlideTransition(
//         position: _offsetAnimation,
//         child: Material(
//           color: Colors.transparent,
//           child: Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFF1E293B),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: themeColor.withValues(alpha: 0.5), width: 1.5),
//             ),
//             child: Row(
//               children: [
//                 Icon(widget.isError ? Icons.warning_amber_rounded : Icons.file_download_done_rounded, color: themeColor),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//                       Text(widget.message, style: const TextStyle(color: Colors.white54, fontSize: 13)),
//                     ],
//                   ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// Theme 2 ======================================================================================================================

import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class SenderCodeQRScreen extends StatefulWidget {
  final String otp, qrBase64, otpHash, downloadUrl;
  final int expiresIn;

  const SenderCodeQRScreen({
    super.key,
    required this.otp,
    required this.qrBase64,
    required this.expiresIn,
    required this.otpHash,
    required this.downloadUrl,
  });

  @override
  State<SenderCodeQRScreen> createState() => _SenderCodeQRScreenState();
}

class _SenderCodeQRScreenState extends State<SenderCodeQRScreen> {
  late int _remaining;
  Timer? _expiryTimer;
  Timer? _statusTimer;
  String _transferStatus = "WAITING FOR RECEIVER";
  bool _isCompleted = false;
  late Uint8List _qrBytes;

  @override
  void initState() {
    super.initState();
    _remaining = widget.expiresIn;
    _qrBytes = base64Decode(widget.qrBase64);
    _startTimers();
  }

  void _startTimers() {
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 0) {
        t.cancel();
        _statusTimer?.cancel();
        if (mounted) setState(() => _transferStatus = "SESSION EXPIRED");
      } else if (!_isCompleted) {
        if (mounted) setState(() => _remaining--);
      }
    });

    _statusTimer = Timer.periodic(const Duration(seconds: 3), (t) => _checkStatus());
  }

  Future<void> _checkStatus() async {
    if (_isCompleted) return;
    try {
      final res = await http.get(Uri.parse("http://192.168.31.25:2814/files/transfer/status/${widget.otpHash}"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        String status = data["status"].toString().toLowerCase();

        if (status.contains("completed")) {
          HapticFeedback.heavyImpact();
          _stopTimers();
          _showAnimatedSuccessPopup();
        } else if (status.contains("available")) {
          if (mounted) setState(() => _transferStatus = "READY FOR PICKUP");
        }
      }
    } catch (_) {}
  }

  void _stopTimers() {
    _expiryTimer?.cancel();
    _statusTimer?.cancel();
    if (mounted) setState(() => _isCompleted = true);
  }

  void _showAnimatedSuccessPopup() {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AnimatedIndustrialPopup(
        title: "TRANSMISSION SUCCESS",
        message: "The assets have been synchronized by the remote node.",
        isError: false,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isExpired = _remaining <= 0 && !_isCompleted;
    final Color accentColor = _isCompleted ? Colors.greenAccent : (isExpired ? Colors.redAccent : const Color(0xFFE2E8F0));

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const CloseButton(color: Colors.white)
      ),
      body: Stack(
        children: [
          // --- BACKGROUND ICONS: ALIGNED WITH OTHER SCREENS ---
          Positioned(
            top: -40,
            right: -40,
            child: Icon(Icons.hub_outlined, size: 300, color: Colors.white.withValues(alpha: 0.02)),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Icon(Icons.hub_outlined, size: 300, color: Colors.white.withValues(alpha: 0.02)),
          ),
          Positioned.fill(
            top: 150,
            bottom: 150,
            child: Icon(
                Icons.shield_outlined,
                size: 300,
                color: Colors.white.withValues(alpha: 0.015)
            ),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("UPLINK ACTIVE", style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 5, fontWeight: FontWeight.w900)),
                const SizedBox(height: 40),

                // --- OTP BOX WITH CENTERED STATUS ---
                Container(
                  width: double.infinity,
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    border: Border.all(color: accentColor.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: _isCompleted ? 12.0 : 0.0, sigmaY: _isCompleted ? 12.0 : 0.0),
                        child: Text(widget.otp,
                            style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: accentColor, letterSpacing: 10)),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.05),
                          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
                        ),
                        child: Text(_isCompleted ? "COMPLETED" : _transferStatus,
                            style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: (_isCompleted || isExpired) ? 0.05 : 1.0,
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          color: Colors.white,
                          child: Image.memory(_qrBytes, width: 180, height: 180),
                        ),
                      ),
                      if (_isCompleted) const Icon(Icons.check_circle_rounded, size: 100, color: Colors.greenAccent),
                      if (isExpired) const Icon(Icons.timer_off_outlined, size: 100, color: Colors.redAccent),
                    ],
                  ),
                ),

                const SizedBox(height: 45),

                // --- REDESIGNED TIMER SECTION ---
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _isCompleted ? "TRANSFER FINALIZED" : "NODE TTL EXPIRES IN",
                          style: TextStyle(color: accentColor.withValues(alpha: 0.4), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isExpired ? "00:00" : "${(_remaining ~/ 60).toString().padLeft(2, '0')}:${(_remaining % 60).toString().padLeft(2, '0')}",
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                if (_isCompleted || isExpired)
                  SizedBox(
                    width: double.infinity, height: 65,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isCompleted ? const Color(0xFFE2E8F0) : Colors.redAccent,
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: Text("RESEND OR PICK NEW ASSETS",
                          style: TextStyle(color: _isCompleted ? Colors.black : Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedIndustrialPopup extends StatefulWidget {
  final String title, message;
  final bool isError;
  final VoidCallback onDismiss;
  const _AnimatedIndustrialPopup({required this.title, required this.message, required this.isError, required this.onDismiss});

  @override
  State<_AnimatedIndustrialPopup> createState() => _AnimatedIndustrialPopupState();
}

class _AnimatedIndustrialPopupState extends State<_AnimatedIndustrialPopup> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _offsetAnimation = Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();
    Timer(const Duration(milliseconds: 3500), () {
      if (mounted) {
        _controller.reverse().then((_) => widget.onDismiss());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60, left: 20, right: 20,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              border: Border.all(color: widget.isError ? Colors.redAccent : const Color(0xFFE2E8F0), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(widget.isError ? Icons.gpp_maybe_outlined : Icons.verified_sharp,
                    color: widget.isError ? Colors.redAccent : const Color(0xFFE2E8F0)),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)),
                      Text(widget.message, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}