import 'package:blood_sync/core/widgets/location_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../constants/app_colors.dart';


class LocationPickerField extends StatefulWidget {
  final String label;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isRequired;
  final void Function(String address, LatLng point) onLocationPicked;

  const LocationPickerField({
    super.key,
    required this.label,
    required this.onLocationPicked,
    this.primaryColor = AppColors.primaryRed,
    this.secondaryColor = AppColors.lightGrey,
    this.isRequired = false,
  });

  @override
  State<LocationPickerField> createState() => _LocationPickerFieldState();
}

class _LocationPickerFieldState extends State<LocationPickerField> {
  final TextEditingController _addressController = TextEditingController();

  bool _isLoading = false;       
  bool _isVerified = false;      
  String? _errorMessage;        

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _verifyAddress() async {
    final String address = _addressController.text.trim();

    if (address.isEmpty) {
      setState(() => _errorMessage = "Please enter an address first");
      return;
    }

    setState(() {
      _isLoading = true;
      _isVerified = false;
      _errorMessage = null;
    });

    final LatLng? point = await LocationHelper.getPointFromAddress(address);

    if (!mounted) return;

    if (point == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = "Address not found. Try a more specific address.";
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _isVerified = true;
    });

  
    widget.onLocationPicked(address, point);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: EdgeInsets.only(bottom: 6.h),
          child: Row(
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
              if (widget.isRequired)
                Text(
                  " *",
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),

       
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _addressController,
                style: TextStyle(fontSize: 14.sp),
                onChanged: (_) {
               
                  if (_isVerified) {
                    setState(() {
                      _isVerified = false;
                      _errorMessage = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: "e.g. Shifa Hospital, F-8, Islamabad",
                  hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.grey),
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: widget.primaryColor,
                    size: 20.sp,
                  ),
                 
                  suffixIcon: _isVerified
                      ? Icon(Icons.check_circle, color: AppColors.success, size: 20.sp)
                      : null,
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: widget.secondaryColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: _isVerified ? AppColors.success : widget.secondaryColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: widget.primaryColor, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(color: AppColors.error),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            SizedBox(
              height: 50.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isVerified ? AppColors.success : widget.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                ),
                onPressed: _isLoading ? null : _verifyAddress,
                child: _isLoading
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        _isVerified ? Icons.check : Icons.search,
                        color: AppColors.white,
                        size: 20.sp,
                      ),
              ),
            ),
          ],
        ),

        // Error message
        if (_errorMessage != null) ...[
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.error_outline, color: AppColors.error, size: 14.sp),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  _errorMessage!,
                  style: TextStyle(fontSize: 11.5.sp, color: AppColors.error),
                ),
              ),
            ],
          ),
        ],

    
        if (_isVerified) ...[
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppColors.success, size: 14.sp),
              SizedBox(width: 4.w),
              Text(
                "Location verified successfully",
                style: TextStyle(fontSize: 11.5.sp, color: AppColors.success),
              ),
            ],
          ),
        ],

     
        if (!_isVerified && _errorMessage == null) ...[
          SizedBox(height: 6.h),
          Text(
            "Type full address then tap 🔍 to verify",
            style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
          ),
        ],
      ],
    );
  }
}