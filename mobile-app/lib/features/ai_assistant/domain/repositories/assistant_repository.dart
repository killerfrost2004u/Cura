import '../entities/assistant.dart';

abstract interface class AssistantRepository {
  Future<ChatMessage?> reply(String prompt, {required bool unavailable});
  VoiceStep? step(
      VoiceAssistantStatus status, VoiceDemoOutcome outcome, bool muted);
}
