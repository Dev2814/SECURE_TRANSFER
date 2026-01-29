// Theme 1 ==========================================================================================================

// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'dart:ui';
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:http/http.dart' as http;
// import 'package:crypto/crypto.dart';
// import 'package:open_filex/open_filex.dart'; // Handles automatic file opening
//
// class ReceiveScreen extends StatefulWidget {
//   const ReceiveScreen({super.key});
//
//   @override
//   State<ReceiveScreen> createState() => _ReceiveScreenState();
// }
//
// class _ReceiveScreenState extends State<ReceiveScreen> {
//   final TextEditingController _codeController = TextEditingController();
//
//   bool _isOpeningCamera = false;
//   bool _isDownloading = false;
//   bool _isVerifying = false;
//
//   double _downloadProgress = 0.0;
//   String _loaderMessage = "";
//
//   final String _baseUrl = "http://192.168.31.25:2814";
//
//   String _hashOtp(String otp) {
//     return sha256.convert(utf8.encode(otp)).toString();
//   }
//
//   Future<Directory> _getDownloadDir() async {
//     final dir = Directory("/storage/emulated/0/Download/SecureTransfer");
//     if (!await dir.exists()) {
//       await dir.create(recursive: true);
//     }
//     return dir;
//   }
//
//   Future<void> _scanFile(File file) async {
//     if (!Platform.isAndroid) return;
//     try {
//       await Process.run("am", [
//         "broadcast",
//         "-a",
//         "android.intent.action.MEDIA_SCANNER_SCAN_FILE",
//         "-d",
//         "file://${file.path}"
//       ]);
//     } catch (e) {
//       debugPrint("Media scan error: $e");
//     }
//   }
//
//   // ---------------- DOWNLOAD, TIMEOUT, & AUTO-OPEN LOGIC ----------------
//   Future<void> _executeDownload(String hash) async {
//     setState(() {
//       _isVerifying = true;
//       _loaderMessage = "Establishing Secure Link...";
//       _downloadProgress = 0;
//     });
//
//     try {
//       final uri = Uri.parse("$_baseUrl/files/download/$hash");
//       final request = http.Request("GET", uri);
//
//       // 1. 10 SECOND CONNECTION TIMEOUT
//       final streamedResponse = await http.Client().send(request).timeout(
//         const Duration(seconds: 10),
//       );
//
//       if (streamedResponse.statusCode != 200) {
//         throw Exception("Invalid or expired session code.");
//       }
//
//       String fileName = "file_${DateTime.now().millisecondsSinceEpoch}";
//       final disposition = streamedResponse.headers['content-disposition'];
//       final contentType = streamedResponse.headers['content-type'];
//
//       if (disposition != null && disposition.contains('filename=')) {
//         fileName = disposition.split('filename=')[1].replaceAll('"', '').trim();
//       } else if (contentType != null) {
//         if (contentType.contains('pdf')) {
//           fileName += ".pdf";
//         }
//         else if (contentType.contains('video')) {
//           fileName += ".mp4";
//         }
//         else if (contentType.contains('image/png')) {
//           fileName += ".png";
//         }
//         else if (contentType.contains('image')) {
//           fileName += ".jpg";
//         }
//         else if (contentType.contains('zip')) {
//           fileName += ".zip";
//         }
//         else {
//           fileName += ".bin";
//         }
//       }
//
//       final dir = await _getDownloadDir();
//       final file = File("${dir.path}/$fileName");
//       final sink = file.openWrite();
//
//       setState(() {
//         _isVerifying = false;
//         _isDownloading = true;
//         _loaderMessage = "Synchronizing Data Stream...";
//       });
//
//       int received = 0;
//       final total = streamedResponse.contentLength ?? 0;
//
//       await for (final chunk in streamedResponse.stream) {
//         sink.add(chunk);
//         received += chunk.length;
//         if (total > 0) {
//           setState(() => _downloadProgress = received / total);
//         }
//       }
//
//       await sink.close();
//
//       final ext = fileName.toLowerCase();
//       if (ext.endsWith(".jpg") || ext.endsWith(".png") || ext.endsWith(".mp4")) {
//         await _scanFile(file);
//       }
//
//       if (!mounted) return;
//       setState(() => _isDownloading = false);
//
//       // --- 2. AUTOMATICALLY OPEN THE FILE ---
//       await OpenFilex.open(file.path);
//
//       // --- 3. AUTOMATICALLY RETURN TO HOME SCREEN ---
//       Navigator.pop(context);
//
//       _showAdvancedPopup(
//         title: "Transfer Success",
//         message: "$fileName opened and saved to Downloads.",
//         isError: false,
//       );
//     } on TimeoutException {
//       if (!mounted) return;
//       setState(() { _isDownloading = false; _isVerifying = false; });
//       _showAdvancedPopup(
//         title: "Connection Timed Out",
//         message: "The server is taking too long to respond. Check your network.",
//         isError: true,
//       );
//     } catch (e) {
//       if (!mounted) return;
//       setState(() { _isDownloading = false; _isVerifying = false; });
//       _showAdvancedPopup(
//         title: "Security Handshake Failed",
//         message: "Unable to verify transfer code. It may be incorrect or expired.",
//         isError: true,
//       );
//     }
//   }
//
//   Future<void> _handleJoinSession() async {
//     final code = _codeController.text.trim();
//     if (code.length != 5) {
//       _showAdvancedPopup(title: "Authentication Error", message: "Enter the full 5-digit security code.", isError: true);
//       return;
//     }
//     await _executeDownload(_hashOtp(code));
//   }
//
//   Future<void> _handleQRScanner() async {
//     setState(() => _isOpeningCamera = true);
//     await Future.delayed(const Duration(milliseconds: 400));
//     if (!mounted) return;
//     setState(() => _isOpeningCamera = false);
//     _showScannerSheet();
//   }
//
//   void _showScannerSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: MediaQuery.of(context).size.height * 0.85,
//         decoration: const BoxDecoration(
//           color: Color(0xFF080E17),
//           borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//         ),
//         child: Column(
//           children: [
//             const SizedBox(height: 12),
//             Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10))),
//             const Padding(
//               padding: EdgeInsets.symmetric(vertical: 24),
//               child: Text("Align QR Code", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
//             ),
//             Expanded(
//               child: ClipRRect(
//                 borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
//                 child: Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     MobileScanner(
//                       onDetect: (capture) {
//                         final raw = capture.barcodes.first.rawValue;
//                         if (raw != null) {
//                           Navigator.pop(context);
//                           final hash = Uri.parse(raw).pathSegments.last;
//                           _executeDownload(hash);
//                         }
//                       },
//                     ),
//                     _buildScannerOverlay(),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showAdvancedPopup({required String title, required String message, required bool isError}) {
//     final overlay = Overlay.of(context);
//     late OverlayEntry overlayEntry;
//     overlayEntry = OverlayEntry(
//       builder: (context) => _AnimatedTopPopup(
//         title: title,
//         message: message,
//         isError: isError,
//         onDismiss: () => overlayEntry.remove(),
//       ),
//     );
//     overlay.insert(overlayEntry);
//   }
//
//   Widget _buildScannerOverlay() {
//     return Stack(
//       children: [
//         ColorFiltered(
//           colorFilter: ColorFilter.mode(
//             Colors.black.withValues(alpha: 0.75),
//             BlendMode.srcOut,
//           ),
//           child: Stack(
//             children: [
//               Container(decoration: const BoxDecoration(color: Colors.black, backgroundBlendMode: BlendMode.dstOut)),
//               Center(
//                 child: Container(
//                   width: 260,
//                   height: 260,
//                   decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         Center(
//           child: SizedBox(
//             width: 260,
//             height: 260,
//             child: Stack(
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     border: Border.all(color: const Color(0xFF00C8FF), width: 3),
//                     borderRadius: BorderRadius.circular(35),
//                   ),
//                 ),
//                 const ScanningLine(),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildCombinedLoader() {
//     return BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//       child: Container(
//         color: Colors.black.withValues(alpha: 0.85),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 50),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const SizedBox(
//                   width: 60, height: 60,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 5,
//                     valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C8FF)),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 Text(_loaderMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
//                 if (_isDownloading) ...[
//                   const SizedBox(height: 30),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: LinearProgressIndicator(
//                         minHeight: 8,
//                         value: _downloadProgress,
//                         color: const Color(0xFF00C8FF),
//                         backgroundColor: Colors.white10
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   Text("${(_downloadProgress * 100).toInt()}% Synchronized", style: const TextStyle(color: Color(0xFF00C8FF), fontWeight: FontWeight.bold)),
//                 ]
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF080E17),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text("Receive Files.", style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.white)),
//                   const SizedBox(height: 8),
//                   const Text("Enter the unique session code to sync data.", style: TextStyle(fontSize: 15, color: Colors.white38)),
//                   const SizedBox(height: 60),
//                   _buildCodeInput(),
//                   const SizedBox(height: 60),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 68,
//                     child: ElevatedButton(
//                       onPressed: _handleJoinSession,
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF00C8FF),
//                           foregroundColor: Colors.black,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
//                       ),
//                       child: const Text("Initialize Download", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Center(
//                     child: TextButton.icon(
//                       onPressed: _handleQRScanner,
//                       icon: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF00C8FF), size: 22),
//                       label: const Text("Scan Quick QR", style: TextStyle(color: Color(0xFF00C8FF), fontSize: 16, fontWeight: FontWeight.w600)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_isVerifying || _isDownloading) _buildCombinedLoader(),
//           // FIXED: Colors.black.withValues instead of undefined black92
//           if (_isOpeningCamera) Container(color: Colors.black.withValues(alpha: 0.92), child: const Center(child: CircularProgressIndicator(color: Color(0xFF00C8FF)))),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCodeInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 70),
//       decoration: BoxDecoration(
//           color: const Color(0xFF101A2D),
//           borderRadius: BorderRadius.circular(32),
//           border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 1.5),
//           boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 40, offset: const Offset(0, 20))]
//       ),
//       child: TextField(
//         controller: _codeController,
//         textAlign: TextAlign.center,
//         keyboardType: TextInputType.number,
//         maxLength: 5,
//         style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Color(0xFF00C8FF), letterSpacing: 12),
//         decoration: const InputDecoration(
//             border: InputBorder.none,
//             counterText: "",
//             hintText: "•••••",
//             hintStyle: TextStyle(color: Colors.white10, letterSpacing: 12)
//         ),
//       ),
//     );
//   }
// }
//
// class _AnimatedTopPopup extends StatefulWidget {
//   final String title;
//   final String message;
//   final bool isError;
//   final VoidCallback onDismiss;
//   const _AnimatedTopPopup({required this.title, required this.message, required this.isError, required this.onDismiss});
//   @override
//   State<_AnimatedTopPopup> createState() => _AnimatedTopPopupState();
// }
//
// class _AnimatedTopPopupState extends State<_AnimatedTopPopup> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<Offset> _offsetAnimation;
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
//   @override
//   void dispose() { _controller.dispose(); super.dispose(); }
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
//             padding: const EdgeInsets.all(18),
//             decoration: BoxDecoration(
//                 color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(24),
//                 border: Border.all(color: themeColor.withValues(alpha: 0.4), width: 1.5),
//                 boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 20, offset: Offset(0, 10))]
//             ),
//             child: Row(
//               children: [
//                 Icon(widget.isError ? Icons.warning_amber_rounded : Icons.verified_user_rounded, color: themeColor, size: 28),
//                 const SizedBox(width: 18),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
//                       Text(widget.message, style: const TextStyle(color: Colors.white54, fontSize: 14)),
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
//
// class ScanningLine extends StatefulWidget {
//   const ScanningLine({super.key});
//   @override
//   State<ScanningLine> createState() => _ScanningLineState();
// }
//
// class _ScanningLineState extends State<ScanningLine> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
//   }
//   @override
//   void dispose() { _controller.dispose(); super.dispose(); }
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, child) {
//         return Positioned(
//           top: _controller.value * 230 + 15, left: 20, right: 20,
//           child: Container(
//             height: 4,
//             decoration: BoxDecoration(
//               boxShadow: [BoxShadow(color: const Color(0xFF00C8FF).withValues(alpha: 0.6), blurRadius: 15, spreadRadius: 2)],
//               borderRadius: BorderRadius.circular(10),
//               gradient: const LinearGradient(colors: [Colors.transparent, Color(0xFF00C8FF), Colors.transparent]),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//

// Theme 2 =================================================================================================================

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:open_filex/open_filex.dart';

class ReceiveScreen extends StatefulWidget {
  const ReceiveScreen({super.key});

  @override
  State<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends State<ReceiveScreen> {
  final TextEditingController _codeController = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController();

  bool _isDownloading = false;
  bool _isVerifying = false;
  double _downloadProgress = 0.0;
  String _loaderMessage = "";

  final String _baseUrl = "http://192.168.31.25:2814";

  String _hashOtp(String otp) {
    return sha256.convert(utf8.encode(otp)).toString();
  }

  Future<Directory> _getDownloadDir() async {
    final dir = Directory("/storage/emulated/0/Download/SecureTransfer");
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _scanFile(File file) async {
    if (!Platform.isAndroid) return;
    try {
      await Process.run("am", [
        "broadcast",
        "-a",
        "android.intent.action.MEDIA_SCANNER_SCAN_FILE",
        "-d",
        "file://${file.path}"
      ]);
    } catch (e) {
      debugPrint("Media scan error: $e");
    }
  }

  Future<void> _executeDownload(String hash) async {
    setState(() {
      _isVerifying = true;
      _loaderMessage = "ESTABLISHING SECURE LINK...";
      _downloadProgress = 0;
    });

    try {
      final uri = Uri.parse("$_baseUrl/files/download/$hash");
      final request = http.Request("GET", uri);

      final streamedResponse = await http.Client().send(request).timeout(
        const Duration(seconds: 10),
      );

      if (streamedResponse.statusCode != 200) {
        throw Exception("Invalid session code.");
      }

      String fileName = "file_${DateTime.now().millisecondsSinceEpoch}";
      final disposition = streamedResponse.headers['content-disposition'];
      final contentType = streamedResponse.headers['content-type'];

      if (disposition != null && disposition.contains('filename=')) {
        fileName = disposition.split('filename=')[1].replaceAll('"', '').trim();
      } else if (contentType != null) {
        if (contentType.contains('pdf')) fileName += ".pdf";
        else if (contentType.contains('video')) fileName += ".mp4";
        else if (contentType.contains('image/png')) fileName += ".png";
        else if (contentType.contains('image')) fileName += ".jpg";
        else if (contentType.contains('zip')) fileName += ".zip";
        else fileName += ".bin";
      }

      final dir = await _getDownloadDir();
      final file = File("${dir.path}/$fileName");
      final sink = file.openWrite();

      setState(() {
        _isVerifying = false;
        _isDownloading = true;
        _loaderMessage = "SYNCHRONIZING DATA...";
      });

      int received = 0;
      final total = streamedResponse.contentLength ?? 0;

      await for (final chunk in streamedResponse.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          setState(() => _downloadProgress = received / total);
        }
      }

      await sink.close();

      final ext = fileName.toLowerCase();
      if (ext.endsWith(".jpg") || ext.endsWith(".png") || ext.endsWith(".mp4")) {
        await _scanFile(file);
      }

      if (!mounted) return;
      setState(() => _isDownloading = false);

      await OpenFilex.open(file.path);
      Navigator.pop(context);

      _showAnimatedPopup(
        title: "TRANSFER SUCCESS",
        message: "$fileName saved to Downloads.",
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() { _isDownloading = false; _isVerifying = false; });
      _showAnimatedPopup(
        title: "HANDSHAKE FAILED",
        message: "Unable to verify code. It may be expired.",
        isError: true,
      );
    }
  }

  void _showAnimatedPopup({required String title, required String message, required bool isError}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AnimatedIndustrialPopup(
        title: title,
        message: message,
        isError: isError,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  void _openScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A0A0A),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text("SCAN UPLINK QR", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 3)),
            ),
            Expanded(
              child: MobileScanner(
                controller: _scannerController,
                onDetect: (capture) {
                  final String? rawValue = capture.barcodes.first.rawValue;
                  if (rawValue != null) {
                    Navigator.pop(context);
                    final hash = rawValue.split('/').last;
                    _executeDownload(hash);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    ).then((_) => _scannerController.stop());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // --- BACKGROUND ICONS: ALIGNED ACROSS ALL SCREENS ---
          Positioned(
            top: -40,
            right: -40,
            child: Icon(Icons.hub_outlined, size: 200, color: Colors.white.withValues(alpha: 0.02)),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Icon(Icons.hub_outlined, size: 200, color: Colors.white.withValues(alpha: 0.02)),
          ),
          Positioned.fill(
            top: 150,
            bottom: 150,
            child: Icon(
                Icons.shield_outlined,
                size: 100,
                color: Colors.white.withValues(alpha: 0.015)
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("SYNC\nASSETS.", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1)),
                const SizedBox(height: 60),

                // Centered Industrial Input Box
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: TextField(
                    controller: _codeController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 5,
                    style: const TextStyle(color: Colors.white, fontSize: 50, fontWeight: FontWeight.w900, letterSpacing: 15),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: "",
                      hintText: "•••••",
                      hintStyle: TextStyle(color: Colors.white10),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 68,
                  child: ElevatedButton(
                    onPressed: () => _executeDownload(_hashOtp(_codeController.text.trim())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE2E8F0),
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: const Text("INITIALIZE SYNC", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ),
                ),

                const SizedBox(height: 30),
                Center(
                  child: TextButton.icon(
                    onPressed: _openScanner,
                    icon: const Icon(Icons.qr_code_scanner, color: Colors.white38, size: 18),
                    label: const Text("USE OPTICAL SCANNER", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2)),
                  ),
                )
              ],
            ),
          ),
          if (_isVerifying || _isDownloading) _buildLoader(),
        ],
      ),
    );
  }

  Widget _buildLoader() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: Container(
        color: Colors.black87,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Colors.white, strokeWidth: 1.5),
                const SizedBox(height: 40),
                Text(_loaderMessage, style: const TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 5, fontWeight: FontWeight.w900)),
                if (_isDownloading) ...[
                  const SizedBox(height: 20),
                  LinearProgressIndicator(value: _downloadProgress, color: Colors.white, backgroundColor: Colors.white10, minHeight: 1),
                ]
              ],
            ),
          ),
        ),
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
                Icon(widget.isError ? Icons.gpp_maybe_outlined : Icons.verified_outlined,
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
