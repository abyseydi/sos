import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sos/ui/screens/home/homepage.dart';
import 'package:sos/ui/screens/home/languagepage.dart';
import 'package:sos/ui/screens/home/settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  AppLocale.code = prefs.getString('locale') ?? 'fr';
  runApp(const MyApp());
}

// ------------ i18n minimal ------------
class AppLocale {
  static String code = 'fr';
  static const supported = ['fr', 'en', 'wo'];

  static String s(String key) {
    final m = _strings[code] ?? _strings['fr']!;
    return m[key] ?? _strings['fr']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'fr': {
      'app.title': 'SOS Citoyen',
      'home.voice': 'Voice‑to‑Voice',
      'home.callPolice': 'Appeler la Police',
      'home.callGendarmerie': 'Appeler la Gendarmerie',
      'home.callFire': 'Appeler les Pompiers',
      'home.attach': 'Joindre la position (appel/SMS)',
      'home.speakHold': 'Maintenez pour parler',
      'home.speakNow': 'Parlez…',
      'v2v.prompt': 'Dites "police", "gendarmerie" ou "pompiers".',
      'v2v.notHeard': 'Je n\'ai pas entendu. Réessayez.',
      'v2v.unknown':
          'Je n\'ai pas compris. Voulez-vous la police, la gendarmerie ou les pompiers ?',
      'v2v.confirm':
          'Voulez-vous que j\'appelle la {who}? Dites "oui" pour confirmer ou "annuler".',
      'tts.confirm.call': 'Compris. J\'appelle la {who}',
      'tts.addLocation': ', je joindrai votre position.',
      'tts.sttNA': 'La reconnaissance vocale n\'est pas disponible.',
      'tts.callFail': 'Impossible d\'appeler. J\'ouvre l\'application SMS.',
      'tts.smsOk': 'Message prêt dans votre app SMS.',
      'tts.smsFail': 'Échec pour ouvrir l\'app SMS.',
      'nav.settings': 'Paramètres',
      'nav.help': 'Aide & Confidentialité',
      'nav.report': 'Rapport rapide',
      'nav.history': 'Historique',
      'nav.language': 'Langues',
      'settings.title': 'Paramètres',
      'settings.numbers': 'Numéros d\'urgence',
      'settings.police': 'Police',
      'settings.gend': 'Gendarmerie',
      'settings.fire': 'Sapeurs‑pompiers',
      'settings.attach': 'Joindre ma position à l\'appel/SMS',
      'settings.v2v': 'Mode Voice‑to‑Voice',
      'settings.tts': 'Vitesse de la voix',
      'settings.save': 'Enregistrer',
      'onb.title1': 'Un bouton. Une voix. De l\'aide.',
      'onb.body1':
          'Appelez la Police, la Gendarmerie ou les Pompiers d\'un geste — ou à la voix.',
      'onb.title2': 'Partage de position',
      'onb.body2':
          'Si vous l\'autorisez, votre position est jointe pour accélérer l\'intervention.',
      'onb.enableLocation': 'Activer la localisation',
      'onb.title3': 'Prêt en cas d\'urgence',
      'onb.body3':
          'Vous pouvez configurer les numéros et la vitesse de la voix dans les Paramètres.',
      'onb.start': 'Commencer',
      'help.title': 'Aide & Confidentialité',
      'help.faq1q': 'La voix est trop rapide, que faire ?',
      'help.faq1a': 'Réglez la vitesse dans Paramètres (0.45–0.60 recommandé).',
      'help.faq2q': 'L\'appel ne part pas ?',
      'help.faq2a':
          'Vérifiez les autorisations Téléphone et que le numéro est correct.',
      'help.privacy':
          'Confidentialité: pas de stockage audio; la position n\'est utilisée que si vous l\'activez.',
      'report.title': 'Rapport rapide',
      'report.category': 'Catégorie',
      'report.desc': 'Description (optionnel)',
      'report.attach': 'Joindre la position',
      'report.save': 'Enregistrer',
      'report.saved': 'Votre note est enregistrée.',
      'history.title': 'Historique local',
      'history.empty': 'Aucun élément pour le moment.',
      'history.clear': 'Tout effacer',
      'lang.title': 'Langues',
      'lang.fr': 'Français',
      'lang.en': 'Anglais',
      'lang.wo': 'Wolof',
    },
    'en': {
      'app.title': 'SOS Citizen',
      'home.voice': 'Voice‑to‑Voice',
      'home.callPolice': 'Call the Police',
      'home.callGendarmerie': 'Call the Gendarmerie',
      'home.callFire': 'Call Fire Brigade',
      'home.attach': 'Attach location (call/SMS)',
      'home.speakHold': 'Hold to speak',
      'home.speakNow': 'Speak…',
      'v2v.prompt': 'Say "police", "gendarmerie" or "fire".',
      'v2v.notHeard': 'I didn\'t hear. Try again.',
      'v2v.unknown': 'I didn\'t understand. Police, Gendarmerie or Fire?',
      'v2v.confirm': 'Call the {who}? Say "yes" to confirm or "cancel".',
      'tts.confirm.call': 'Got it. Calling the {who}',
      'tts.addLocation': ', I will attach your location.',
      'tts.sttNA': 'Speech recognition not available.',
      'tts.callFail': 'Unable to call. Opening SMS.',
      'tts.smsOk': 'Message ready in your SMS app.',
      'tts.smsFail': 'Failed to open the SMS app.',
      'nav.settings': 'Settings',
      'nav.help': 'Help & Privacy',
      'nav.report': 'Quick report',
      'nav.history': 'History',
      'nav.language': 'Languages',
      'settings.title': 'Settings',
      'settings.numbers': 'Emergency numbers',
      'settings.police': 'Police',
      'settings.gend': 'Gendarmerie',
      'settings.fire': 'Fire brigade',
      'settings.attach': 'Attach my location to call/SMS',
      'settings.v2v': 'Voice‑to‑Voice mode',
      'settings.tts': 'Voice speed',
      'settings.save': 'Save',
      'onb.title1': 'One button. One voice. Help.',
      'onb.body1': 'Call Police, Gendarmerie or Fire by tap — or by voice.',
      'onb.title2': 'Location sharing',
      'onb.body2':
          'If you allow, your location is attached to help responders.',
      'onb.enableLocation': 'Enable location',
      'onb.title3': 'Ready for emergencies',
      'onb.body3': 'Configure numbers and voice speed in Settings.',
      'onb.start': 'Start',
      'help.title': 'Help & Privacy',
      'help.faq1q': 'Voice too fast?',
      'help.faq1a': 'Adjust speed in Settings (0.45–0.60 recommended).',
      'help.faq2q': 'Call not starting?',
      'help.faq2a': 'Check Phone permissions and the numbers.',
      'help.privacy':
          'Privacy: no audio stored; location only if you enable it.',
      'report.title': 'Quick report',
      'report.category': 'Category',
      'report.desc': 'Description (optional)',
      'report.attach': 'Attach location',
      'report.save': 'Save',
      'report.saved': 'Your note is saved.',
      'history.title': 'Local history',
      'history.empty': 'No items yet.',
      'history.clear': 'Clear all',
      'lang.title': 'Languages',
      'lang.fr': 'French',
      'lang.en': 'English',
      'lang.wo': 'Wolof',
    },
    'wo': {
      'app.title': 'SOS Citoyen',
      'home.voice': 'Voice‑to‑Voice',
      'home.callPolice': 'Wóólé polis bi',
      'home.callGendarmerie': 'Wóólé jandarmëri bi',
      'home.callFire': 'Wóólé pompiyëër yi',
      'home.attach': 'Yokk seen berab (telefoon/SMS)',
      'home.speakHold': 'Rëy ngir wax',
      'home.speakNow': 'Waxal…',
      'v2v.prompt': 'Wax “polis”, “jandarmëri” walla “pompiyëër”.',
      'v2v.notHeard': 'Dégguma. Jéemaatal.',
      'v2v.unknown': 'Xamuma li nga wax. Polis, Jandarmëri walla Pompiyëër?',
      'v2v.confirm':
          'Ndax nu wóólé {who}? Nee “waaw” ngir dëggal walla “bayyi”.',
      'tts.confirm.call': 'Dëgg naa. Dinaa wóólé {who}',
      'tts.addLocation': ', dinaa yokk seen berab.',
      'tts.sttNA': 'Dëggal lu ubbeeku ci wax bi amul.',
      'tts.callFail': 'Mënul wóólé. Dinaa ubbi SMS.',
      'tts.smsOk': 'Bataaxal bi pare na ci sa app SMS.',
      'tts.smsFail': 'Mënula ubbi app SMS.',
      'nav.settings': 'Tannéef',
      'nav.help': 'Ndimbal & Sutura',
      'nav.report': 'Rapoŋ bu gaaw',
      'nav.history': 'Jaar jaar',
      'nav.language': 'Làng',
      'settings.title': 'Tannéef',
      'settings.numbers': 'Nomburu ndimbal yi',
      'settings.police': 'Polis',
      'settings.gend': 'Jandarmëri',
      'settings.fire': 'Pompiyëër',
      'settings.attach': 'Yokk sama berab ci telefoon/SMS',
      'settings.v2v': 'Anam Voice‑to‑Voice',
      'settings.tts': 'Gaaw-góor gi',
      'settings.save': 'Aar',
      'onb.title1': 'Butoŋ benn. Baat benn. Ndimbal.',
      'onb.body1':
          'Wóólé Polis, Jandarmëri walla Pompiyëër ak benn tuuti — walla ci baat.',
      'onb.title2': 'Berab',
      'onb.body2': 'Soo mayee, sa berab dinaa yokku ngir ndimbal gaaw.',
      'onb.enableLocation': 'Suqali berab',
      'onb.title3': 'Pare ngir lu jamono',
      'onb.body3': 'Man nga toppu nomburu yi ak gaaw-góor gi ci Tannéef.',
      'onb.start': 'Dugal',
      'help.title': 'Ndimbal & Sutura',
      'help.faq1q': 'Baat bi gaawa na lóolu?',
      'help.faq1a': 'Toppal ci Tannéef (0.45–0.60).',
      'help.faq2q': 'Wóólé bi du dem?',
      'help.faq2a': 'Seetal ndigal yu telefoon ak nomburu yi.',
      'help.privacy':
          'Sutura: duñu aar sa baat; berab bi day yokku sooy maye rekk.',
      'report.title': 'Rapoŋ bu gaaw',
      'report.category': 'Taxawaay',
      'report.desc': 'Nettali (falwu)',
      'report.attach': 'Yokk berab',
      'report.save': 'Aar',
      'report.saved': 'Sa nettali aaru na.',
      'history.title': 'Jaar jaar',
      'history.empty': 'Amul dara leegi.',
      'history.clear': 'Mabb lépp',
      'lang.title': 'Làng',
      'lang.fr': 'Français',
      'lang.en': 'Anglais',
      'lang.wo': 'Wolof',
    },
  };
}

String tr(String key) => AppLocale.s(key);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const EntryGate(),
      // routes: {
      //   '/': (_) => const EntryGate(),
      //   '/settings': (_) => const SettingsScreen(),
      //   '/onboarding': (_) => const OnboardingScreen(),
      //   '/help': (_) => const HelpScreen(),
      //   '/report': (_) => const ReportScreen(),
      //   '/history': (_) => const HistoryScreen(),
      //   '/lang': (_) => const LanguageScreen(),
      // },
    );
  }
}

// Decide first screen based on onboarding
class EntryGate extends StatelessWidget {
  const EntryGate({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AppPrefs.getOnboardingSeen(),
      builder: (ctx, snap) {
        if (!snap.hasData)
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        if (snap.data == true) return const HomeScreen();
        return const OnboardingScreen();
      },
    );
  }
}
