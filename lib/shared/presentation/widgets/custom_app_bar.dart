import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';

/// Custom elegant AppBar with gradient and modern design
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBackButton = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.deepTeal,
            Color.fromARGB(255, 11, 53, 57),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepTeal.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main AppBar with title row
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(top: 48), // Space for logo
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: showBackButton
                    ? (leading ??
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                          onPressed:
                              onBackPressed ?? () => Navigator.pop(context),
                          color: AppColors.softMint,
                        ))
                    : leading,
                title: Row(
                  children: [
                    // Accent line
                    Container(
                      width: 4,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.rubik(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: actions
                    ?.map((action) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: action,
                        ))
                    .toList(),
                toolbarHeight: 82,
              ),
            ),
          ),
          // Logo row - independently centered at the top
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.softMint.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/Nordra_logo_mint.png',
                      height: 32,
                      width: 32,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Nordra',
                      style: GoogleFonts.rubik(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.softMint,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(130);
}
