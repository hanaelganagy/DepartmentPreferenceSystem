import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/networking/apiservice.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/cubit/auth_cubit.dart';
import 'package:student_app/features/auth/repository/auth_repository.dart';
import 'package:student_app/features/auth/widgets/sign_in_screen.dart';
import 'package:student_app/features/college_selection/college_card.dart';
import 'cubit/college_cubit.dart';
import 'cubit/college_state.dart';
import 'models/college_model.dart';

class CollegeSelectionScreen extends StatefulWidget {
  const CollegeSelectionScreen({super.key});

  @override
  State<CollegeSelectionScreen> createState() => _CollegeSelectionScreenState();
}

class _CollegeSelectionScreenState extends State<CollegeSelectionScreen> {
  int? selectedCollegeId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // App Bar
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        centerTitle: false,
        title: Image.asset(
          'assets/images/DeptPick Education Logo.png',
          height: 65,
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDCE2ED)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: null,
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: BlocBuilder<CollegeCubit, CollegeState>(
          builder: (context, state) {
            // Loading State
            if (state is CollegeLoading || state is CollegeInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            // Error State
            if (state is CollegeError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Colors.red,
                      ),

                      const SizedBox(height: 16),

                      Text(state.message, textAlign: TextAlign.center),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: () {
                          context.read<CollegeCubit>().getColleges();
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Success State
            if (state is CollegeSuccess) {
              final colleges = state.colleges;

              CollegeModel? selectedCollege;

              for (final college in colleges) {
                if (college.id == selectedCollegeId) {
                  selectedCollege = college;
                  break;
                }
              }

              final canContinue = selectedCollege?.isActive ?? false;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                      label: const Text(
                        'Back',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    ),

                    const SizedBox(height: 12),

                    // Start Here Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEF9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'START HERE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Title
                    const Text(
                      'Choose your college',
                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Description
                    const Text(
                      'Select your college to begin the correct registration pathway.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),

                    const SizedBox(height: 24),

                    // Colleges List
                    Expanded(
                      child: colleges.isEmpty
                          ? const Center(child: Text('No colleges available.'))
                          : ListView.separated(
                              itemCount: colleges.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final college = colleges[index];

                                return CollegeCard(
                                  name: college.name,

                                  description: college.isActive
                                      ? 'Available for registration'
                                      : 'Coming soon',

                                  icon: college.isActive
                                      ? Icons.school_outlined
                                      : Icons.lock_outline,

                                  isSelected: selectedCollegeId == college.id,

                                  onTap: () {
                                    setState(() {
                                      selectedCollegeId = college.id;
                                    });
                                  },
                                );
                              },
                            ),
                    ),

                    // Warning Message
                    if (selectedCollege != null &&
                        !selectedCollege.isActive) ...[
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEACD90)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFA66D12),
                            ),

                            SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                'This college is currently unavailable for registration.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFA66D12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: canContinue
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BlocProvider(
                                      create: (context) => AuthCubit(
                                        AuthRepository(ApiService()),
                                      ),
                                      child: SignInScreen(
                                        college: selectedCollege!,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            : null,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: const Color(0xFFAFB5C2),
                          disabledForegroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              selectedCollege != null && !canContinue
                                  ? 'Pathway coming soon'
                                  : 'Continue to sign in',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(width: 10),

                            const Icon(Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
