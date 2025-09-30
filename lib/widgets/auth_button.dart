import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AuthElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double width;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isEnabled;

  const AuthElevatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 300,
    this.backgroundColor,
    this.textColor,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled
              ? (backgroundColor ?? Colors.black)
              : Colors.grey.shade300,
          foregroundColor: isEnabled
              ? (textColor ?? Colors.white)
              : Colors.grey.shade600,
          elevation: isEnabled ? 8 : 0,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.montserrat(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// Alternative: Sadece mevcut widget'ınıza isEnabled parametresi eklemek isterseniz:
/*
class AuthElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // null yapabilir hale getirin
  final double width;

  const AuthElevatedButton({
    super.key,
    required this.text,
    required this.onPressed, // Artık null olabilir
    this.width = 300,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: onPressed != null ? Colors.black : Colors.grey.shade300,
          foregroundColor: onPressed != null ? Colors.white : Colors.grey.shade600,
          elevation: onPressed != null ? 8 : 0,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
*/
