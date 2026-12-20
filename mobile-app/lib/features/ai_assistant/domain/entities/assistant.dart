import '../../../../core/constants/voice_assistant_status.dart';
export '../../../../core/constants/voice_assistant_status.dart';

enum VoiceDemoOutcome { success, error, offline }

class ChatMessage {
  const ChatMessage(this.prompt);
  // The response is derived from the current planner, never a stored snapshot.
  final String prompt;
}

typedef VoiceStep = ({Duration delay, VoiceAssistantStatus next});
