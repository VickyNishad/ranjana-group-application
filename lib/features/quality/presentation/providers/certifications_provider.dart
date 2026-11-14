import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/certification.dart';

/// VERIFIED certifications only.
///
/// Intentionally EMPTY: no certificates have been supplied. Add an entry
/// only after receiving the genuine certificate document. The Quality page
/// shows a clear "will be listed once verified" message while this is empty.
const verifiedCertifications = <Certification>[];

final certificationsProvider = Provider<List<Certification>>(
  (ref) => verifiedCertifications,
);
