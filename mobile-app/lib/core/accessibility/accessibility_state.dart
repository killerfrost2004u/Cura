import 'package:equatable/equatable.dart';

class AccessibilityState extends Equatable {
  const AccessibilityState({
    this.textScale = 1.0,
    this.highContrast = false,
    this.reduceMotion = false,
    this.voiceReadTitles = false,
    this.speechSpeed = 1.0,
    this.simpleNav = false,
    this.largeTargets = false,
  });

  final double textScale;
  final bool highContrast;
  final bool reduceMotion;
  final bool voiceReadTitles;
  final double speechSpeed;
  final bool simpleNav;
  final bool largeTargets;

  double get minTouchTarget => largeTargets ? 56.0 : 44.0;

  AccessibilityState copyWith({
    double? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? voiceReadTitles,
    double? speechSpeed,
    bool? simpleNav,
    bool? largeTargets,
  }) {
    return AccessibilityState(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      voiceReadTitles: voiceReadTitles ?? this.voiceReadTitles,
      speechSpeed: speechSpeed ?? this.speechSpeed,
      simpleNav: simpleNav ?? this.simpleNav,
      largeTargets: largeTargets ?? this.largeTargets,
    );
  }

  @override
  List<Object?> get props => [
        textScale,
        highContrast,
        reduceMotion,
        voiceReadTitles,
        speechSpeed,
        simpleNav,
        largeTargets,
      ];
}
