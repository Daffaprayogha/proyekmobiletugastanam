import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StudyPlanAvatar extends StatelessWidget {
  const StudyPlanAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 20,
    this.onTap,
  });

  final String name;
  final String? photoUrl;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : 'S';

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.lightGreen,
      backgroundImage:
          (photoUrl != null && photoUrl!.isNotEmpty) ? NetworkImage(photoUrl!) : null,
      child: (photoUrl == null || photoUrl!.isEmpty)
          ? Text(
              initials,
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.8,
              ),
            )
          : null,
    );

    if (onTap == null) return avatar;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius + 4),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primaryGreen.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: avatar,
      ),
    );
  }
}
