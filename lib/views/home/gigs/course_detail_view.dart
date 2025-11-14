// views/home/gigs/course_detail_view.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smac/models/course_model.dart';
import 'package:smac/utils/app_colors.dart';
import 'package:smac/utils/responsive_extension.dart';
import 'package:smac/utils/dialog_helper.dart'; // Add this import
import 'package:cached_network_image/cached_network_image.dart';

class CourseDetailView extends StatelessWidget {
  final CourseModel course;

  const CourseDetailView({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor(context),
      body: CustomScrollView(
        slivers: [
          // App Bar with Course Image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.surfaceColor(context),
            foregroundColor: AppColors.textPrimary(context),
            actions: [
              IconButton(
                onPressed: () {
                  DialogHelper.showInfo(
                    context: context,
                    title: 'Share Course',
                    message: 'Share functionality will be available soon!',
                    buttonText: 'OK',
                  );
                },
                icon: const Icon(Icons.share),
              ),
              IconButton(
                onPressed: () {
                  DialogHelper.showInfo(
                    context: context,
                    title: 'Save Course',
                    message: 'Course saved to your wishlist!',
                    buttonText: 'Great!',
                  );
                },
                icon: const Icon(Icons.bookmark_border),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: course.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 40,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),
          ),

          // Course Details
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Mode Tags
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          course.categoryName,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      12.wBox,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: course.mode.toLowerCase() == 'online'
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          course.mode.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: course.mode.toLowerCase() == 'online'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (course.isFeatured) ...[
                        12.wBox,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                              4.wBox,
                              Text(
                                'FEATURED',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.amber[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Course Title
                  20.hBox,
                  Text(
                    course.title,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                      height: 1.3,
                    ),
                  ),

                  // Course Price
                  16.hBox,
                  Row(
                    children: [
                      Text(
                        course.formattedPrice,
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      12.wBox,
                      GestureDetector(
                        onTap: () {
                          DialogHelper.showInfo(
                            context: context,
                            title: 'Pricing Info',
                            message:
                                'This is a one-time payment for lifetime access to the course content.',
                            buttonText: 'Got it',
                          );
                        },
                        child: Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),

                  // Instructor Info
                  24.hBox,
                  GestureDetector(
                    onTap: () {
                      DialogHelper.showCustom(
                        context: context,
                        title: 'Instructor Profile',
                        body: _buildInstructorProfile(context),
                        buttonText: 'Close',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceColor(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.borderColor(context),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: CachedNetworkImage(
                              imageUrl: course.authorProfilePic,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[300],
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Icon(
                                  Icons.person,
                                  size: 30,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ),
                          ),
                          16.wBox,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Instructor',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                4.hBox,
                                Text(
                                  course.authorName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary(context),
                                  ),
                                ),
                                4.hBox,
                                Text(
                                  course.authorEmail,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.verified,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          8.wBox,
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Course Details
                  24.hBox,
                  Text(
                    'Course Details',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  16.hBox,
                  _buildDetailCard(
                    context,
                    icon: Icons.access_time,
                    title: 'Duration',
                    value: course.courseDuration,
                    onTap: () {
                      DialogHelper.showInfo(
                        context: context,
                        title: 'Course Duration',
                        message:
                            'The total duration of this course is ${course.courseDuration}. This includes all lectures, assignments, and practical sessions.',
                        buttonText: 'OK',
                      );
                    },
                  ),
                  12.hBox,
                  _buildDetailCard(
                    context,
                    icon: Icons.schedule,
                    title: 'Class Duration',
                    value: course.classDuration,
                    onTap: () {
                      DialogHelper.showInfo(
                        context: context,
                        title: 'Class Duration',
                        message:
                            'Each class session will be ${course.classDuration} long.',
                        buttonText: 'OK',
                      );
                    },
                  ),
                  12.hBox,
                  _buildDetailCard(
                    context,
                    icon: Icons.calendar_today,
                    title: 'Class Days',
                    value: course.classDays.join(', '),
                    onTap: () {
                      DialogHelper.showInfo(
                        context: context,
                        title: 'Class Schedule',
                        message:
                            'Classes will be held on: ${course.classDays.join(', ')}',
                        buttonText: 'OK',
                      );
                    },
                  ),
                  12.hBox,
                  _buildDetailCard(
                    context,
                    icon: Icons.location_on,
                    title: 'Mode',
                    value: course.mode,
                    onTap: () {
                      DialogHelper.showInfo(
                        context: context,
                        title: 'Course Mode',
                        message: course.mode.toLowerCase() == 'online'
                            ? 'This is an online course. You can attend from anywhere with an internet connection.'
                            : 'This is an onsite course. You need to attend classes at our physical location.',
                        buttonText: 'OK',
                      );
                    },
                  ),

                  // Description
                  24.hBox,
                  Text(
                    'Description',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  12.hBox,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor(context),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      course.description.isNotEmpty
                          ? course.description
                          : 'No description available for this course.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textPrimary(context),
                        height: 1.6,
                      ),
                    ),
                  ),

                  // Sub Categories
                  if (course.subCategories.isNotEmpty) ...[
                    24.hBox,
                    Text(
                      'Categories',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    12.hBox,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: course.subCategories.map((subCategory) {
                        return GestureDetector(
                          onTap: () {
                            DialogHelper.showInfo(
                              context: context,
                              title: 'Category: ${subCategory.name}',
                              message:
                                  'This course belongs to the ${subCategory.name} category.',
                              buttonText: 'OK',
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.primary.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              subCategory.name,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  // Prerequisites (dummy data)
                  24.hBox,
                  Text(
                    'Prerequisites',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  12.hBox,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor(context),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPrerequisiteItem(
                          context,
                          'Basic computer knowledge',
                        ),
                        8.hBox,
                        _buildPrerequisiteItem(context, 'Internet connection'),
                        8.hBox,
                        _buildPrerequisiteItem(context, 'Willingness to learn'),
                      ],
                    ),
                  ),

                  // What you'll learn (dummy data)
                  24.hBox,
                  Text(
                    'What You\'ll Learn',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  12.hBox,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor(context),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLearningItem(context, 'Master the fundamentals'),
                        8.hBox,
                        _buildLearningItem(
                          context,
                          'Practical hands-on experience',
                        ),
                        8.hBox,
                        _buildLearningItem(context, 'Industry best practices'),
                        8.hBox,
                        _buildLearningItem(
                          context,
                          'Certificate upon completion',
                        ),
                      ],
                    ),
                  ),

                  // Bottom padding for enroll button
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor(context),
          border: Border(
            top: BorderSide(color: AppColors.borderColor(context), width: 1),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course Fee',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.formattedPrice,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              16.wBox,
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    _showEnrollConfirmation(context, course);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Enroll Now',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderColor(context), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: AppColors.primary),
            ),
            16.wBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  4.hBox,
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrerequisiteItem(BuildContext context, String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle_outline, color: Colors.green, size: 16),
        8.wBox,
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLearningItem(BuildContext context, String text) {
    return Row(
      children: [
        const Icon(Icons.star_outline, color: AppColors.primary, size: 16),
        8.wBox,
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructorProfile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: CachedNetworkImage(
              imageUrl: course.authorProfilePic,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(width: 80, height: 80, color: Colors.grey[300]),
              errorWidget: (context, url, error) => Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Icon(Icons.person, size: 40, color: Colors.grey[500]),
              ),
            ),
          ),
          16.hBox,
          Text(
            course.authorName,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary(context),
            ),
          ),
          8.hBox,
          Text(
            course.authorEmail,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary(context),
            ),
          ),
          16.hBox,
          Text(
            'Experienced instructor in ${course.categoryName} with years of industry experience.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textPrimary(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Beautiful enrollment confirmation dialog
  void _showEnrollConfirmation(BuildContext context, CourseModel course) {
    DialogHelper.showConfirmation(
      context: context,
      title: 'Enroll in Course',
      message:
          'Are you sure you want to enroll in "${course.title}" for ${course.formattedPrice}?\n\nThis includes lifetime access to all course materials.',
      confirmText: 'Yes, Enroll',
      cancelText: 'Cancel',
      onConfirm: () {
        _showEnrollmentProcess(context, course);
      },
    );
  }

  // Show enrollment process
  void _showEnrollmentProcess(BuildContext context, CourseModel course) {
    // Show loading dialog
    DialogHelper.showLoading(
      context: context,
      message: 'Processing your enrollment...',
    );

    // Simulate enrollment process
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop(); // Close loading dialog

      // Show success dialog
      DialogHelper.showSuccess(
        context: context,
        title: 'Enrollment Successful!',
        message:
            'Congratulations! You have successfully enrolled in "${course.title}".\n\nCheck your email for confirmation and course access details.',
        buttonText: 'Awesome!',
        onOkPressed: () {
          // You can navigate to enrolled courses or dashboard here
          Navigator.of(context).pop(); // Close detail view
        },
      );
    });
  }
}
