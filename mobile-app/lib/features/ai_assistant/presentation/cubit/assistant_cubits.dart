import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../domain/entities/assistant.dart';
import '../../domain/usecases/assistant_actions.dart';

abstract class _SessionCubit<S> extends Cubit<S> {
  _SessionCubit(this.sessions, this.initial)
      : snapshot = sessions.capture(),
        super(initial) {
    changes = sessions.changes.listen((_) {
      if (!isClosed && !current) {
        cancelPending();
        emit(initial);
      }
    });
  }
  final S initial;
  final AuthSessionService sessions;
  final AuthSessionSnapshot snapshot;
  late final StreamSubscription<AuthSessionSnapshot> changes;
  bool get current => !isClosed && sessions.isCurrent(snapshot);
  void cancelPending() {}
  @override
  Future<void> close() {
    cancelPending();
    changes.cancel();
    return super.close();
  }
}

class ChatState {
  const ChatState(
      {this.messages = const [], this.busy = false, this.failedPrompt});
  final List<ChatMessage> messages;
  final bool busy;
  final String? failedPrompt;
  bool get failed => failedPrompt != null;
}

class ChatCubit extends _SessionCubit<ChatState> {
  ChatCubit(AuthSessionService sessions, this._send)
      : super(sessions, const ChatState());
  final SendChatMessage _send;
  void clear() {
    if (current && !state.busy) emit(initial);
  }

  Future<void> send(String text, {bool unavailable = false}) async {
    if (!current || state.busy || text.trim().isEmpty) return;
    final messages = state.messages;
    emit(ChatState(messages: messages, busy: true));
    final reply = await _send(text, unavailable: unavailable);
    if (!current) return;
    emit(reply == null
        ? ChatState(messages: messages, failedPrompt: text)
        : ChatState(messages: List.unmodifiable([...messages, reply])));
  }
}

class VoiceState {
  const VoiceState(
      {this.status = VoiceAssistantStatus.idle,
      this.muted = false,
      this.outcome = VoiceDemoOutcome.success});
  final VoiceAssistantStatus status;
  final bool muted;
  final VoiceDemoOutcome outcome;
  bool get active => const {
        VoiceAssistantStatus.listening,
        VoiceAssistantStatus.thinking,
        VoiceAssistantStatus.speaking
      }.contains(status);
}

class VoiceAssistantCubit extends _SessionCubit<VoiceState> {
  VoiceAssistantCubit(AuthSessionService sessions, this._advance)
      : super(sessions, const VoiceState());
  final AdvanceVoiceDemo _advance;
  Timer? _timer;
  @override
  void cancelPending() => _timer?.cancel();
  void start() {
    if (!state.active) _transition(VoiceAssistantStatus.listening);
  }

  void stop() => _transition(VoiceAssistantStatus.idle);
  void choose(VoiceDemoOutcome outcome) =>
      _transition(state.status, outcome: outcome);
  void toggleMute() => _transition(
      state.status == VoiceAssistantStatus.speaking
          ? VoiceAssistantStatus.success
          : state.status,
      muted: !state.muted);

  void _transition(VoiceAssistantStatus status,
      {bool? muted, VoiceDemoOutcome? outcome}) {
    cancelPending();
    if (!current) return;
    emit(VoiceState(
        status: status,
        muted: muted ?? state.muted,
        outcome: outcome ?? state.outcome));
    final step = _advance(status, state.outcome, state.muted);
    if (step != null) _timer = Timer(step.delay, () => _transition(step.next));
  }
}
