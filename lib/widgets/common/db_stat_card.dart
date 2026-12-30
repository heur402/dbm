import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';

class DbStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? caption;
  final IconData icon;
  final Color accentColor;
  final Color lightColor;

  const DbStatCard({
    super.key,
    required this.title,
    required this.value,
    this.caption,
    required this.icon,
    required this.accentColor,
    required this.lightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(title,
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: lightColor, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 16, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(caption!, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}
