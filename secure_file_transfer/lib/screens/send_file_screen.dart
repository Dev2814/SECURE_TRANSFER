// Theme 1 ======================================================================================================================

// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'sender_code_qr_screen.dart';
//
// import 'dart:async';
// import 'dart:ui';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// class SendFileScreen extends StatefulWidget {
//   const SendFileScreen({super.key});
//
//   @override
//   State<SendFileScreen> createState() => _SendFileScreenState();
// }
//
// class _SendFileScreenState extends State<SendFileScreen> {
//   String _statusText = "Tap to select files";
//   bool _isFileSelected = false;
//   bool _isGenerating = false;
//   bool _isSizeError = false;
//   bool _isPickerActive = false;
//   bool _isProcessingFiles = false;
//
//   List<PlatformFile> _selectedFiles = [];
//
//   final String _uploadUrl = "http://192.168.31.25:2814/files/upload";
//
//
//   void _showAdvancedPopup({
//     required BuildContext context,
//     required String title,
//     required String message,
//     required bool isError,
//   }) {
//     final overlay = Overlay.of(context);
//     late OverlayEntry overlayEntry;
//
//     overlayEntry = OverlayEntry(
//       builder: (context) => _AnimatedTopPopup(
//         title: title,
//         message: message,
//         isError: isError,
//         onDismiss: () {
//           overlayEntry.remove();
//         },
//       ),
//     );
//
//     overlay.insert(overlayEntry);
//   }
//
//   Future<void> _pickFiles() async {
//     if (_isPickerActive) return;
//
//     try {
//       setState(() => _isPickerActive = true);
//       FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
//
//       if (result != null && result.files.isNotEmpty) {
//         setState(() => _isProcessingFiles = true);
//         await Future.delayed(const Duration(milliseconds: 800));
//
//         if (!mounted) return;
//
//         _selectedFiles = result.files;
//         int totalSizeBytes = result.files.fold(0, (sum, file) => sum + file.size);
//         double totalSizeMb = totalSizeBytes / (1024 * 1024);
//
//         setState(() {
//           _isProcessingFiles = false;
//           if (totalSizeMb > 500) {
//             _isSizeError = true;
//             _isFileSelected = false;
//             _statusText = "Limit Exceeded ("
//                 "${totalSizeMb.toStringAsFixed(1)}MB"
//                 ")";
//             _showAdvancedPopup(
//                 context: context,
//                 title: "File Too Large",
//                 message: "Exceeds 500MB limit.",
//                 isError: true
//             );
//           } else {
//             _isSizeError = false;
//             _isFileSelected = true;
//             _statusText = "${result.files.length} file(s) selected";
//             _showAdvancedPopup(
//                 context: context,
//                 title: "Files Attached",
//                 message: "Ready for transfer.",
//                 isError: false
//             );
//           }
//         });
//       }
//     } finally {
//       setState(() => _isPickerActive = false);
//     }
//   }
//
//   Future<void> _handleGenerateCode() async {
//     if (_selectedFiles.isEmpty) return;
//     setState(() => _isGenerating = true);
//
//     try {
//       final uri = Uri.parse(_uploadUrl);
//       final request = http.MultipartRequest("POST", uri);
//       for (final file in _selectedFiles) {
//         if (file.path != null) {
//           request.files.add(await http.MultipartFile.fromPath("file", file.path!));
//         }
//       }
//
//       final streamedResponse = await request.send().timeout(const Duration(seconds: 10));
//       final body = await streamedResponse.stream.bytesToString();
//       if (streamedResponse.statusCode != 200) throw Exception("Server Error");
//
//       final data = jsonDecode(body);
//       final otpHash = data["download_url"].toString().split('/').last;
//
//       if (!mounted) return;
//
//       // Navigate to QR Screen
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => SenderCodeQRScreen(
//             otp: data["otp"],
//             qrBase64: data["qr_code_base64"],
//             expiresIn: data["expires_in_seconds"],
//             downloadUrl: data["download_url"],
//             otpHash: otpHash,
//           ),
//         ),
//       );
//
//       // --- RESET STATE FOR RESEND ---
//       setState(() {
//         _selectedFiles = [];
//         _isFileSelected = false;
//         _statusText = "Tap to select files";
//         _isSizeError = false;
//       });
//
//     } catch (e) {
//       if (mounted) {
//         _showAdvancedPopup(
//             context: context,
//             title: "Network Error",
//             message: "Unable to establish a secure connection with the transfer server.",
//             isError: true
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isGenerating = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF080E17),
//       appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
//       body: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(24.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text("Send Files.", style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
//                 const SizedBox(height: 40),
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: _pickFiles,
//                     child: Container(
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF101A2D),
//                         borderRadius: BorderRadius.circular(24),
//                         border: Border.all(color: _isSizeError ? Colors.redAccent : (_isFileSelected ? const Color(0xFF00C8FF) : Colors.transparent), width: 2),
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(_isSizeError ? Icons.warning_amber_rounded : (_isFileSelected ? Icons.check_circle_rounded : Icons.cloud_upload_outlined), size: 80, color: _isSizeError ? Colors.redAccent : const Color(0xFF00C8FF)),
//                           const SizedBox(height: 20),
//                           Text(_statusText, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _isSizeError ? Colors.redAccent : Colors.white)),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 65,
//                   child: ElevatedButton(
//                     onPressed: (_isFileSelected && !_isSizeError) ? _handleGenerateCode : null,
//                     style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C8FF), foregroundColor: Colors.black, disabledBackgroundColor: Colors.white10, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
//                     child: const Text("Generate Code", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (_isProcessingFiles) _buildLoader(0.6),
//           if (_isGenerating) _buildLoader(0.7, "Securing Transfer..."),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLoader(double alpha, [String? text]) {
//     return BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//       child: Container(
//         color: Colors.black.withValues(alpha: alpha),
//         child: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C8FF))),
//               if (text != null) ...[const SizedBox(height: 30), Text(text, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))],
//             ],
//           ),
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
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: themeColor.withValues(alpha: 0.5), width: 1.5)),
//             child: Row(children: [Icon(widget.isError ? Icons.warning_amber_rounded : Icons.file_present_rounded, color: themeColor), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(widget.message, style: const TextStyle(color: Colors.white54, fontSize: 13))]))]),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
//

