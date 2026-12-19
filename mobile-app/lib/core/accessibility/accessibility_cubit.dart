import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/prefs_service.dart';
import 'accessibility_state.dart';

class AccessibilityCubit extends Cubit<AccessibilityState> {
  AccessibilityCubit() : super(_initialState());

  static AccessibilityState _initialState() {
    return AccessibilityState(
      textScale: PrefsService.accessTextScale.clamp(1.0, 1.25),
      highContrast: PrefsService.accessHighContrast,
      reduceMotion: PrefsService.accessReduceMotion,
      voiceReadTitles: PrefsService.accessVoiceReadTitles,
      speechSpeed: PrefsService.accessSpeechSpeed.clamp(0.6, 1.4),
      simpleNav: PrefsService.accessSimpleNav,
      largeTargets: PrefsService.accessLargeTargets,
    );
  }

  Future<void> update(AccessibilityState next) async {
    final normalized = next.copyWith(
      textScale: next.textScale.clamp(1.0, 1.25),
      speechSpeed: next.speechSpeed.clamp(0.6, 1.4),
    );
    await Future.wait([
      PrefsService.setAccessTextScale(normalized.textScale),
      PrefsService.setAccessHighContrast(normalized.highContrast),
      PrefsService.setAccessReduceMotion(normalized.reduceMotion),
      PrefsService.setAccessVoiceReadTitles(normalized.voiceReadTitles),
      PrefsService.setAccessSpeechSpeed(normalized.speechSpeed),
      PrefsService.setAccessSimpleNav(normalized.simpleNav),
      PrefsService.setAccessLargeTargets(normalized.largeTargets),
    ]);
    if (!isClosed) emit(normalized);
  }

  Future<void> reset() => update(const AccessibilityState());
}
