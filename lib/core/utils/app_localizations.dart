// lib/core/utils/app_localizations.dart
//
// Simple in-app localization without external packages.
// Supports Arabic, French, and English UI text.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Supported locales ─────────────────────────────────────────────────────

enum AppLocale {
  arabic('ar', 'AR', 'العربية', TextDirection.rtl),
  french('fr', 'FR', 'Français', TextDirection.ltr),
  english('en', 'EN', 'English', TextDirection.ltr);

  const AppLocale(
      this.code, this.shortCode, this.displayName, this.textDirection);

  final String code;
  final String shortCode;
  final String displayName;
  final TextDirection textDirection;
}

// ── String keys ───────────────────────────────────────────────────────────

class S {
  const S._(this._locale);
  final AppLocale _locale;

  // ── App ──
  String get appTitle => _t(ar: 'تحدي الأرقام', fr: 'NumberQuest', en: 'NumberQuest');
  String get appSubtitle => _t(
        ar: 'تعلّم الأرقام بالاستماع',
        fr: 'Apprends les chiffres en écoutant',
        en: 'Learn numbers by listening',
      );

  // ── Home Screen ──
  String get configTitle => _t(ar: 'إعداد الاختبار', fr: 'Configurer le quiz', en: 'Quiz Setup');
  String get minNumber => _t(ar: 'الحد الأدنى', fr: 'Nombre minimum', en: 'Minimum Number');
  String get maxNumber => _t(ar: 'الحد الأقصى', fr: 'Nombre maximum', en: 'Maximum Number');
  String get questionCount => _t(ar: 'عدد الأسئلة', fr: 'Nombre de questions', en: 'Number of Questions');
  String get quizLanguage => _t(ar: 'لغة الاختبار', fr: 'Langue du quiz', en: 'Quiz Language');
  String get speechSpeed => _t(ar: 'سرعة الكلام', fr: 'Vitesse de lecture', en: 'Speech Speed');
  String get startQuiz => _t(ar: 'ابدأ الاختبار', fr: 'Commencer le quiz', en: 'Start Quiz');
  String get scoreHistory => _t(ar: 'سجل النتائج', fr: 'Historique', en: 'Score History');
  String get appLanguage => _t(ar: 'لغة التطبيق', fr: "Langue de l'app", en: 'App Language');

  // ── Validation ──
  String get errorMinGtMax => _t(
        ar: 'يجب أن يكون الحد الأدنى أصغر من الحد الأقصى',
        fr: 'Le minimum doit être inférieur au maximum',
        en: 'Minimum must be less than maximum',
      );
  String get errorRangeTooSmall => _t(
        ar: 'يجب أن يكون الفرق على الأقل 5',
        fr: 'La plage doit être d\'au moins 5',
        en: 'Range must be at least 5',
      );
  String get errorInvalidNumber => _t(
        ar: 'يرجى إدخال رقم صحيح',
        fr: 'Veuillez entrer un nombre valide',
        en: 'Please enter a valid number',
      );

  // ── Quiz Screen ──
  String get question => _t(ar: 'السؤال', fr: 'Question', en: 'Question');
  String get listenAndType => _t(
        ar: 'استمع واكتب الرقم',
        fr: 'Écoutez et tapez le nombre',
        en: 'Listen and type the number',
      );
  String get yourAnswer => _t(ar: 'إجابتك', fr: 'Votre réponse', en: 'Your Answer');
  String get replay => _t(ar: 'إعادة التشغيل', fr: 'Rejouer', en: 'Replay');
  String get next => _t(ar: 'التالي', fr: 'Suivant', en: 'Next');
  String get submit => _t(ar: 'إرسال', fr: 'Soumettre', en: 'Submit');
  String get correct => _t(ar: 'صحيح! ✓', fr: 'Correct ! ✓', en: 'Correct! ✓');
  String get incorrect => _t(ar: 'خطأ', fr: 'Incorrect', en: 'Incorrect');
  String get correctAnswer => _t(ar: 'الجواب الصحيح', fr: 'Bonne réponse', en: 'Correct Answer');
  String get playing => _t(ar: 'يتم التشغيل...', fr: 'Lecture...', en: 'Playing...');
  String get tapToListen => _t(ar: 'اضغط للاستماع', fr: 'Appuyez pour écouter', en: 'Tap to listen');
  String get emptyInput =>
      _t(ar: 'يرجى كتابة إجابة', fr: 'Veuillez écrire une réponse', en: 'Please write an answer');

