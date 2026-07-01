import 'package:blood_sync/core/constants/app_strings.dart';
import 'package:blood_sync/core/widgets/custom_button.dart';
import 'package:blood_sync/core/widgets/custom_dropdown_field.dart';
import 'package:blood_sync/core/widgets/custom_header.dart';
import 'package:blood_sync/core/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  String selectedRole = "Donor";

  bool obscurePassword = true;

  final roles = ["Donor", "Patient", "Hospital"];

  @override
  void dispose() {
    emailController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),

          child: Column(
            children: [
              const CustomHeader(
                icon: Icons.bloodtype,

                title: "Welcome Back",

                subtitle: "Login to continue saving lives",
              ),

              SizedBox(height: 32.h),

              CustomTextField(
                controller: emailController,

                label: "Email",

                hint: "Enter your email",

                icon: Icons.email_outlined,

                keyboardType: TextInputType.emailAddress,
              ),

              SizedBox(height: 16.h),

              CustomTextField(
                controller: passwordController,

                label: "Password",

                hint: "Enter your password",

                icon: Icons.lock_outline,

                obscureText: obscurePassword,

                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,

                    color: AppColors.grey,
                  ),

                  onPressed: () =>
                      setState(() => obscurePassword = !obscurePassword),
                ),
              ),

              SizedBox(height: 16.h),

              CustomDropdownField(
                label: "Select Role",

                value: selectedRole,

                items: roles,

                icon: Icons.person_outline,

                onChanged: (value) => setState(() => selectedRole = value!),
              ),

              SizedBox(height: 32.h),

              CustomButton(
                label: AppStrings.login,
                isLoading: authProvider.loading,
                onPressed: () async {
                  if (emailController.text.isEmpty ||
                      passwordController.text.isEmpty) {
                    showMessage("Please enter email and password");
                    return;
                  }

                  try {
                    await authProvider.login(
                      emailController.text.trim(),
                      passwordController.text.trim(),
                      selectedRole,
                    );
                    showMessage("Login Successful");
                    Navigator.pushReplacementNamed(context, "/Patientdashboard");
                  } catch (e) {
                    showMessage(e.toString());
                  }
                },
              ),

              SizedBox(height: 25.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Text(
                    "Don't have an account?",

                    style: TextStyle(color: AppColors.grey, fontSize: 14.sp),
                  ),

                  SizedBox(width: 5.w),

                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, "/signupRole");
                    },

                    child: Text(
                      "Sign Up",

                      style: TextStyle(
                        color: AppColors.primaryRed,

                        fontSize: 14.sp,

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
