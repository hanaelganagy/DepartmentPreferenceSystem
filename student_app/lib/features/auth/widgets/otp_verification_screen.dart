import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/cubit/auth_cubit.dart';
import 'package:student_app/features/auth/cubit/auth_state.dart';
import 'package:student_app/features/college_selection/models/college_model.dart';
import 'package:student_app/features/academic_profile/academic_profile_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final CollegeModel college;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    required this.college,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController otpController = TextEditingController();

  bool isOtpValid = false;

  void validateOtp(String value) {
    setState(() {
      isOtpValid = value.length == 6;
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          // Handle Success and Error
          listener: (context, state) {
            // OTP Verification Success
            if (state is VerifyOtpSuccess) {
              if (ModalRoute.of(context)?.isCurrent != true) {
                return;
              }

              ScaffoldMessenger.of(context).hideCurrentSnackBar();

              final student = state.response.student;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => AcademicProfileScreen(student: student),
                ),
                (route) => false,
              );
            }

            // OTP Verification Error
            if (state is VerifyOtpError) {
              if (ModalRoute.of(context)?.isCurrent != true) {
                return;
              }

              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            }
          },

          // Update UI
          builder: (context, state) {
            final isLoading = state is VerifyOtpLoading;

            return PopScope(
              canPop: !isLoading,

              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    TextButton.icon(
                      onPressed: isLoading
                          ? null
                          : () => Navigator.pop(context),

                      icon: const Icon(Icons.arrow_back, size: 18),

                      label: const Text('Back to sign in'),

                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Verification Icon
                    Container(
                      width: 64,
                      height: 64,

                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEF9),
                        borderRadius: BorderRadius.circular(16),

                        border: Border.all(color: const Color(0xFFDCE2ED)),
                      ),

                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // College Name
                    Text(
                      widget.college.name.toUpperCase(),

                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Title
                    const Text(
                      'Enter your college OTP',

                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Description
                    const Text(
                      'Enter the 6-digit verification code '
                      'provided by your college to continue '
                      'to your academic profile.',

                      style: TextStyle(
                        color: Color(0xFF778398),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // University Email Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFDCE2ED)),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'University email',

                            style: TextStyle(
                              color: Color(0xFF778398),
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            widget.email,

                            style: const TextStyle(
                              color: Color(0xFF20365D),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 8),

                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.pop(context),

                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft,
                            ),

                            child: const Text('Change email'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // OTP Label
                    const Text(
                      'College OTP code',

                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // OTP Field
                    TextField(
                      controller: otpController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      textAlign: TextAlign.center,

                      autofillHints: const [AutofillHints.oneTimeCode],

                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],

                      onChanged: validateOtp,

                      style: const TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 8,
                      ),

                      decoration: InputDecoration(
                        hintText: '000000',

                        hintStyle: const TextStyle(
                          color: Color(0xFF778398),
                          fontSize: 26,
                          letterSpacing: 8,
                        ),

                        filled: true,
                        fillColor: AppColors.white,

                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),

                          borderSide: const BorderSide(
                            color: Color(0xFFDCE2ED),
                          ),
                        ),

                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),

                          borderSide: const BorderSide(
                            color: Color(0xFFDCE2ED),
                          ),
                        ),

                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),

                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Verify Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,

                      child: ElevatedButton(
                        onPressed: isOtpValid && !isLoading
                            ? () {
                                FocusScope.of(context).unfocus();

                                context.read<AuthCubit>().verifyOtp(
                                  email: widget.email,
                                  otpCode: otpController.text.trim(),
                                );
                              }
                            : null,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,

                          disabledBackgroundColor: isLoading
                              ? AppColors.primary
                              : const Color(0xFFDFE4ED),

                          disabledForegroundColor: isLoading
                              ? AppColors.white
                              : const Color(0xFF667085),

                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: isLoading
                            ? const SizedBox(
                                width: 23,
                                height: 23,

                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,

                                children: [
                                  Text(
                                    'Verify & continue',

                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  SizedBox(width: 12),

                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Information Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFEACD90)),
                      ),

                      child: const Text(
                        'Check your university email for the '
                        'verification code. Do not share your '
                        'OTP with anyone.',

                        style: TextStyle(
                          color: Color(0xFFA66D12),
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
