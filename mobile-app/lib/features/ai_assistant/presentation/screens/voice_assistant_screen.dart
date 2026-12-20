import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_orb.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../core/widgets/cura_wave.dart';
import '../../../../core/widgets/normal_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';
import '../../domain/entities/assistant.dart';
import '../cubit/assistant_cubits.dart';

class VoiceAssistantScreen extends StatelessWidget {
  const VoiceAssistantScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final voice = context.watch<VoiceAssistantCubit>();
    final state = voice.state;
    final status = state.status;
    final label = switch (status) {
      VoiceAssistantStatus.idle => t('Ready to assist', 'جاهز للمساعدة'),
      VoiceAssistantStatus.listening => t('Listening', 'أستمع'),
      VoiceAssistantStatus.thinking => t('Thinking', 'أفكر'),
      VoiceAssistantStatus.speaking => t('Speaking', 'أتحدث'),
      VoiceAssistantStatus.success => t('Done', 'تم'),
      VoiceAssistantStatus.error => t('Try again', 'حاول مجددًا'),
      VoiceAssistantStatus.offline => t('Offline', 'غير متصل'),
    };
    final transcript = switch (status) {
      VoiceAssistantStatus.idle =>
        t('How can I help you today?', 'كيف يمكنني مساعدتك اليوم؟'),
      VoiceAssistantStatus.listening =>
        t('Waiting for sample speech…', 'بانتظار الكلام التجريبي…'),
      VoiceAssistantStatus.error || VoiceAssistantStatus.offline => t(
          'Demo assistant unavailable. Choose a different scenario and retry.',
          'المساعد التجريبي غير متاح. اختر سيناريو آخر وحاول مجددًا.'),
      _ => t('Sample transcript: “What’s on my schedule today?”',
          'نص تجريبي: «ما مواعيدي اليوم؟»'),
    };
    return NormalPage(
        title: AppLocalizations.of(context).voiceTitle,
        children: [
          SettingsPanel(children: [
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(spacing: 10, children: [
                  Semantics(
                      liveRegion: true,
                      label: '$label. $transcript',
                      excludeSemantics: true,
                      child: CuraBadge(
                          label,
                          status == VoiceAssistantStatus.error
                              ? context.curaDanger
                              : context.curaMint)),
                  ExcludeSemantics(child: CuraOrb(250, state: status)),
                  CuraWave(
                      active: status == VoiceAssistantStatus.listening ||
                          status == VoiceAssistantStatus.speaking),
                  ExcludeSemantics(
                      child: Text(transcript, textAlign: TextAlign.center)),
                  Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppButton(
                            label: t('Start demo', 'ابدأ التجربة'),
                            icon: Icons.mic_none,
                            onPressed: state.active ? null : voice.start),
                        AppButton(
                            label: t('Stop', 'إيقاف'),
                            icon: Icons.stop_outlined,
                            kind: ButtonKind.secondary,
                            onPressed: voice.stop),
                        Semantics(
                            toggled: state.muted,
                            child: AppButton(
                                label: state.muted
                                    ? t('Unmute', 'إلغاء الكتم')
                                    : t('Mute', 'كتم'),
                                icon: Icons.mic_off_outlined,
                                kind: ButtonKind.secondary,
                                onPressed: voice.toggleMute))
                      ]),
                  ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: DropdownButtonFormField<VoiceDemoOutcome>(
                          initialValue: state.outcome,
                          isExpanded: true,
                          itemHeight: null,
                          decoration: InputDecoration(
                              labelText: t('Demo outcome', 'نتيجة التجربة')),
                          items: [
                            for (final value in VoiceDemoOutcome.values)
                              DropdownMenuItem(
                                  value: value,
                                  child: Text(switch (value) {
                                    VoiceDemoOutcome.success =>
                                      t('Success', 'نجاح'),
                                    VoiceDemoOutcome.error => t('Error', 'خطأ'),
                                    VoiceDemoOutcome.offline =>
                                      t('Offline', 'غير متصل')
                                  }))
                          ],
                          onChanged: (value) {
                            if (value != null) voice.choose(value);
                          })),
                  Text(
                      t('No microphone access or AI service. The waveform and transcript are simulated.',
                          'لا وصول للميكروفون ولا خدمة ذكاء اصطناعي. الموجة الصوتية والنص محاكيان.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.curaMuted))
                ]))
          ])
        ]);
  }
}
