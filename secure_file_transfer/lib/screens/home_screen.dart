// Theme 1 ==========================================================================================================

// import 'package:flutter/material.dart';
// import 'dart:ui';
// import 'send_file_screen.dart';
// import 'receive_screen.dart';
//
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   bool _isLoading = false;
//   String _loadingMessage = "";
//
//   // Unified navigation handler with loader
//   Future<void> _handleNavigation({required bool isSending}) async {
//     setState(() {
//       _isLoading = true;
//       _loadingMessage = isSending
//           ? "Preparing Secure Tunnel..."
//           : "Establishing Connection...";
//     });
//
//     // Simulate server handshake/session creation
//     await Future.delayed(const Duration(seconds: 2));
//
//     if (mounted) {
//       setState(() => _isLoading = false);
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => isSending ? const SendFileScreen() : const ReceiveScreen(),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF080E17),
//       body: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 60.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Spacer(),
//                 const Text(
//                   "Secure File Transfer",
//                   style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   "The fastest way to move data.",
//                   style: TextStyle(fontSize: 18, color: Colors.white.withValues(alpha: 0.6)),
//                 ),
//                 const Spacer(flex: 2),
//                 _buildActionButton(
//                   context,
//                   title: "Send Files",
//                   subtitle: "Share from this device",
//                   icon: Icons.upload_rounded,
//                   isPrimary: true,
//                   onTap: () => _handleNavigation(isSending: true), // Added loader here
//                 ),
//                 const SizedBox(height: 20),
//                 _buildActionButton(
//                   context,
//                   title: "Receive Files",
//                   subtitle: "Enter code to download",
//                   icon: Icons.download_rounded,
//                   isPrimary: false,
//                   onTap: () => _handleNavigation(isSending: false), // Added loader here
//                 ),
//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//
//           if (_isLoading) _buildAdvancedLoader(_loadingMessage),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAdvancedLoader(String message) {
//     return BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//       child: Container(
//         color: Colors.black.withValues(alpha: 0.6),
//         child: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   const SizedBox(
//                     width: 100,
//                     height: 100,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 3,
//                       valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C8FF)),
//                     ),
//                   ),
//                   TweenAnimationBuilder<double>(
//                     tween: Tween(begin: 0.0, end: 1.0),
//                     duration: const Duration(seconds: 3),
//                     curve: Curves.linear,
//                     builder: (context, value, child) {
//                       return Transform.rotate(
//                         angle: value * 2 * 3.14,
//                         child: Container(
//                           width: 75,
//                           height: 75,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: const Color(0xFF00C8FF).withValues(alpha: 0.2),
//                               width: 10,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                   const Icon(Icons.shield_moon_rounded, color: Color(0xFF00C8FF), size: 45),
//                 ],
//               ),
//               const SizedBox(height: 35),
//               Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 0.8,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const Text(
//                 "Ensuring end-to-end encryption",
//                 style: TextStyle(color: Colors.white54, fontSize: 14),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ... (Keep the _buildActionButton widget as it was)
//   Widget _buildActionButton(BuildContext context, {required String title, required String subtitle, required IconData icon, required bool isPrimary, required VoidCallback onTap}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(24.0),
//         decoration: BoxDecoration(
//           color: isPrimary ? const Color(0xFF00C8FF) : const Color(0xFF101A2D),
//           borderRadius: BorderRadius.circular(24),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: isPrimary ? Colors.black : Colors.white, size: 28),
//             const SizedBox(width: 20),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isPrimary ? Colors.black : Colors.white)),
//                 Text(subtitle, style: TextStyle(fontSize: 14, color: isPrimary ? Colors.black54 : Colors.white54)),
//               ],
//             ),
//             const Spacer(),
//             Icon(Icons.arrow_forward_ios_rounded, color: isPrimary ? Colors.black54 : Colors.white54, size: 18),
//           ],
//         ),
//       ),
//     );
//   }
// }

// Theme 2 ======================================================================================================================

import 'package:flutter/material.dart';
import '../industrial_ui.dart';
import 'send_file_screen.dart';
import 'receive_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;
  String _loadingMessage = "";

  Future<void> _handleNavigation({required bool isSending}) async {
    setState(() {
      _isLoading = true;
      _loadingMessage = isSending ? "ENCRYPTING TUNNEL" : "INITIALIZING HANDSHAKE";
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.push(context, MaterialPageRoute(builder: (context) =>
      isSending ? const SendFileScreen() : const ReceiveScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Icon: Top Right
          Positioned(
            top: -40,
            right: -40,
            child: Icon(Icons.hub_outlined, size: 300, color: Colors.white.withValues(alpha: 0.02)),
          ),

          // Background Icon: Bottom Left
          Positioned(
            bottom: -40,
            left: -40,
            child: Icon(Icons.hub_outlined, size: 300, color: Colors.white.withValues(alpha: 0.02)),
          ),

          // --- ADJUSTED SHIELD ICON: Center between Text and Buttons ---
          Positioned.fill(
            top: 150, // Pushes it down below the main text header
            bottom: 150, // Keeps it above the action buttons
            child: Icon(
                Icons.shield_outlined,
                size: 300,
                color: Colors.white.withValues(alpha: 0.015)
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 3),
                const Text("SECURE\nTRANSFER.", style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -2, height: 0.9)),
                const SizedBox(height: 20),
                Container(width: 40, height: 4, color: const Color(0xFFE2E8F0)),
                const Spacer(flex: 4),
                _buildAction(title: "UPLINK ASSETS", subtitle: "SEND DATA TO REMOTE NODE", icon: Icons.north_east_rounded, isPrimary: true, onTap: () => _handleNavigation(isSending: true)),
                const SizedBox(height: 16),
                _buildAction(title: "SYNC ASSETS", subtitle: "DOWNLOAD VIA SESSION KEY", icon: Icons.south_west_rounded, isPrimary: false, onTap: () => _handleNavigation(isSending: false)),
                const SizedBox(height: 60),
              ],
            ),
          ),
          if (_isLoading) IndustrialLoader(message: _loadingMessage),
        ],
      ),
    );
  }

  Widget _buildAction({required String title, required String subtitle, required IconData icon, required bool isPrimary, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFE2E8F0) : Colors.transparent,
          border: isPrimary ? null : Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: isPrimary ? Colors.black : Colors.white, letterSpacing: 1)),
                Text(subtitle, style: TextStyle(fontSize: 10, color: isPrimary ? Colors.black54 : Colors.white24, fontWeight: FontWeight.w700)),
              ],
            ),
            const Spacer(),
            Icon(icon, color: isPrimary ? Colors.black : Colors.white, size: 22),
          ],
        ),
      ),
    );
  }
}