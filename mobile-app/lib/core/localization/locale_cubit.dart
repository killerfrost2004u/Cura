import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/prefs_service.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(Locale(PrefsService.language == 'ar' ? 'ar' : 'en'));

  Future<void> changeLanguage(String languageCode) async {
    if (isClosed) return;
    if (languageCode != 'en' && languageCode != 'ar') return;

    await PrefsService.setLanguage(languageCode);

    if (!isClosed) {
      emit(Locale(languageCode));
    }
  }

  Future<void> setEnglish() => changeLanguage('en');

  Future<void> setArabic() => changeLanguage('ar');
}
