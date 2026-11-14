import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/client.dart';
import '../content/clients_content.dart';

/// Whether this build may preview unverified clients (overridable in tests).
final clientsPreviewModeProvider = Provider<bool>(
  (ref) => ClientVisibility.isPreviewBuild,
);

/// All client entries (overridable in tests).
final clientsSourceProvider = Provider<List<Client>>(
  (ref) => ClientsContent.clients,
);

/// Clients that may be rendered in this build. Empty in production until
/// at least one client is verified — the section then hides itself.
final visibleClientsProvider = Provider<List<Client>>(
  (ref) => ClientVisibility.visible(
    ref.watch(clientsSourceProvider),
    preview: ref.watch(clientsPreviewModeProvider),
  ),
);
