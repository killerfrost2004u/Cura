import '../domain/entities/assistant.dart';
import '../domain/repositories/assistant_repository.dart';

// Stateless demo. No chat history or session identity is held by the singleton.
class AssistantMockDataSource implements AssistantRepository {
  @override
  Future<ChatMessage?> reply(String prompt, {required bool unavailable}) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return unavailable ? null : ChatMessage(prompt);
  }

  @override
  VoiceStep? step(
      VoiceAssistantStatus status, VoiceDemoOutcome outcome, bool muted) {
    const processing = Duration(milliseconds: 1400);
    return switch (status) {
      VoiceAssistantStatus.listening => (
          delay: const Duration(milliseconds: 2200),
          next: VoiceAssistantStatus.thinking
        ),
      VoiceAssistantStatus.thinking => (
          delay: processing,
          next: switch (outcome) {
            VoiceDemoOutcome.error => VoiceAssistantStatus.error,
            VoiceDemoOutcome.offline => VoiceAssistantStatus.offline,
            VoiceDemoOutcome.success => muted
                ? VoiceAssistantStatus.success
                : VoiceAssistantStatus.speaking,
          }
        ),
      VoiceAssistantStatus.speaking => (
          delay: processing,
          next: VoiceAssistantStatus.success
        ),
      _ => null,
    };
  }
}
