import '../entities/assistant.dart';
import '../repositories/assistant_repository.dart';

class SendChatMessage {
  const SendChatMessage(this.repository);
  final AssistantRepository repository;
  Future<ChatMessage?> call(String prompt, {required bool unavailable}) =>
      repository.reply(prompt.trim(), unavailable: unavailable);
}

class AdvanceVoiceDemo {
  const AdvanceVoiceDemo(this.repository);
  final AssistantRepository repository;
  VoiceStep? call(
          VoiceAssistantStatus status, VoiceDemoOutcome outcome, bool muted) =>
      repository.step(status, outcome, muted);
}
