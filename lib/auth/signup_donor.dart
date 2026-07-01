import 'package:blood_sync/core/widgets/custom_button.dart';
import 'package:blood_sync/core/widgets/custom_dropdown_field.dart';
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

class SignupDonor extends StatefulWidget {
  const SignupDonor({super.key});

  @override
  State<SignupDonor> createState() => _SignupDonorState();
}

class _SignupDonorState extends State<SignupDonor> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? _selectedBloodGroup;
  DateTime? _lastDonationDate;
  String? _selectedAddress;
  LatLng? _selectedLocation;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;

  final List<String> _bloodGroups = [
    "A+",
    "A-",
    "B+",
    "B-",
    "AB+",
    "AB-",
    "O+",
    "O-",
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    if (value.trim().length < 3) return "Name must be at least 3 characters";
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

  Future<void> _pickLastDonationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 90)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _lastDonationDate = picked);
    }
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select your blood group")),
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
      await authProvider.signupDonor(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        lastDonationDate: _lastDonationDate,
        address: _selectedAddress,
        location: _selectedLocation,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Donor account created successfully!"),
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
      backgroundColor: AppColors.donorBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.donorBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.donorPrimary),
        title: Text(
          "Donor Sign Up",
          style: TextStyle(
            color: AppColors.donorPrimary,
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
                  icon: Icons.bloodtype_outlined,
                  title: "Become a Lifesaver",
                  subtitle: "Register as a donor and help save lives",
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                ),
                SizedBox(height: 28.h),

                CustomTextField(
                  controller: _nameController,
                  label: "Full Name",
                  hint: "Enter your full name",
                  icon: Icons.person_outline,
                  validator: _validateName,
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _emailController,
                  label: "Email",
                  hint: "Enter your email",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _phoneController,
                  label: "Phone Number",
                  hint: "03XXXXXXXXX",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                ),
                SizedBox(height: 16.h),

                CustomDropdownField(
                  label: "Blood Group",
                  value: _selectedBloodGroup,
                  items: _bloodGroups,
                  icon: Icons.bloodtype_outlined,
                  onChanged: (val) => setState(() => _selectedBloodGroup = val),
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                ),
                SizedBox(height: 16.h),

                // ---------- Last Donation Date (optional) ----------
                Padding(
                  padding: EdgeInsets.only(bottom: 6.h, right: 150.w),
                  child: Text(
                    "Last Donation Date (Optional)",
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
                InkWell(
                  onTap: _pickLastDonationDate,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.donorSecondary),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.donorPrimary,
                          size: 20.sp,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          _lastDonationDate == null
                              ? "Select date (skip if never donated)"
                              : "${_lastDonationDate!.day}/${_lastDonationDate!.month}/${_lastDonationDate!.year}",
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            color: _lastDonationDate == null
                                ? AppColors.grey
                                : AppColors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // ---------- Location (Google Maps) ----------
                // Koi change nahi widget tree me — LocationPickerField same hi call hota hai:
                LocationPickerField(
                  label: "Hospital Location",
                  isRequired: true, // hospital ke liye required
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
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.grey,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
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
                  primaryColor: AppColors.donorPrimary,
                  secondaryColor: AppColors.donorSecondary,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                Row(
                  children: [
                    SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: Checkbox(
                        value: _agreedToTerms,
                        activeColor: AppColors.donorPrimary,
                        onChanged: (val) =>
                            setState(() => _agreedToTerms = val ?? false),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "I agree to the Terms & Privacy Policy",
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),

                CustomButton(
                  label: AppStrings.signup,
                  isLoading: authProvider.loading,
                  backgroundColor: AppColors.donorPrimary,
                  onPressed: _handleSignup,
                ),
                SizedBox(height: 20.h),

                Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/LoginScreen'),
                    child: Text(
                      "Already have an account? Login",
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        color: AppColors.donorPrimary,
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
