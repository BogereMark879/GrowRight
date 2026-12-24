import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const body =
        TextStyle(fontSize: 15, height: 1.5, color: AppColors.textPrimary);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const BrandTitle(
          'About',
          leadingAsset: BrandAssets.appIcon,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: const [
            AccentHeading('Who developed GrowRight?'),
            SoftCard(
              child: Text(
                'GrowRight, the child growth screening app, was developed by Food '
                'for Thought, a Belgian non-profit organisation, in partnership '
                'with its Ugandan partner, Zero Stunting Foundation. The '
                'organisations share a commitment to preventing '
'childhood stunting through awareness, early detection, and improved nutrition. ',
                
                style: body,
              ),
            ),
            SizedBox(height: 22),
            AccentHeading('What does the app do?'),
            SoftCard(
              child: Text(
                'It calculates length/height-for-age of children aged '
                '0–5 years and identifies possible growth problems by categorizing '
                'children as normal, stunted or severely stunted, using the WHO '
                'Child Growth Standards.',
                style: body,
              ),
            ),
            SizedBox(height: 22),
            AccentHeading('What does the app NOT do?'),
            SoftCard(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Column(
                children: [
                  BulletRow(Icons.cancel_rounded,
                      'It does not replace assessment by a qualified health professional.',
                      iconColor: AppColors.severelyStunted),
                  BulletRow(Icons.cancel_rounded,
                      'It does not provide a definitive medical diagnosis.',
                      iconColor: AppColors.severelyStunted),
                  BulletRow(Icons.cancel_rounded,
                      'It does not prescribe medication or recommend clinical treatment.',
                      iconColor: AppColors.severelyStunted),
                  BulletRow(Icons.cancel_rounded,
                      'It does not replace routine child-health visits, growth monitoring or nutrition services.',
                      iconColor: AppColors.severelyStunted),
                ],
              ),
            ),
            SizedBox(height: 22),
            AccentHeading('Your privacy matters'),
            SoftCard(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Column(
                children: [
                  Text(
                    'GrowRight is designed to protect your child\'s information.',
                    style: body,
                  ),
                  SizedBox(height: 8),
                  BulletRow(Icons.no_accounts_rounded,
                      'No account or sign-up is required.'),
                  BulletRow(Icons.badge_outlined,
                      'The app does not ask for your child\'s name or photograph.'),
                  BulletRow(Icons.wifi_off_rounded,
                      'The app does not track your phone number or location.'),
                  BulletRow(Icons.delete_sweep_outlined,
                      'The app works without an internet connection.'),
                  BulletRow(Icons.assignment_outlined,
                      'Your child\'s measurements and results are not saved. They disappear when you close the app.'),
                  BulletRow(Icons.campaign_outlined,
                      'The app has no commercial advertisements.'),
                ],
              ),
            ),
            SizedBox(height: 22),
            AccentHeading('WHO Child Growth Standards'),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GrowRight uses the WHO Child Growth Standards to assess '
                    'children\'s growth. These standards apply to children '
                    'everywhere, regardless of where they live. The app uses:',
                    style: body,
                  ),

                  SizedBox(height: 8),
                  BulletRow(Icons.airline_seat_flat_rounded,
                      'Length-for-age: For children from birth to 2 years, measured lying down.'),
                  BulletRow(Icons.accessibility_new_rounded,
                      'Height-for-age: For children from 2 to 5 years, measured standing up.'),
                  BulletRow(Icons.wc_rounded,
                      'Separate standards for boys and girls.'),
                  SizedBox(height: 8),
                  Text(
                    'Reference data: World Health Organization, '
                    'who.int/tools/child-growth-standards.',
                    style: TextStyle(
                        fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22),
            AccentHeading('Contact'),
            SoftCard(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Column(
                children: [
                  // _ContactRow(Icons.person_outline_rounded, 'Els De Temmerman'),
                  _ContactRow(Icons.groups_outlined,
                      'Food for Thought, Zero Stunting Foundation'),
                  // _ContactRow(Icons.business_outlined,
                  //     'Delegate Director, Food for Thought'),
                  // _ContactRow(Icons.location_on_outlined, 'Kampala, Uganda'),
                  // _ContactRow(Icons.phone_outlined, '+256 772 787 776'),
                  _ContactRow(
                      Icons.email_outlined, 'info@zerostuntingfoundation.com'),
                  _ContactRow(Icons.language_rounded,
                      'https://zerostuntingfoundation.com'),
                ],
              ),
            ),
            SizedBox(height: 22),
            BrandFooter(),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ContactRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(text,
                style: const TextStyle(
                    fontSize: 14.5, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
