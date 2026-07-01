import 'package:blood_sync/core/widgets/custom_button.dart';
import 'package:blood_sync/core/widgets/custom_header.dart';
import 'package:blood_sync/core/widgets/custom_text_field.dart';
import 'package:blood_sync/core/widgets/location_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';


class SignupHospital extends StatefulWidget {
  const SignupHospital({super.key});

  @override
  State<SignupHospital> createState() => _SignupHospitalState();
}

class _SignupHospitalState extends State<SignupHospital> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _hospitalNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _registrationNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _selectedAddress;
  LatLng? _selectedLocation;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _hospitalNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _registrationNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateHospitalName(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    if (value.trim().length < 3) return "Hospital name must be at least 3 characters";
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return "Enter a valid email";
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    if (value.trim().length < 10) return "Enter a valid phone number";
    return null;
  }

  String? _validateRegistrationNumber(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    if (value != _passwordController.text) return "Passwords do not match";
    return null;
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please pick your hospital location on the map")),
      );
      return;
    }

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please agree to Terms & Privacy Policy")),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.signupHospital(
        hospitalName: _hospitalNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        registrationNumber: _registrationNumberController.text.trim(),
        address: _selectedAddress,
        location: _selectedLocation,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Hospital account created successfully!"),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      
      backgroundColor: AppColors.hospitalBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: AppColors.hospitalBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.hospitalPrimary),
        title: Text(
          "Hospital Sign Up",
          style: TextStyle(
            color: AppColors.hospitalPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CustomHeader(
                  icon: Icons.local_hospital_outlined,
                  title: "Register Your Hospital",
                  subtitle: "Connect with donors during emergencies",
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                ),
                SizedBox(height: 28.h),

                CustomTextField(
                  controller: _hospitalNameController,
                  label: "Hospital Name",
                  hint: "Enter hospital name",
                  icon: Icons.local_hospital_outlined,
                  validator: _validateHospitalName,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _emailController,
                  label: "Official Email",
                  hint: "Enter hospital email",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _phoneController,
                  label: "Phone Number",
                  hint: "03XXXXXXXXX",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _registrationNumberController,
                  label: "Registration Number",
                  hint: "Hospital's official registration no.",
                  icon: Icons.badge_outlined,
                  validator: _validateRegistrationNumber,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                ),
                SizedBox(height: 16.h),

                // ---------- Location (Google Maps) — hospital ke liye required ----------
               // Koi change nahi widget tree me — LocationPickerField same hi call hota hai:
LocationPickerField(
  label: "Hospital Location",
  isRequired: true,   // hospital ke liye required
  primaryColor: AppColors.hospitalPrimary,
  secondaryColor: AppColors.hospitalSecondary,
  onLocationPicked: (address, point) {
    setState(() {
      _selectedAddress = address;
      _selectedLocation = point;
    });
  },
),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _passwordController,
                  label: "Password",
                  hint: "Enter password",
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  validator: _validatePassword,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _confirmPasswordController,
                  label: "Confirm Password",
                  hint: "Re-enter password",
                  icon: Icons.lock_outline,
                  obscureText: _obscureConfirmPassword,
                  validator: _validateConfirmPassword,
                  primaryColor: AppColors.hospitalPrimary,
                  secondaryColor: AppColors.hospitalSecondary,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                SizedBox(height: 8.h),

                Text(
                  "Note: Your account will be reviewed and verified by admin before you can post requests.",
                  style: TextStyle(fontSize: 11.5.sp, color: AppColors.grey, fontStyle: FontStyle.italic),
                ),
                SizedBox(height: 16.h),

                Row(
                  children: [
                    SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: Checkbox(
                        value: _agreedToTerms,
                        activeColor: AppColors.hospitalPrimary,
                        onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "I agree to the Terms & Privacy Policy",
                        style: TextStyle(fontSize: 12.5.sp, color: AppColors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),

                CustomButton(
                  label: AppStrings.signup,
                  isLoading: authProvider.loading,
                  backgroundColor: AppColors.hospitalPrimary,
                  onPressed: _handleSignup,
                ),
                SizedBox(height: 20.h),

                Center(
                  child: TextButton(
                    onPressed: () =>Navigator.pushReplacementNamed(context,'/LoginScreen'),
                    child: Text(
                      "Already have an account? Login",
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        color: AppColors.hospitalPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}