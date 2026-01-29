import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';

class IndustrialPopup extends StatelessWidget {
  final String title, message;
  final bool isError;
  final VoidCallback onDismiss;

  const IndustrialPopup({
    super.key,
    required this.title,
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    Timer(const Duration(milliseconds: 3500), onDismiss);
    return Positioned(
      top: 60, left: 20, right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: const Color(0xFF111111),
              border: Border.all(color: isError ? Colors.redAccent : const Color(0xFFE2E8F0), width: 1.5),
              boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 20, offset: Offset(0, 10))]
          ),
          child: Row(
            children: [
              Icon(isError ? Icons.gpp_maybe_outlined : Icons.verified_outlined,
                  color: isError ? Colors.redAccent : const Color(0xFFE2E8F0)),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)),
                    Text(message, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IndustrialLoader extends StatelessWidget {
  final String message;
  const IndustrialLoader({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
      child: Container(
        color: Colors.black.withValues(alpha: 0.85),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1.5)),
              const SizedBox(height: 35),
              Text(message, style: const TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 5, fontWeight: FontWeight.w300)),
            ],
          ),
        ),
      ),
    );
  }
}