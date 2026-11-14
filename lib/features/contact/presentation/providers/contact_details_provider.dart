import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/contact_details.dart';

/// Contact channels from [CompanyInfo]; overridable in tests.
final contactDetailsProvider = Provider<ContactDetails>(
  (ref) => ContactDetails.fromCompanyInfo(),
);
