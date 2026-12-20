import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show Bidi;
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/normal_page.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reminders/domain/entities/plan.dart';
import '../../../reminders/presentation/cubit/planner_cubit.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';
import '../cubit/assistant_cubits.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final anchor = GlobalKey();
  bool unavailable = false;
  @override
  void initState() {
    super.initState();
    input.text = context.read<ChatCubit>().state.failedPrompt ?? '';
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void send() =>
      context.read<ChatCubit>().send(input.text, unavailable: unavailable);
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final planner = context.watch<PlannerCubit>();
    final count = planner.state.plan
        ?.items(EntryKind.reminder, day: planner.state.now)
        .where((e) => !e.done)
        .length;
    final chat = context.read<ChatCubit>();
    return BlocConsumer<ChatCubit, ChatState>(listener: (context, state) {
      if (!state.busy) {
        if (state.failed) {
          input.text = state.failedPrompt!;
        } else {
          input.clear();
        }
      }
      if (state.busy || state.failed || state.messages.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final target = anchor.currentContext;
          if (target != null && ModalRoute.of(target)?.isCurrent == true) {
            Scrollable.ensureVisible(target, alignment: .85);
          }
        });
      }
    }, builder: (context, state) {
      final busy = state.busy;
      return NormalPage(title: l.chatTitle, children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              CuraBadge(l.scripted, context.curaBlue),
              AppButton(
                  label: l.newChat,
                  kind: ButtonKind.secondary,
                  onPressed: busy
                      ? null
                      : () {
                          chat.clear();
                          input.clear();
                        }),
            ]),
        SettingsPanel(children: [
          if (state.messages.isEmpty)
            Text(l.chatEmpty, style: TextStyle(color: context.curaMuted)),
          for (final message in state.messages) ...[
            _Bubble(message.prompt, user: true),
            if (count != null) _Bubble(l.demoReply(count)),
          ],
          if (planner.state.failed && count == null)
            AppButton(
                label: MaterialLocalizations.of(context)
                    .refreshIndicatorSemanticLabel,
                onPressed: planner.load),
          Semantics(
              liveRegion: true,
              child: Text(
                  busy
                      ? l.preparing
                      : state.failed
                          ? l.replyFailed
                          : '',
                  style: TextStyle(
                      color: state.failed
                          ? context.curaDanger
                          : context.curaMuted))),
        ]),
        Wrap(spacing: 8, runSpacing: 8, children: [
          AppButton(
              label: l.mySchedule,
              kind: ButtonKind.secondary,
              onPressed: busy ? null : () => input.text = l.schedulePrompt),
          AppButton(
              label: l.voiceSample,
              icon: Icons.mic_none,
              kind: ButtonKind.secondary,
              onPressed: busy ? null : () => input.text = l.voicePrompt)
        ]),
        ValueListenableBuilder(
            valueListenable: input,
            builder: (context, value, _) {
              final enabled =
                  !busy && count != null && value.text.trim().isNotEmpty;
              return Row(key: anchor, spacing: 8, children: [
                Expanded(
                    child: TextField(
                        controller: input,
                        readOnly: busy,
                        textDirection: _direction(value.text),
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) {
                          if (enabled) send();
                        },
                        decoration: InputDecoration(hintText: l.compose))),
                IconButton.filled(
                    tooltip: l.sendMessage,
                    onPressed: enabled ? send : null,
                    style: IconButton.styleFrom(
                        minimumSize: const Size.square(56),
                        backgroundColor: enabled ? context.curaMint : null,
                        foregroundColor: context.curaBg),
                    icon: Icon(
                        state.failed ? Icons.refresh : Icons.send_outlined)),
              ]);
            }),
        PreferenceCheck(l.simulateFailure, unavailable,
            busy ? null : (value) => setState(() => unavailable = value))
      ]);
    });
  }
}

TextDirection? _direction(String text) => text.trim().isEmpty
    ? null
    : Bidi.startsWithRtl(text)
        ? TextDirection.rtl
        : TextDirection.ltr;

class _Bubble extends StatelessWidget {
  const _Bubble(this.text, {this.user = false});
  final String text;
  final bool user;
  @override
  Widget build(BuildContext context) => Align(
      alignment: user
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
          widthFactor: .9,
          child: Align(
              alignment: user
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 13),
                  decoration: BoxDecoration(
                      color: user ? context.curaSurface3 : context.curaSurface2,
                      borderRadius: BorderRadius.circular(13)),
                  child: Semantics(
                      liveRegion: !user,
                      child: Text(text,
                          textDirection: user ? _direction(text) : null))))));
}
