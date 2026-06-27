import 'package:blood_sync/core/widgets/custom_button.dart';
import 'package:blood_sync/core/widgets/custom_dropdown_field.dart';
import 'package:blood_sync/core/widgets/custom_header.dart';
import 'package:blood_sync/core/widgets/custom_text_field.dart';
import 'package:blood_sync/providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';


class SignupPatient extends StatefulWidget {
  const SignupPatient({super.key});

  @override
  State<SignupPatient> createState() => _SignupPatientState();
}

class _SignupPatientState extends State<SignupPatient> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _medicalConditionController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _selectedAddress;
GeoPoint? _selectedLocation;
  String? _selectedBloodGroup;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _isLoading = false;

  final List<String> _bloodGroups = [
    "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-", "Not Sure"
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _medicalConditionController.dispose();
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

  Future<void> _handleSignup() async {
  if (!_formKey.currentState!.validate()) return;

  if (!_agreedToTerms) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please agree to Terms & Privacy Policy")),
    );
    return;
  }

  final authProvider = context.read<AuthProvider>();

  try {
    await authProvider.signupPatient(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      medicalCondition: _medicalConditionController.text.trim(),
      address: _selectedAddress,
      location: _selectedLocation,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Account created successfully!"),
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
      backgroundColor: AppColors.patientBackground,
      appBar: AppBar(
        backgroundColor: AppColors.patientBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.patientPrimary),
        title: Text(
          "Patient Sign Up",
          style: TextStyle(
            color: AppColors.patientPrimary,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomHeader(
                  icon: Icons.personal_injury_outlined,
                  title: "Create Patient Account",
                  subtitle: "Get connected with eligible donors fast",
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 28.h),

                CustomTextField(
                  controller: _nameController,
                  label: "Full Name",
                  hint: "Enter your full name",
                  icon: Icons.person_outline,
                  validator: _validateName,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _emailController,
                  label: "Email",
                  hint: "Enter your email",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _phoneController,
                  label: "Phone Number",
                  hint: "03XXXXXXXXX",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 16.h),

                CustomDropdownField(
                  label: "Blood Group (Optional)",
                  value: _selectedBloodGroup,
                  items: _bloodGroups,
                  icon: Icons.bloodtype_outlined,
                  onChanged: (val) => setState(() => _selectedBloodGroup = val),
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _medicalConditionController,
                  label: "Medical Condition (Optional)",
                  hint: "e.g. Thalassemia, Surgery",
                  icon: Icons.medical_information_outlined,
                  maxLines: 2,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _addressController,
                  label: "Address (Optional)",
                  hint: "Enter your address",
                  icon: Icons.location_on_outlined,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.my_location, color: AppColors.patientPrimary),
                    onPressed: () {
                      // TODO: Open Google Maps picker (map_screen.dart) once built
                    },
                  ),
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  controller: _passwordController,
                  label: "Password",
                  hint: "Enter password",
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  validator: _validatePassword,
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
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
                  primaryColor: AppColors.patientPrimary,
                  secondaryColor: AppColors.patientSecondary,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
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
                        activeColor: AppColors.patientPrimary,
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
                  isLoading: _isLoading,
                  backgroundColor: AppColors.patientPrimary,
                  onPressed: _handleSignup,
                ),
                SizedBox(height: 20.h),

                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Already have an account? Login",
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        color: AppColors.patientPrimary,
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