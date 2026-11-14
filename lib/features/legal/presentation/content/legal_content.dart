/// A legal document awaiting professional drafting.
///
/// Sections contain GUIDANCE on what each section must cover — not legal
/// text. The final wording must be written/approved by a qualified legal
/// adviser for the jurisdictions Ranjana Group operates in (e.g. India's
/// Digital Personal Data Protection Act 2023 and, for EU/UK buyers, GDPR).
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.sections,
    this.lastUpdated,
  });

  final String title;

  /// Null until the approved version is published.
  final String? lastUpdated;
  final List<({String heading, String guidance})> sections;
}

abstract final class LegalContent {
  static const draftNotice =
      'DRAFT — REQUIRES LEGAL REVIEW. This page is a structure only. The '
      'text below describes what each section must cover and is not the '
      'final policy.';

  static const privacy = LegalDocument(
    title: 'Privacy Policy',
    sections: [
      (
        heading: 'Who we are',
        guidance:
            'Identify the data controller: legal entity name, registered '
            'address and contact details for privacy questions.',
      ),
      (
        heading: 'Information we collect',
        guidance:
            'List the personal data collected through the website, including '
            'the enquiry form fields (contact person, company, business '
            'email, mobile number, country, product and quantity details, '
            'delivery location and message) and any technical data.',
      ),
      (
        heading: 'How we use your information',
        guidance:
            'State the purposes (responding to enquiries, quotations, '
            'business communication) and the legal basis for each.',
      ),
      (
        heading: 'Sharing and international transfers',
        guidance:
            'Describe any service providers (hosting, email, CRM) and any '
            'transfers of data outside India, with safeguards.',
      ),
      (
        heading: 'Data retention',
        guidance: 'Explain how long enquiry data is kept and why.',
      ),
      (
        heading: 'Your rights',
        guidance:
            'Explain rights to access, correction, deletion and withdrawal of '
            'consent, and how to exercise them, including grievance redressal '
            'contact details where required.',
      ),
      (
        heading: 'Cookies and analytics',
        guidance:
            'Describe any cookies or analytics tools used. Update this '
            'section if analytics or embedded maps are added.',
      ),
      (
        heading: 'Changes to this policy',
        guidance:
            'Explain how updates are published and show the date of the '
            'latest version.',
      ),
    ],
  );

  static const terms = LegalDocument(
    title: 'Terms & Conditions',
    sections: [
      (
        heading: 'About these terms',
        guidance:
            'Identify the website operator (legal entity) and explain that '
            'using the website means accepting these terms.',
      ),
      (
        heading: 'Use of the website',
        guidance:
            'Set out acceptable use and any restrictions on copying or '
            'misusing website content.',
      ),
      (
        heading: 'Product information',
        guidance:
            'Explain that product descriptions and specifications are for '
            'information, that official TDS/SDS documents prevail, and that '
            'specifications may change.',
      ),
      (
        heading: 'Enquiries and quotations',
        guidance:
            'Explain that submitting an enquiry does not create a contract and '
            'that sales are governed by separate quotations or agreements.',
      ),
      (
        heading: 'Intellectual property',
        guidance:
            'State ownership of the website content, brand and logo, and any '
            'licensed third-party material.',
      ),
      (
        heading: 'Liability',
        guidance:
            'Set out limitations of liability as advised by a legal adviser.',
      ),
      (
        heading: 'Governing law',
        guidance: 'State the governing law and jurisdiction for disputes.',
      ),
      (
        heading: 'Contact',
        guidance: 'Provide contact details for questions about these terms.',
      ),
    ],
  );
}
