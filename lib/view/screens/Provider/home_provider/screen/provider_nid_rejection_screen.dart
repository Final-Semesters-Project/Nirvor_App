import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../utils/app_colors/app_colors.dart';
import '../../../../../helper/language_helper/language_helper.dart';
import '../../../../components/custom_royel_appbar/custom_royel_appbar.dart';
import '../controller/provider_nid_rejection_controller.dart';
import 'provider_nid_upload_screen.dart';

class ProviderNidRejectionScreen extends StatelessWidget {
  const ProviderNidRejectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProviderNidRejectionController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomRoyelAppbar(
        titleName: 'NID Verification'.tr,
        leftIcon: true,
        leftOnTap: () => Get.back(),
        showLanguageSwitcher: false,
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        final bool isBn = Get.locale?.languageCode == 'bn';
        final rawReason = controller.rejectionReason.value.trim();
        final displayReason = LanguageHelper.formatRejectionReason(rawReason, isBn: isBn);
        final frontUrl = controller.nidUrlFront.value;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Alert Container
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFFFCA5A5),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Red / Pink Banner Header
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(15.r),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: const Color(0xFFDC2626),
                            size: 34.sp,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'NID Verification Rejected'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFF991B1B),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Inside Card Content
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Rejection Reason Label
                          Text(
                            '${'Rejection Reason'.tr}:',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF475569),
                            ),
                          ),
                          SizedBox(height: 8.h),

                          // Quoted Reason Box
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Text(
                              "“$displayReason”",
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontStyle: FontStyle.italic,
                                color: const Color(0xFF1E293B),
                                height: 1.45,
                              ),
                            ),
                          ),

                          SizedBox(height: 16.h),

                          // Rejected Image Preview
                          _buildRejectedImagePreview(frontUrl),

                          SizedBox(height: 16.h),

                          // Re-upload Documents Button (Deep Teal)
                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: ElevatedButton(
                              onPressed: () {
                                Get.to(() => const ProviderNidUploadScreen());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F766E),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.upload_file_rounded,
                                    color: Colors.white,
                                    size: 20.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Re-upload Documents'.tr,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              // "What went wrong?" Breakdown Card
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: const Color(0xFFDC2626),
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'What went wrong?'.tr,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // Problem item 1
                    _buildIssueItem(
                      title: 'Blurry Photo'.tr,
                      description: 'The photo of your NID card was not clear.'.tr,
                    ),

                    SizedBox(height: 12.h),

                    // Problem item 2
                    _buildIssueItem(
                      title: 'Illegible Details'.tr,
                      description: 'Card name or number cannot be read.'.tr,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 36.h),
            ],
          ),
        );
      }),
    ),
    );
  }

  Widget _buildRejectedImagePreview(String imageUrl) {
    return Container(
      height: 160.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background Image if available, otherwise stylized card mockup
            if (imageUrl.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _buildCardPlaceholder(),
                ),
              )
            else
              _buildCardPlaceholder(),

            // Dark dim overlay
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.55),
              ),
            ),

            // Rejected Badge and Icon
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.do_not_disturb_alt_rounded,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 38.sp,
                ),
                SizedBox(height: 6.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    "REJECTED IMAGE".tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPlaceholder() {
    return Container(
      color: const Color(0xFF334155),
      child: Center(
        child: Icon(
          Icons.badge_outlined,
          size: 60.sp,
          color: Colors.white24,
        ),
      ),
    );
  }

  Widget _buildIssueItem({
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.close_rounded,
            color: const Color(0xFFDC2626),
            size: 14.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

