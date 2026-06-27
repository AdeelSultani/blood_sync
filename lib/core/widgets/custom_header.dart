import 'package:blood_sync/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class CustomHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color primaryColor;
  final Color secondaryColor;

  const CustomHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.primaryColor = AppColors.primaryRed,
    this.secondaryColor = AppColors.lightGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 90.r,
          height: 90.r,
          decoration: BoxDecoration(color: secondaryColor, shape: BoxShape.circle),
          child: Icon(icon, color: primaryColor, size: 40.r),
        ),
        SizedBox(height: 16.h),
        Text(
          title,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.black),
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
        ),
      ],
    );
  }
}