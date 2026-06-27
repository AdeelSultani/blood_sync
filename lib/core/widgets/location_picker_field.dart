import 'package:blood_sync/core/constants/app_colors.dart';
import 'package:blood_sync/core/widgets/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



class LocationPickerField extends StatelessWidget {
  final String label;
  final String? selectedAddress;
  final Color primaryColor;
  final Color secondaryColor;
  final void Function(String address, GeoPoint point) onLocationPicked;

  const LocationPickerField({
    super.key,
    required this.label,
    required this.selectedAddress,
    required this.onLocationPicked,
    this.primaryColor = AppColors.primaryRed,
    this.secondaryColor = AppColors.lightGrey,
  });

  Future<void> _openMapPicker(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => MapPickerScreen(primaryColor: primaryColor)),
    );

    if (result != null) {
      final address = result['address'] as String;
      final point = GeoPoint(result['lat'] as double, result['lng'] as double);
      onLocationPicked(address, point);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 6.h),
          child: Text(
            label,
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600, color: AppColors.black),
          ),
        ),
        InkWell(
          onTap: () => _openMapPicker(context),
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: secondaryColor),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, color: primaryColor, size: 20.sp),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    selectedAddress ?? "Tap to pick location on map",
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      color: selectedAddress == null ? AppColors.grey : AppColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.map_outlined, color: primaryColor, size: 20.sp),
              ],
            ),
          ),
        ),
      ],
    );
  }
}