import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';

class CodeDisplay extends StatelessWidget {
  final String code;
  final bool bordered;
  final double fontSize;

  const CodeDisplay({
    super.key,
    required this.code,
    this.bordered = true,
    this.fontSize = 36,
  });

  List<String> get _parts => code.toUpperCase().split(RegExp(r'[-·\s]+'));

  @override
  Widget build(BuildContext context) {
    final parts = _parts;
    return Container(
      padding: bordered ? const EdgeInsets.symmetric(horizontal: 24, vertical: 28) : EdgeInsets.zero,
      decoration: bordered
          ? BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 1.5),
              borderRadius: BorderRadius.circular(16),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (parts.length >= 2) ...[
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: parts[0],
                    style: GoogleFonts.spaceMono(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                      letterSpacing: 2,
                    ),
                  ),
                  TextSpan(
                    text: '  ·',
                    style: GoogleFonts.spaceMono(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              parts[1],
              style: GoogleFonts.spaceMono(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
                letterSpacing: 2,
              ),
            ),
          ] else
            Text(
              code.toUpperCase(),
              style: GoogleFonts.spaceMono(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
                letterSpacing: 2,
              ),
            ),
          if (bordered) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Code copied'),
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy_outlined, size: 14, color: AppColors.textSecondary),
                  SizedBox(width: 4),
                  Text(
                    'Tap to copy',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
