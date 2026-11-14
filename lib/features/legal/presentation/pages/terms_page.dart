import 'package:flutter/material.dart';

import '../content/legal_content.dart';
import '../widgets/legal_document_view.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalDocumentView(document: LegalContent.terms);
}