  // ── Result Screen ──
  String get quizComplete => _t(ar: 'اكتمل الاختبار!', fr: 'Quiz terminé !', en: 'Quiz Complete!');
  String get yourScore => _t(ar: 'نتيجتك', fr: 'Votre score', en: 'Your Score');
  String get excellent => _t(ar: 'ممتاز! 🎉', fr: 'Excellent ! 🎉', en: 'Excellent! 🎉');
  String get good => _t(ar: 'جيد جداً 👍', fr: 'Très bien 👍', en: 'Very good 👍');
  String get keepPracticing =>
      _t(ar: 'استمر في التدريب 💪', fr: 'Continuez à pratiquer 💪', en: 'Keep practicing 💪');
  String get questionNo => _t(ar: 'السؤال', fr: 'Question', en: 'Question');
  String get spoken => _t(ar: 'الرقم المنطوق', fr: 'Nombre énoncé', en: 'Spoken Number');
  String get yourAnswerShort => _t(ar: 'إجابتك', fr: 'Votre réponse', en: 'Your Answer');
  String get answer => _t(ar: 'الإجابة', fr: 'Réponse', en: 'Answer');
  String get restartQuiz => _t(ar: 'إعادة الاختبار', fr: 'Recommencer', en: 'Restart Quiz');
  String get backHome => _t(ar: 'الرئيسية', fr: 'Accueil', en: 'Home');
  String get detailsTitle =>
      _t(ar: 'تفاصيل الإجابات', fr: 'Détail des réponses', en: 'Answer Details');

  // ── History Screen ──
  String get noHistory =>
      _t(ar: 'لا يوجد سجل بعد', fr: 'Pas encore d\'historique', en: 'No history yet');
  String get clearHistory => _t(ar: 'مسح السجل', fr: "Effacer l'historique", en: 'Clear History');
  String get confirmClear => _t(
        ar: 'هل أنت متأكد من مسح كل السجل؟',
        fr: 'Voulez-vous effacer tout l\'historique ?',
        en: 'Are you sure you want to clear all history?',
      );
  String get cancel => _t(ar: 'إلغاء', fr: 'Annuler', en: 'Cancel');
  String get confirm => _t(ar: 'تأكيد', fr: 'Confirmer', en: 'Confirm');
  String get questions => _t(ar: 'أسئلة', fr: 'questions', en: 'questions');

  // ── Speed labels ──
  String get slow => _t(ar: 'بطيء', fr: 'Lent', en: 'Slow');
  String get normal => _t(ar: 'عادي', fr: 'Normal', en: 'Normal');
  String get fast => _t(ar: 'سريع', fr: 'Rapide', en: 'Fast');

  // ── Helper ──
  String _t({required String ar, required String fr, required String en}) {
    switch (_locale) {
      case AppLocale.arabic:
        return ar;
      case AppLocale.french:
        return fr;
      case AppLocale.english:
        return en;
    }
  }
}

// ── Provider ──────────────────────────────────────────────────────────────

/// Holds the current UI locale.
class LocaleNotifier extends StateNotifier<AppLocale> {
  LocaleNotifier() : super(AppLocale.arabic);

  void setLocale(AppLocale locale) => state = locale;
}

final localeProvider = StateNotifierProvider<LocaleNotifier, AppLocale>(
  (ref) => LocaleNotifier(),
);

/// Convenience provider that returns localized strings.
final stringsProvider = Provider<S>((ref) {
  final locale = ref.watch(localeProvider);
  return S._(locale);
});

/// Extension on WidgetRef for quick access.
extension StringsX on WidgetRef {
  S get s => read(stringsProvider);
}
