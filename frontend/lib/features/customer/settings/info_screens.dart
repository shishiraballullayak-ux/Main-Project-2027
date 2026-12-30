import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_language.dart';

const _forestGreen = Color(0xFF245C35);
const _pageBackground = Color(0xFFF7F9F4);
const _secondaryText = Color(0xFF788579);
const _bodyStyle = TextStyle(
  color: Color(0xFF18251B),
  fontSize: 14,
  height: 1.55,
);

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _InfoPage(
      title: l10n.settingsHelp,
      children: [
        _Heading(l10n.helpContactTitle),
        Text(l10n.helpContactPending, style: _bodyStyle),
        // Replace "coming soon" with the real contact details.
        for (final contact in [
          (icon: Icons.phone_outlined, label: l10n.helpPhone),
          (icon: Icons.email_outlined, label: l10n.helpEmail),
          (icon: Icons.schedule_rounded, label: l10n.helpHours),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(contact.icon, color: _forestGreen),
            title: Text(contact.label),
            subtitle: Text(l10n.comingSoonShort),
          ),
        _Heading(l10n.helpFaqTitle),
        for (final faq in [
          (l10n.faqProfileQuestion, l10n.faqProfileAnswer),
          (l10n.faqLanguageQuestion, l10n.faqLanguageAnswer),
          (l10n.faqPhotoQuestion, l10n.faqPhotoAnswer),
          (l10n.faqBookingQuestion, l10n.faqBookingAnswer),
        ])
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            title: Text(faq.$1),
            children: [Text(faq.$2, style: _bodyStyle)],
          ),
      ],
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _DocumentPage(
      title: l10n.settingsTerms,
      sections: [
        (l10n.termsUseTitle, l10n.termsUseBody),
        (l10n.termsAccountTitle, l10n.termsAccountBody),
        (l10n.termsServicesTitle, l10n.termsServicesBody),
        (l10n.termsConductTitle, l10n.termsConductBody),
        (l10n.termsSuspendTitle, l10n.termsSuspendBody),
        (l10n.termsChangesTitle, l10n.termsChangesBody),
      ],
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _DocumentPage(
      title: l10n.settingsPrivacy,
      sections: [
        (l10n.privacyCollectTitle, l10n.privacyCollectBody),
        (l10n.privacyUseTitle, l10n.privacyUseBody),
        (l10n.privacyShareTitle, l10n.privacyShareBody),
        (l10n.privacyControlTitle, l10n.privacyControlBody),
        (l10n.privacyChangesTitle, l10n.privacyChangesBody),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _InfoPage(
      title: l10n.settingsAbout,
      children: [
        const Icon(Icons.eco_rounded, color: _forestGreen, size: 56),
        const SizedBox(height: 8),
        const Text(
          'AgriHire',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _forestGreen,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        for (final paragraph in [
          l10n.aboutIntro,
          l10n.aboutServices,
          l10n.aboutStatus,
        ]) ...[Text(paragraph, style: _bodyStyle), const SizedBox(height: 12)],
      ],
    );
  }
}

class _DocumentPage extends StatelessWidget {
  const _DocumentPage({required this.title, required this.sections});

  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) {
    return _InfoPage(
      title: title,
      children: [
        Text(
          context.l10n.draftNotice,
          style: const TextStyle(color: _secondaryText, fontSize: 12),
        ),
        for (final (heading, body) in sections) ...[
          _Heading(heading),
          Text(body, style: _bodyStyle),
        ],
      ],
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(backgroundColor: _pageBackground, title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: _forestGreen,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
