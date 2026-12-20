import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/features/ai_assistant/data/assistant_mock_data_source.dart';
import 'package:cura/features/ai_assistant/domain/entities/assistant.dart';
import 'package:cura/features/ai_assistant/domain/usecases/assistant_actions.dart';
import 'package:cura/features/ai_assistant/presentation/cubit/assistant_cubits.dart';
import 'package:cura/features/app_control/data/app_control_mock_data_source.dart';
import 'package:cura/features/app_control/domain/app_commands.dart';
import 'package:cura/features/app_control/presentation/cubit/app_control_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AuthSessionService session;
  late VoiceAssistantCubit voice;
  late ChatCubit chat;
  void demoTest(String name, WidgetTesterCallback body) {
    testWidgets(name, (tester) async {
      session = AuthSessionService.mock(initialUid: 'a');
      final demo = AssistantMockDataSource();
      voice = VoiceAssistantCubit(session, AdvanceVoiceDemo(demo));
      chat = ChatCubit(session, SendChatMessage(demo));
      try {
        await body(tester);
      } finally {
        await chat.close();
        await voice.close();
        await session.dispose();
      }
    });
  }

  demoTest('Chat ignores blank and duplicate prompts, retries once and resets',
      (t) async {
    await chat.send('  ');
    expect(chat.state.busy, isFalse);
    final failure = chat.send('question', unavailable: true);
    await chat.send('duplicate');
    expect(chat.state.busy, isTrue);
    await t.pump(const Duration(milliseconds: 650));
    await failure;
    expect(chat.state.failed, isTrue);
    expect(chat.state.messages, isEmpty);
    final retry = chat.send(' question ');
    await t.pump(const Duration(milliseconds: 650));
    await retry;
    expect(chat.state.messages.single.prompt, 'question');
    expect(chat.state.failed, isFalse);
    chat.clear();
    expect(chat.state.messages, isEmpty);
  });
  demoTest(
      'Voice advances at the scripted boundaries and mute skips or ends speech',
      (t) async {
    voice.start();
    expect(voice.state.status, VoiceAssistantStatus.listening);
    await t.pump(const Duration(milliseconds: 2200));
    expect(voice.state.status, VoiceAssistantStatus.thinking);
    await t.pump(const Duration(milliseconds: 1400));
    expect(voice.state.status, VoiceAssistantStatus.speaking);
    voice.toggleMute();
    expect(voice.state.status, VoiceAssistantStatus.success);
    voice.start();
    await t.pump(const Duration(milliseconds: 3600));
    expect(voice.state.status, VoiceAssistantStatus.success);
    voice.toggleMute();
    voice.start();
    await t.pump(const Duration(seconds: 5));
    expect(voice.state.status, VoiceAssistantStatus.success);
  });
  demoTest(
      'Voice stops mid-demo, supports error and offline retry, then cancels on close',
      (t) async {
    voice.start();
    await t.pump(const Duration(seconds: 1));
    voice.stop();
    await t.pump(const Duration(seconds: 6));
    expect(voice.state.status, VoiceAssistantStatus.idle);
    for (final result in [VoiceDemoOutcome.error, VoiceDemoOutcome.offline]) {
      voice.choose(result);
      voice.start();
      await t.pump(const Duration(milliseconds: 3600));
      expect(voice.state.status.name, result.name);
    }
    voice.start();
    await voice.close();
    await t.pump(const Duration(seconds: 6));
    expect(voice.state.status, VoiceAssistantStatus.listening);
  });
  demoTest(
      'Account change clears history and invalidates both in-flight operations',
      (t) async {
    final first = chat.send('private');
    await t.pump(const Duration(milliseconds: 650));
    await first;
    expect(chat.state.messages, isNotEmpty);
    final pending = chat.send('late');
    voice.start();
    session.setSessionUid('b');
    await t.pump(const Duration(seconds: 6));
    await pending;
    expect(chat.state.messages, isEmpty);
    expect(voice.state.status, VoiceAssistantStatus.idle);
    await chat.send('stale');
    expect(chat.state.busy, isFalse);
  });
  demoTest(
      'Logout clears conversation and disposed chat ignores a late response',
      (t) async {
    final first = chat.send('private');
    await t.pump(const Duration(milliseconds: 650));
    await first;
    session.clearSession();
    await t.pump();
    expect(chat.state.messages, isEmpty);
    session.setSessionUid('a');
    final fresh =
        ChatCubit(session, SendChatMessage(AssistantMockDataSource()));
    final reply = fresh.send('pending');
    await fresh.close();
    await t.pump(const Duration(seconds: 1));
    await reply;
    expect(fresh.state.messages, isEmpty);
  });
  test(
      'Catalog combines localized search with categories and isolates previews',
      () async {
    final source = AppControlMockDataSource();
    final apps =
        AppControlCubit(GetSupportedApps(source), PreviewAppCommand(source));
    String label(SupportedApp app) =>
        app == SupportedApp.maps ? 'الخرائط' : app.name;
    expect(apps.matches(label), hasLength(5));
    apps.filter(AppCategory.utilities);
    expect(apps.matches(label), hasLength(3));
    apps.search(' الخرائط ');
    expect(apps.matches(label).single.app, SupportedApp.maps);
    apps.search(' SPOTIFY ');
    expect(apps.matches(label), isEmpty);
    apps.filter(null);
    expect(apps.matches(label).single.app, SupportedApp.spotify);
    expect(apps.test(SupportedApp.spotify), AppCommandResult.disconnected);
    expect(apps.test(SupportedApp.mini), AppCommandResult.deviceUnavailable);
    expect(apps.test(SupportedApp.calendar), AppCommandResult.schedule);
    await apps.close();
  });
}
