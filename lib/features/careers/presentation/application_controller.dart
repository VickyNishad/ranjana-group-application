import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/application_sender.dart';
import '../domain/job_application.dart';

sealed class ApplicationState {
  const ApplicationState();
}

class ApplicationIdle extends ApplicationState {
  const ApplicationIdle();
}

class ApplicationSending extends ApplicationState {
  const ApplicationSending();
}

/// Only reached after the email service confirmed the email was accepted.
class ApplicationSent extends ApplicationState {
  const ApplicationSent(this.position);
  final String position;
}

class ApplicationFailed extends ApplicationState {
  const ApplicationFailed(this.reason);
  final ApplicationFailure reason;
}

enum ApplicationFailure {
  /// EmailJS not set up in this build (developer action needed).
  notConfigured,
  network,
  rejected,

  /// Sent too soon after a previous application.
  throttled,
}

/// Current time; overridable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Time of the last successful application in this browser session (memory
/// only). Used to throttle repeat submissions.
final lastApplicationSentProvider = NotifierProvider<_LastSent, DateTime?>(
  _LastSent.new,
);

class _LastSent extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void mark(DateTime t) => state = t;
}

/// Minimum gap between two successful applications from one session.
const applicationCooldown = Duration(seconds: 60);

class ApplicationController extends Notifier<ApplicationState> {
  @override
  ApplicationState build() => const ApplicationIdle();

  /// Sends [application] once. Ignored while a send is in progress.
  /// [honeypot] is the hidden field humans never fill: when filled the
  /// submission is refused (shown as a generic failure, never a success).
  Future<void> submit(
    JobApplication application, {
    String honeypot = '',
  }) async {
    if (state is ApplicationSending) return;
    if (honeypot.trim().isNotEmpty) {
      state = const ApplicationFailed(ApplicationFailure.rejected);
      return;
    }
    final now = ref.read(clockProvider)();
    final last = ref.read(lastApplicationSentProvider);
    if (last != null && now.difference(last) < applicationCooldown) {
      state = const ApplicationFailed(ApplicationFailure.throttled);
      return;
    }
    state = const ApplicationSending();
    try {
      await ref.read(applicationSenderProvider).send(application);
      if (!ref.mounted) return;
      ref
          .read(lastApplicationSentProvider.notifier)
          .mark(ref.read(clockProvider)());
      state = ApplicationSent(application.position);
    } on SendException catch (e) {
      if (!ref.mounted) return;
      state = ApplicationFailed(switch (e.reason) {
        SendFailure.notConfigured => ApplicationFailure.notConfigured,
        SendFailure.network => ApplicationFailure.network,
        SendFailure.rejected => ApplicationFailure.rejected,
      });
    } catch (_) {
      if (!ref.mounted) return;
      state = const ApplicationFailed(ApplicationFailure.network);
    }
  }

  /// Back to the editable form (entered values are kept by the form).
  void dismissError() {
    if (state is ApplicationFailed) state = const ApplicationIdle();
  }

  void reset() => state = const ApplicationIdle();
}

final applicationControllerProvider = NotifierProvider.autoDispose
    .family<ApplicationController, ApplicationState, String>(
      (_) => ApplicationController(),
    );
