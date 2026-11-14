import 'package:flutter/material.dart';

import '../content/legal_content.dart';
import '../widgets/legal_document_view.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalDocumentView(document: LegalContent.privacy);
}
