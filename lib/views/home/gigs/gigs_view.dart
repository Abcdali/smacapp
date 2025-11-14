// views/home/gigs/gigs_view.dart (UPDATED)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smac/models/course_model.dart';
import 'package:smac/utils/app_colors.dart';
import 'package:smac/utils/responsive_extension.dart';
import 'package:smac/utils/view_state.dart';
import 'package:smac/utils/dialog_helper.dart';
import 'package:smac/viewmodels/course_viewmodel.dart';
import 'package:smac/widgets/shimmer_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smac/views/home/gigs/course_detail_view.dart';
import 'package:smac/views/home/chat/chat_detail_view.dart'; // 🆕 Import
import 'package:smac/viewmodels/chat_viewmodel.dart';

class GigsView extends StatefulWidget {
  const GigsView({super.key});

  @override
  State<GigsView> createState() => _GigsViewState();
}

class _GigsViewState extends State<GigsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<CourseViewModel>();
      if (viewModel.coursesState == ViewState.initial ||
          viewModel.coursesState == ViewState.error) {
        viewModel.fetchCourses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Courses",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary(context),
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColors.surfaceColor(context),
        foregroundColor: AppColors.textPrimary(context),
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: AppColors.textPrimary(context),
              size: 24,
            ),
            onPressed: () {
              DialogHelper.showInfo(
                context: context,
                title: 'Filter Courses',
                message: 'Filter functionality will be available soon!',
                buttonText: 'Got it',
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.search,
              color: AppColors.textPrimary(context),
              size: 24,
            ),
            onPressed: () {
              DialogHelper.showInfo(
                context: context,
                title: 'Search Courses',
                message: 'Search functionality will be available soon!',
                buttonText: 'OK',
              );
            },
          ),
        ],
      ),
      backgroundColor: AppColors.backgroundColor(context),
      body: Consumer<CourseViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.coursesState == ViewState.loading) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 5,
              itemBuilder: (context, index) {
                return ShimmerWidgets.courseCardShimmer(context);
              },
            );
          }

          if (viewModel.coursesState == ViewState.error) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              DialogHelper.showNetworkError(
                context: context,
                onRetry: () => viewModel.fetchCourses(),
              );
            });

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.grey,
                    ),
                    16.hBox,
                    Text(
                      "Failed to load courses",
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary(context),
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    16.hBox,
                    ElevatedButton(
                      onPressed: () => viewModel.fetchCourses(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Try Again',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (viewModel.coursesState == ViewState.empty ||
              viewModel.courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.school_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  16.hBox,
                  Text(
                    "No courses available yet.",
                    style: GoogleFonts.poppins(
                      color: AppColors.textSecondary(context),
                      fontSize: 18,
                    ),
                  ),
                  16.hBox,
                  ElevatedButton(
                    onPressed: () {
                      DialogHelper.showInfo(
                        context: context,
                        title: 'Coming Soon',
                        message: 'New courses will be added soon. Stay tuned!',
                        buttonText: 'OK',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      'Notify Me',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          final courses = viewModel.courses;
          return RefreshIndicator(
            onRefresh: () async {
              await viewModel.fetchCourses();
              if (viewModel.coursesState == ViewState.loaded) {
                DialogHelper.showSuccess(
                  context: context,
                  title: 'Refreshed!',
                  message: 'Courses updated successfully',
                  buttonText: 'Great!',
                );
              }
            },
            color: AppColors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return CourseCard(course: course);
              },
            ),
          );
        },
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final CourseModel course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailView(course: course),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor(context),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: CachedNetworkImage(
                imageUrl: course.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 180,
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
                  height: 180,
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 40,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),

            // Course Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Mode
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          course.categoryName,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      8.wBox,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: course.mode.toLowerCase() == 'online'
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          course.mode.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: course.mode.toLowerCase() == 'online'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Title
                  12.hBox,
                  Text(
                    course.title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Duration & Price
                  12.hBox,
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey,
                      ),
                      6.wBox,
                      Text(
                        course.courseDuration,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      16.wBox,
                      const Icon(Icons.timer, size: 16, color: Colors.grey),
                      6.wBox,
                      Text(
                        course.classDuration,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),

                  // Instructor
                  12.hBox,
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: CachedNetworkImage(
                          imageUrl: course.authorProfilePic,
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 30,
                            height: 30,
                            color: Colors.grey[300],
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 30,
                            height: 30,
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                      ),
                      10.wBox,
                      Expanded(
                        child: Text(
                          course.authorName,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // Price & Quick Action
                  16.hBox,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.formattedPrice,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'One-time payment',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // 🆕 Chat Button
                          IconButton(
                            onPressed: () async {
                              // Navigate to chat and refresh chats when user comes back
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatDetailView(
                                    receiverEmail: course.authorEmail,
                                    receiverName: course.authorName,
                                    receiverProfilepic: course.authorProfilePic,
                                  ),
                                ),
                              );
                              context.read<ChatViewModel>().fetchChatRooms();
                            },
                            icon: const Icon(
                              Icons.chat,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CourseDetailView(course: course),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'View Details',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
