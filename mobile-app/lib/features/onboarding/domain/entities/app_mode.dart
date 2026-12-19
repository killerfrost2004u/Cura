/// A presentation preference only. Neither modes nor preview choices confer access.
enum AppMode {
  normal,
  alz,
  adhd,
  care;

  static AppMode? parse(Object? id) {
    for (final value in values) {
      if (value.name == id) return value;
    }
    return null;
  }
}

enum ConsentOption { microphone, notifications, location, bluetooth, sharing }

class ModePreferences {
  const ModePreferences(
      {this.mode, this.reviewPrivacy = false, this.allowed = const {}});
  final AppMode? mode;
  final bool reviewPrivacy;
  final Set<ConsentOption> allowed;

  factory ModePreferences.fromMap(Map<String, dynamic> values) {
    final choices = values['allowed'];
    return ModePreferences(
        mode: AppMode.parse(values['mode']),
        reviewPrivacy: values['reviewPrivacy'] == true,
        allowed: Set.unmodifiable(ConsentOption.values
            .where((item) => choices is List && choices.contains(item.name))));
  }

  Map<String, dynamic> toMap() => {
        'mode': mode?.name,
        'reviewPrivacy': reviewPrivacy,
        'allowed': allowed.map((item) => item.name).toList()
      };
}
