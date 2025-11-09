import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class TermsAndConditionsView extends StatelessWidget {
  const TermsAndConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terms and Conditions',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.marginL),

            _buildSection(
              context,
              'Welcome to Nom Nom Kitchen',
              'These terms and conditions outline the rules and regulations for the use of Nom Nom Kitchen\'s Restaurant Management System.',
            ),

            _buildSection(
              context,
              '1. Acceptance of Terms',
              'By accessing and using this application, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.',
            ),

            _buildSection(
              context,
              '2. Registration Requirements',
              'To use our restaurant management system, you must:\n\n'
                  '• Provide accurate and complete registration information\n'
                  '• Maintain the security of your account credentials\n'
                  '• Notify us immediately of any unauthorized use\n'
                  '• Be responsible for all activities under your account',
            ),

            _buildSection(
              context,
              '3. Restaurant Information',
              'You agree to provide accurate information about your restaurant including:\n\n'
                  '• Restaurant name and type\n'
                  '• Contact person details\n'
                  '• Valid email address and phone number\n'
                  '• Accurate location and address information\n'
                  '• Authentic restaurant images',
            ),

            _buildSection(
              context,
              '4. Data Privacy',
              'We are committed to protecting your privacy. Your personal information will be:\n\n'
                  '• Used only for providing our services\n'
                  '• Protected with industry-standard security measures\n'
                  '• Never shared with third parties without your consent\n'
                  '• Accessible to you for review and updates',
            ),

            _buildSection(
              context,
              '5. Service Usage',
              'Our restaurant management system provides tools for:\n\n'
                  '• Menu management and updates\n'
                  '• Order processing and tracking\n'
                  '• Inventory management\n'
                  '• Customer relationship management\n'
                  '• Analytics and reporting',
            ),

            _buildSection(
              context,
              '6. User Responsibilities',
              'As a user of our system, you are responsible for:\n\n'
                  '• Keeping your login credentials secure\n'
                  '• Using the system in accordance with applicable laws\n'
                  '• Not attempting to compromise system security\n'
                  '• Reporting any technical issues promptly\n'
                  '• Maintaining accurate restaurant information',
            ),

            _buildSection(
              context,
              '7. Intellectual Property',
              'All content, features, and functionality of the Nom Nom Kitchen system are owned by us and are protected by copyright, trademark, and other intellectual property laws.',
            ),

            _buildSection(
              context,
              '8. Limitation of Liability',
              'In no event shall Nom Nom Kitchen be liable for any indirect, incidental, special, or consequential damages arising out of or in connection with your use of the service.',
            ),

            _buildSection(
              context,
              '9. Updates to Terms',
              'We reserve the right to update these terms and conditions at any time. Users will be notified of any significant changes through the application or email.',
            ),

            _buildSection(
              context,
              '10. Contact Information',
              'If you have any questions about these Terms and Conditions, please contact us at:\n\n'
                  'Email: support@nomnomkitchen.com\n'
                  'Phone: +1-800-NOM-NOM-1\n'
                  'Address: 123 Restaurant Street, Food City, FC 12345',
            ),

            const SizedBox(height: AppSizes.marginXL),

            Card(
              color: AppColors.primaryLight.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 32,
                    ),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      'Last Updated: October 25, 2025',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.marginXS),
                    Text(
                      'Version 1.0 - Initial Release',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSizes.marginXXL),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.marginS),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: AppSizes.marginL),
      ],
    );
  }
}
