// Theme 1 ======================================================================================================================

// import 'package:flutter/material.dart';
// import 'screens/home_screen.dart';
//
// void main() {
//   runApp(const SecureFileTransferApp());
// }
//
// class SecureFileTransferApp extends StatelessWidget {
//   const SecureFileTransferApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Secure File Transfer',
//       theme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: Colors.black, // OLED Black
//         primaryColor: const Color(0xFF00C8FF), // Cyan Accent
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         colorScheme: const ColorScheme.dark(
//           primary: Color(0xFF00C8FF),
//           surface: Color(0xFF101A2D),
//         ),
//       ),
//       home: const HomeScreen(),
//     );
//   }
// }

// Theme 2 ======================================================================================================================

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SecureFileTransferApp());
}

class SecureFileTransferApp extends StatelessWidget {
  const SecureFileTransferApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Secure File Transfer',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        primaryColor: const Color(0xFFE2E8F0),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE2E8F0),
          surface: Color(0xFF111111),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}