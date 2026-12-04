import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rentmt/core/localization/app_language.dart';
import 'package:rentmt/core/localization/app_strings.dart';

// Events
abstract class LanguageEvent extends Equatable {
  const LanguageEvent();

  @override
  List<Object?> get props => [];
}

class LoadLanguageEvent extends LanguageEvent {}

class ChangeLanguageEvent extends LanguageEvent {
  final AppLanguage language;

  const ChangeLanguageEvent(this.language);

  @override
  List<Object?> get props => [language];
}

// State
class LanguageState extends Equatable {
  final AppLanguage language;

  const LanguageState({required this.language});

  AppStrings get strings => AppStrings.forLanguage(language);

  @override
  List<Object?> get props => [language];
}

// Bloc
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  static const String _prefKey = 'app_selected_language';

  LanguageBloc() : super(const LanguageState(language: AppLanguage.hindi)) {
    on<LoadLanguageEvent>(_onLoadLanguage);
    on<ChangeLanguageEvent>(_onChangeLanguage);
  }

  Future<void> _onLoadLanguage(
    LoadLanguageEvent event,
    Emitter<LanguageState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefKey);
      if (savedCode != null) {
        emit(LanguageState(language: AppLanguage.fromCode(savedCode)));
      }
    } catch (_) {
      // Keep default language if SharedPreferences is unavailable
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<LanguageState> emit,
  ) async {
    emit(LanguageState(language: event.language));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, event.language.code);
    } catch (_) {
      // Ignore persistence error safely; in-memory state already updated
    }
  }
}

extension LocalizationContextX on BuildContext {
  /// Watches [LanguageBloc] and returns localized [AppStrings] for UI widgets.
  AppStrings get l10n => watch<LanguageBloc>().state.strings;

  /// Reads [LanguageBloc] without subscribing (safe inside event callbacks/validators).
  AppStrings get readL10n => read<LanguageBloc>().state.strings;
}
