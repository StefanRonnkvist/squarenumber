import 'package:squarenumber/features/legal/models/privacy_policy_document.dart';

/// Offline copy of the policy published at
/// https://privacy.stefanronnkvist.com/.
///
/// Mirrors the published page exactly: the same heading, the same 17 sections
/// in the same order, and the same wording. The boot loader
/// ([PrivacyPolicyLoader]) replaces this with the live copy when the site is
/// reachable; when it is not, the tab still reads like the site.
const PrivacyPolicyDocument bundledPrivacyPolicy = PrivacyPolicyDocument(
  title: 'Privacy Policy and Warranty for StefanRonnkvist.com',
  sections: [
    PrivacyPolicySection(
      'Information Collection',
      'This website may collect information that you provide directly, such as '
          'your name, email address, and the contents of messages you send '
          'through a contact form.',
    ),
    PrivacyPolicySection(
      'Data Storage',
      'All storage is local to your device. Nothing is stored remotely, and no '
          'data is uploaded to a server or any cloud service.',
    ),
    PrivacyPolicySection(
      'How Information Is Used',
      'Information you provide is used to respond to inquiries, maintain the '
          'website, and improve its content and functionality.',
    ),
    PrivacyPolicySection(
      'Information Sharing',
      'Personal information is not sold or rented. It may be disclosed when '
          'required by law or when necessary to protect the website and its '
          'users.',
    ),
    PrivacyPolicySection(
      'Third-Party Services',
      'No third-party services are used. Because no third-party services are '
          'involved, no data is collected by or shared with third parties.',
    ),
    // The site groups the covered apps under a "Projects" intro, each listed as
    // its own titled entry showing the package name.
    PrivacyPolicySection(
      'Projects',
      'This policy applies to each of the following projects. Package names are '
          'derived from the first web address of each project.',
    ),
    PrivacyPolicySection(
      'Grammar Study',
      'Package: com.stefanronnkvist.grammarstudy',
    ),
    PrivacyPolicySection(
      'Math Simple',
      'Package: com.stefanronnkvist.mathsimple',
    ),
    PrivacyPolicySection(
      'Number Pick',
      'Package: com.stefanronnkvist.numberpick',
    ),
    PrivacyPolicySection(
      'Airline Investor',
      'Package: com.stefanronnkvist.airlineinvestor',
    ),
    PrivacyPolicySection(
      'Play Poker',
      'Package: com.stefanronnkvist.playpoker',
    ),
    PrivacyPolicySection(
      'Square Number',
      'Package: com.stefanronnkvist.squarenumber',
    ),
    PrivacyPolicySection(
      'Shuffle Master',
      'Package: com.stefanronnkvist.shufflemaster',
    ),
    PrivacyPolicySection(
      'Maintenance Manager',
      'Package: com.stefanronnkvist.maintenancemanager',
    ),
    PrivacyPolicySection(
      'Image Resize',
      'Package: com.stefanronnkvist.imageresize',
    ),
    PrivacyPolicySection(
      'Warranty Disclaimer',
      'The website and its content are provided as is, without warranties of '
          'any kind. Availability, accuracy, and fitness for a particular '
          'purpose are not guaranteed.',
    ),
    PrivacyPolicySection(
      'Policy Changes',
      'This policy may be updated periodically. Any changes will be shown on '
          'this page with a revised effective date.',
    ),
  ],
);

/// Static copy from the site's Help tab, shown alongside the policy when the
/// tab explains how the document is presented.
///
/// On the site, the effective date is not a literal: it is computed at runtime
/// as the date the page was built (`MM/dd/yyyy`). The loader re-fetches the
/// date whenever it reaches the site, so this copy stays accurate offline.
const List<PrivacyPolicySection> publishedPrivacyHelp = [
  PrivacyPolicySection(
    'What this app contains',
    'This app presents the privacy policy and warranty information for '
        'StefanRonnkvist.com in a focused, readable format.',
  ),
  PrivacyPolicySection(
    'Reading the policy',
    'Choose Policy in the navigation bar to read the document. Scroll to review '
        'every section: information collection, data storage, how information '
        'is used and shared, third-party services, the apps the policy covers, '
        'the warranty disclaimer, and policy changes.',
  ),
  PrivacyPolicySection(
    'Apps covered',
    'The policy applies to each app it lists. Every app is shown with its '
        'package name, which is derived from the first web address of that '
        'project.',
  ),
  PrivacyPolicySection(
    'Privacy at a glance',
    'All storage stays on your device, and nothing is uploaded to a server or '
        'cloud service. No third-party services are used, so there is no '
        'analytics, advertising, or usage tracking.',
  ),
  PrivacyPolicySection(
    'Effective date',
    'The date at the top of the Policy tab is stamped when this version of the '
        'app is built, matching the copy published at '
        'privacy.stefanronnkvist.com. A newer app build may carry a revised date '
        'and revised policy text.',
  ),
  PrivacyPolicySection(
    'Access',
    'No account or sign-in is required. The policy and help text are bundled '
        'with the installed app and work offline.',
  ),
];