// Theme 2 ======================================================================================================================

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:ui';
import 'sender_code_qr_screen.dart';

class SendFileScreen extends StatefulWidget {
  const SendFileScreen({super.key});
  @override
  State<SendFileScreen> createState() => _SendFileScreenState();
}

class _SendFileScreenState extends State<SendFileScreen> {
  String _statusText = "SELECT ASSETS";
  bool _isFileSelected = false, _isGenerating = false, _isProcessingFiles = false;
  List<PlatformFile> _selectedFiles = [];
  final String _uploadUrl = "http://192.168.31.25:2814/files/upload";

  void _showPopup(String title, String message, bool isError) {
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

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (result != null) {
        setState(() => _isProcessingFiles = true);
        await Future.delayed(const Duration(milliseconds: 600));
        _selectedFiles = result.files;
        double sizeMb = result.files.fold(0, (sum, f) => sum + f.size) / (1024 * 1024);

        setState(() {
          _isProcessingFiles = false;
          _isFileSelected = sizeMb <= 500;
          _statusText = sizeMb > 500 ? "LIMIT EXCEEDED" : "${result.files.length} ASSETS READY";
        });

        _showPopup(
            sizeMb > 500 ? "REJECTED" : "VERIFIED",
            sizeMb > 500 ? "Maximum 500MB per uplink" : "Assets prepared for node",
            sizeMb > 500
        );
      }
    } catch (_) {}
  }

  Future<void> _handleGenerateCode() async {
    setState(() => _isGenerating = true);
    try {
      final request = http.MultipartRequest("POST", Uri.parse(_uploadUrl));
      for (final file in _selectedFiles) {
        if (file.path != null) request.files.add(await http.MultipartFile.fromPath("file", file.path!));
      }

      final response = await request.send().timeout(const Duration(seconds: 15));
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body);

      if (!mounted) return;

      setState(() {
        _selectedFiles = [];
        _isFileSelected = false;
        _statusText = "SELECT ASSETS";
      });

      Navigator.push(context, MaterialPageRoute(builder: (_) => SenderCodeQRScreen(
          otp: data["otp"],
          qrBase64: data["qr_code_base64"],
          expiresIn: data["expires_in_seconds"],
          otpHash: data["download_url"].toString().split('/').last,
          downloadUrl: data["download_url"]
      )));
    } catch (e) {
      _showPopup("LINK ERROR", "Unable to establish transmission tunnel", true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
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
              onPressed: () => Navigator.pop(context)
          )
      ),
      body: Stack(
        children: [
          // --- BACKGROUND ICONS: MIRRORED FROM HOME SCREEN ---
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

          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("INITIATE\nUPLINK.", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1)),
                const SizedBox(height: 40),
                Expanded(
                  child: GestureDetector(
                    onTap: _pickFiles,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          border: Border.all(color: _isFileSelected ? const Color(0xFFE2E8F0) : Colors.white10)
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_isFileSelected ? Icons.verified_sharp: Icons.add_box_outlined, size: 50, color: _isFileSelected ? Colors.white : Colors.white12),
                          const SizedBox(height: 20),
                          Text(_statusText, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity, height: 68,
                  child: ElevatedButton(
                    onPressed: _isFileSelected ? _handleGenerateCode : null,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE2E8F0), disabledBackgroundColor: Colors.white10, shape: const RoundedRectangleBorder()),
                    child: const Text("INITIALIZE TRANSMISSION", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  ),
                ),
              ],
            ),
          ),
          if (_isGenerating || _isProcessingFiles)
            BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1.5))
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