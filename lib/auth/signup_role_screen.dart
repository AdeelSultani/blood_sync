import 'package:blood_sync/core/constants/app_colors.dart';
import 'package:flutter/material.dart';


class SignupRoleScreen extends StatelessWidget {
  const SignupRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,

      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,

        centerTitle: true,

        title: const Text(
          "Create Account",
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.06,
            vertical: size.height * 0.03,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                "Join Blood Sync",

                style: TextStyle(
                  fontSize: size.width * 0.065,

                  fontWeight: FontWeight.bold,

                  color: AppColors.black,
                ),
              ),

              SizedBox(height: size.height * 0.01),

              Text(
                "Select your account type",

                style: TextStyle(
                  fontSize: size.width * 0.04,

                  color: AppColors.grey,
                ),
              ),

              SizedBox(height: size.height * 0.04),

              Expanded(
                child: Column(
                  children: [
                    _roleCard(
                      context,

                      title: "Donor",

                      subtitle: "Donate blood and save lives",

                      icon: Icons.bloodtype,

                      color: AppColors.donorPrimary,

                      bgColor: AppColors.donorBackground,

                      onTap: () {
                        Navigator.pushNamed(context, "/signupDonor");
                      },
                    ),

                    SizedBox(height: size.height * 0.025),

                    _roleCard(
                      context,

                      title: "Patient",

                      subtitle: "Request blood when needed",

                      icon: Icons.person,

                      color: AppColors.patientPrimary,

                      bgColor: AppColors.patientBackground,

                      onTap: () {
                        Navigator.pushNamed(context, "/signupPatient");
                      },
                    ),

                    SizedBox(height: size.height * 0.025),

                    _roleCard(
                      context,

                      title: "Hospital",

                      subtitle: "Manage blood requests",

                      icon: Icons.local_hospital,

                      color: AppColors.hospitalPrimary,

                      bgColor: AppColors.hospitalBackground,

                      onTap: () {
                        Navigator.pushNamed(context, "/signupHospital");
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(
    BuildContext context, {

    required String title,

    required String subtitle,

    required IconData icon,

    required Color color,

    required Color bgColor,

    required VoidCallback onTap,
  }) {
    final width = MediaQuery.of(context).size.width;

    return InkWell(
      borderRadius: BorderRadius.circular(20),

      onTap: onTap,

      child: Container(
        width: double.infinity,

        padding: EdgeInsets.all(width * 0.05),

        decoration: BoxDecoration(
          color: bgColor,

          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),

              blurRadius: 10,

              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              height: width * 0.16,

              width: width * 0.16,

              decoration: BoxDecoration(color: color, shape: BoxShape.circle),

              child: Icon(icon, color: AppColors.white, size: width * 0.08),
            ),

            SizedBox(width: width * 0.05),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: TextStyle(
                      fontSize: width * 0.05,

                      fontWeight: FontWeight.bold,

                      color: color,
                    ),
                  ),

                  SizedBox(height: width * 0.015),

                  Text(
                    subtitle,

                    style: TextStyle(
                      fontSize: width * 0.035,

                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),

            Icon(Icons.arrow_forward_ios, color: color, size: width * 0.05),
          ],
        ),
      ),
    );
  }
}
