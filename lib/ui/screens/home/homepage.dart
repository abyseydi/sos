// lib/main.dart
// SOS Citoyen — Voice-to-Voice (PTT + STT → TTS → Appel/SMS + GPS)
// Tout est déclaré dans cette unique page.

import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/languagepage.dart';
import 'package:sos/ui/screens/home/settings.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';

// void main() => runApp(const SosCitoyenApp());

// // ---- Enums ----
// enum EmergencyIntent { police, gendarmerie, pompiers, unknown }

// enum ConversationState { idle, askingTarget, awaitingConfirm }

// class SosCitoyenApp extends StatelessWidget {
//   const SosCitoyenApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'SOS Citoyen',
//       theme: ThemeData(
//         brightness: Brightness.light,
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE84143)),
//         useMaterial3: true,
//       ),
//       darkTheme: ThemeData(
//         brightness: Brightness.dark,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color(0xFF25509D),
//           brightness: Brightness.dark,
//         ),
//         useMaterial3: true,
//       ),
//       themeMode: ThemeMode.system,
//       home: const HomeScreen(),
//     );
//   }
// }

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   // ---- Services ----
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _tts = FlutterTts();

//   // ---- UI state ----
//   bool _listening = false;
//   String _lastText = '';

//   // ---- Numéros d'urgence (configurables) ----
//   String policeNumber = '17'; // ⚠️ à adapter
//   String gendarmerieNumber = '000';
//   String pompiersNumber = '18'; // ⚠️ à adapter

//   // ---- Options ----
//   bool attachGPS = true; // joindre la position
//   bool voiceToVoice = true; // bouton Voice-to-Voice visible
//   double ttsRate = 0.50; // vitesse de la voix (lent et audible)

//   // ---- Dialogue Voice-to-Voice ----
//   ConversationState _conv = ConversationState.idle;
//   String? _pendingLabel; // police/gendarmerie/sapeurs-pompiers
//   String? _pendingNumber; // numéro associé

//   @override
//   void initState() {
//     super.initState();
//     _initTts();
//   }

//   Future<void> _initTts() async {
//     await _tts.setLanguage('fr-FR');
//     await _tts.setSpeechRate(ttsRate);
//     await _tts.setPitch(1.0);
//     await _tts.setVolume(1.0);
//     await _tts.awaitSpeakCompletion(true); // attend la fin avant de continuer
//   }

//   // ---- PTT (push-to-talk) ----
//   Future<void> _startListen() async {
//     final hasSpeech = await _speech.initialize(
//       onStatus: (s) => debugPrint('STT status: $s'),
//       onError: (e) => debugPrint('STT error: $e'),
//     );
//     if (!hasSpeech) {
//       await _speakAndWait("La reconnaissance vocale n'est pas disponible.");
//       return;
//     }
//     setState(() => _listening = true);
//     await _speech.listen(
//       localeId: 'fr_FR',
//       onResult: (res) {
//         setState(() => _lastText = res.recognizedWords);
//         if (res.finalResult) {
//           _onTranscript(_lastText);
//           _stopListen();
//         }
//       },
//     );
//   }

//   Future<void> _stopListen() async {
//     await _speech.stop();
//     setState(() => _listening = false);
//   }

//   Future<void> _speakAndWait(String text) async {
//     await _tts.stop();
//     await _tts.speak(text);
//   }

//   // ---- Intent naïf ----
//   EmergencyIntent _classify(String text) {
//     final t = text.toLowerCase();
//     final policeKeys = [
//       'police',
//       'agression',
//       'vol',
//       'attaque',
//       'violence',
//       'braquage',
//       'violation',
//       'kollere',
//       'assault',
//       'robbery',
//     ];
//     final gendKeys = [
//       'gendarme',
//       'gendarmerie',
//       'route',
//       'accident',
//       'controle',
//       'barrages',
//       'escorte',
//     ];
//     final pompKeys = [
//       'pompier',
//       'pompiers',
//       'incendie',
//       'feu',
//       'brule',
//       'brûle',
//       'explosion',
//       'gaz',
//       'fumée',
//       'samu',
//       'secours',
//       'evacuation',
//       'blessé',
//       'malade',
//       'urgence médicale',
//     ];
//     bool any(List<String> keys) => keys.any((k) => t.contains(k));
//     if (any(pompKeys)) return EmergencyIntent.pompiers;
//     if (any(gendKeys)) return EmergencyIntent.gendarmerie;
//     if (any(policeKeys)) return EmergencyIntent.police;
//     if (t.contains('accident'))
//       return EmergencyIntent.pompiers; // secours par défaut
//     return EmergencyIntent.unknown;
//   }

//   // ---- Localisation ----
//   Future<Position?> _getPosition() async {
//     if (!attachGPS) return null;
//     final status = await Permission.location.request();
//     if (!status.isGranted) return null;
//     return Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//   }

//   // ---- Appel & SMS ----
//   Future<void> _callNumber(String number) async {
//     final tel = Uri(scheme: 'tel', path: number.replaceAll(RegExp(r'\s+'), ''));
//     try {
//       final ok = await launchUrl(tel, mode: LaunchMode.externalApplication);
//       if (!ok) throw 'dialer failed';
//     } catch (_) {
//       await _speakAndWait("Impossible d'appeler. J'ouvre l'application SMS.");
//       await _sendFallbackSms(number);
//     }
//   }

//   Future<void> _sendFallbackSms(String number) async {
//     final pos = await _getPosition();
//     final ts = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
//     String body = 'SOS citoyen — urgence à $ts.';
//     if (pos != null) {
//       body += ' Localisation: ${pos.latitude}, ${pos.longitude}';
//       body += ' https://maps.google.com/?q=${pos.latitude},${pos.longitude}';
//     }
//     final sms = Uri(
//       scheme: Platform.isIOS ? 'sms' : 'smsto',
//       path: number.replaceAll(RegExp(r'\s+'), ''),
//       queryParameters: {'body': body},
//     );
//     final ok = await launchUrl(sms, mode: LaunchMode.externalApplication);
//     await _speakAndWait(
//       ok ? "Message prêt dans votre app SMS." : "Échec pour ouvrir l'app SMS.",
//     );
//   }

//   // ---- PTT transcript ----
//   Future<void> _onTranscript(String text) async {
//     final intent = _classify(text);
//     switch (intent) {
//       case EmergencyIntent.police:
//         await _confirmAndCall('police', policeNumber);
//         break;
//       case EmergencyIntent.gendarmerie:
//         await _confirmAndCall('gendarmerie', gendarmerieNumber);
//         break;
//       case EmergencyIntent.pompiers:
//         await _confirmAndCall('sapeurs-pompiers', pompiersNumber);
//         break;
//       case EmergencyIntent.unknown:
//         await _speakAndWait(
//           "Je n'ai pas compris. Appuyez sur un bouton ou réessayez.",
//         );
//         break;
//     }
//   }

//   Future<void> _confirmAndCall(String label, String number) async {
//     final pos = await _getPosition();
//     String msg = 'Compris. J\'appelle la $label';
//     if (pos != null) msg += ', je joindrai votre position.';
//     await _speakAndWait(msg);
//     await Future.delayed(const Duration(milliseconds: 300));
//     await _callNumber(number);
//   }

//   // ---- Voice-to-Voice helpers ----
//   Future<String?> _listenOnce({
//     Duration timeout = const Duration(seconds: 5),
//   }) async {
//     String? heard;
//     if (_speech.isListening) await _speech.stop();
//     final inited = await _speech.initialize(
//       onStatus: (s) => debugPrint('V2V status: $s'),
//       onError: (e) => debugPrint('V2V error: $e'),
//     );
//     if (!inited) return null;

//     final completer = Completer<String?>();
//     final timer = Timer(timeout, () async {
//       if (_speech.isListening) await _speech.stop();
//       if (!completer.isCompleted) completer.complete(heard);
//     });

//     await _speech.listen(
//       localeId: 'fr_FR',
//       partialResults: false,
//       onResult: (res) {
//         if (res.finalResult) {
//           heard = res.recognizedWords.trim();
//           timer.cancel();
//           if (!completer.isCompleted) completer.complete(heard);
//         }
//       },
//     );

//     final out = await completer.future;
//     await _speech.stop();
//     return (out != null && out.isNotEmpty) ? out : null;
//   }

//   bool _isYes(String t) {
//     final x = t.toLowerCase();
//     return x.contains('oui') || x.contains('yes') || x.contains('waaw');
//   }

//   bool _isNo(String t) {
//     final x = t.toLowerCase();
//     return x.contains('non') ||
//         x.contains('no') ||
//         x.contains('déedéet') ||
//         x.contains('deedeet');
//   }

//   Future<void> _startVoiceToVoiceFlow() async {
//     _conv = ConversationState.askingTarget;
//     await _speakAndWait('Dites "police", "gendarmerie" ou "pompiers".');
//     final first = await _listenOnce();
//     if (first == null) {
//       _conv = ConversationState.idle;
//       await _speakAndWait('Je n\'ai pas entendu. Réessayez.');
//       return;
//     }

//     final intent = _classify(first);
//     switch (intent) {
//       case EmergencyIntent.police:
//         _pendingLabel = 'police';
//         _pendingNumber = policeNumber;
//         break;
//       case EmergencyIntent.gendarmerie:
//         _pendingLabel = 'gendarmerie';
//         _pendingNumber = gendarmerieNumber;
//         break;
//       case EmergencyIntent.pompiers:
//         _pendingLabel = 'sapeurs-pompiers';
//         _pendingNumber = pompiersNumber;
//         break;
//       case EmergencyIntent.unknown:
//         await _speakAndWait(
//           'Je n\'ai pas compris. Voulez-vous la police, la gendarmerie ou les pompiers ?',
//         );
//         final retry = await _listenOnce();
//         if (retry == null) {
//           _conv = ConversationState.idle;
//           return;
//         }
//         final i2 = _classify(retry);
//         if (i2 == EmergencyIntent.unknown) {
//           _conv = ConversationState.idle;
//           await _speakAndWait('Annulé.');
//           return;
//         }
//         if (i2 == EmergencyIntent.police) {
//           _pendingLabel = 'police';
//           _pendingNumber = policeNumber;
//         }
//         if (i2 == EmergencyIntent.gendarmerie) {
//           _pendingLabel = 'gendarmerie';
//           _pendingNumber = gendarmerieNumber;
//         }
//         if (i2 == EmergencyIntent.pompiers) {
//           _pendingLabel = 'sapeurs-pompiers';
//           _pendingNumber = pompiersNumber;
//         }
//         break;
//     }

//     if (_pendingLabel == null || _pendingNumber == null) {
//       _conv = ConversationState.idle;
//       return;
//     }

//     _conv = ConversationState.awaitingConfirm;
//     await _speakAndWait(
//       'Voulez-vous que j\'appelle la ${_pendingLabel}? Dites "oui" pour confirmer ou "annuler".',
//     );
//     final conf = await _listenOnce(timeout: const Duration(seconds: 4));
//     if (conf != null && _isNo(conf)) {
//       _conv = ConversationState.idle;
//       await _speakAndWait('Annulé.');
//       return;
//     }
//     if (conf == null || _isYes(conf)) {
//       final label = _pendingLabel!;
//       final number = _pendingNumber!;
//       _conv = ConversationState.idle;
//       _pendingLabel = null;
//       _pendingNumber = null;
//       await _confirmAndCall(label, number);
//       return;
//     }
//     _conv = ConversationState.idle;
//     await _speakAndWait('Je n\'ai pas compris. Annulé.');
//   }

//   // ---- UI ----
//   Widget _bigAction({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//     Color? color,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(24),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(24),
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: color != null
//                 ? [color.withOpacity(.9), color]
//                 : [const Color(0xFFE84143), const Color(0xFFB21F2D)],
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(.25),
//               blurRadius: 16,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 28, color: Colors.white),
//             const SizedBox(width: 12),
//             Text(
//               label,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final h = MediaQuery.of(context).size.height;
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('SOS Citoyen'),
//         actions: [
//           IconButton(
//             onPressed: _openSettings,
//             icon: const Icon(Icons.settings),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             SizedBox(height: h * .02),
//             // Bouton PTT central
//             Expanded(
//               child: Center(
//                 child: GestureDetector(
//                   onLongPressStart: (_) => _startListen(),
//                   onLongPressEnd: (_) => _stopListen(),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     width: _listening ? 220 : 180,
//                     height: _listening ? 220 : 180,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       gradient: RadialGradient(
//                         colors: [
//                           _listening
//                               ? const Color(0xFF25509D)
//                               : const Color(0xFFE84143),
//                           _listening
//                               ? const Color(0xFF99CFBD)
//                               : const Color(0xFFB21F2D),
//                         ],
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(.25),
//                           blurRadius: 24,
//                           spreadRadius: _listening ? 4 : 1,
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             _listening ? Icons.mic : Icons.mic_none,
//                             color: Colors.white,
//                             size: 56,
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             _listening ? 'Parlez…' : 'Maintenez pour parler',
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             if (_lastText.isNotEmpty)
//               Text('Vous avez dit : "$_lastText"', textAlign: TextAlign.center),
//             const SizedBox(height: 8),

//             // Voice-to-Voice
//             if (voiceToVoice)
//               _bigAction(
//                 icon: Icons.record_voice_over,
//                 label: 'Voice-to-Voice',
//                 onTap: _startVoiceToVoiceFlow,
//                 color: const Color(0xFF2E7D32),
//               ),
//             if (voiceToVoice) const SizedBox(height: 12),

//             // Actions rapides
//             _bigAction(
//               icon: Icons.local_police,
//               label: 'Appeler la Police',
//               onTap: () => _confirmAndCall('police', policeNumber),
//             ),
//             const SizedBox(height: 12),
//             _bigAction(
//               icon: Icons.shield,
//               label: 'Appeler la Gendarmerie',
//               onTap: () => _confirmAndCall('gendarmerie', gendarmerieNumber),
//               color: const Color(0xFF25509D),
//             ),
//             const SizedBox(height: 12),
//             _bigAction(
//               icon: Icons.local_fire_department,
//               label: 'Appeler les Pompiers',
//               onTap: () => _confirmAndCall('sapeurs-pompiers', pompiersNumber),
//               color: const Color(0xFFE67E22),
//             ),
//             const SizedBox(height: 16),

//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Switch(
//                   value: attachGPS,
//                   onChanged: (v) => setState(() => attachGPS = v),
//                 ),
//                 const SizedBox(width: 6),
//                 const Text('Joindre la position (appel/SMS)'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---- Navigation ----
//   void _openSettings() async {
//     final res = await Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => SettingsScreen(
//           police: policeNumber,
//           gendarmerie: gendarmerieNumber,
//           pompiers: pompiersNumber,
//           attachGPS: attachGPS,
//           voiceToVoice: voiceToVoice,
//           ttsRate: ttsRate,
//         ),
//       ),
//     );
//     if (res is Map) {
//       setState(() {
//         policeNumber = res['police'] ?? policeNumber;
//         gendarmerieNumber = res['gendarmerie'] ?? gendarmerieNumber;
//         pompiersNumber = res['pompiers'] ?? pompiersNumber;
//         attachGPS = res['attachGPS'] ?? attachGPS;
//         voiceToVoice = res['voiceToVoice'] ?? voiceToVoice;
//         ttsRate = (res['ttsRate'] as double?) ?? ttsRate;
//         _tts.setSpeechRate(ttsRate); // appliquer nouvelle vitesse
//       });
//     }
//   }
// }

// class SettingsScreen extends StatefulWidget {
//   final String police;
//   final String gendarmerie;
//   final String pompiers;
//   final bool attachGPS;
//   final bool voiceToVoice;
//   final double ttsRate;
//   const SettingsScreen({
//     super.key,
//     required this.police,
//     required this.gendarmerie,
//     required this.pompiers,
//     required this.attachGPS,
//     required this.voiceToVoice,
//     required this.ttsRate,
//   });

//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }

// class _SettingsScreenState extends State<SettingsScreen> {
//   late TextEditingController policeC;
//   late TextEditingController gendarC;
//   late TextEditingController pompC;
//   late bool attachGPS;
//   late bool voice2Voice;
//   late double ttsRate;

//   @override
//   void initState() {
//     policeC = TextEditingController(text: widget.police);
//     gendarC = TextEditingController(text: widget.gendarmerie);
//     pompC = TextEditingController(text: widget.pompiers);
//     attachGPS = widget.attachGPS;
//     voice2Voice = widget.voiceToVoice;
//     ttsRate = widget.ttsRate;
//     super.initState();
//   }

//   @override
//   void dispose() {
//     policeC.dispose();
//     gendarC.dispose();
//     pompC.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Paramètres')),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           const Text(
//             'Numéros d\'urgence',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: policeC,
//             keyboardType: TextInputType.phone,
//             decoration: const InputDecoration(labelText: 'Police'),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: gendarC,
//             keyboardType: TextInputType.phone,
//             decoration: const InputDecoration(labelText: 'Gendarmerie'),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: pompC,
//             keyboardType: TextInputType.phone,
//             decoration: const InputDecoration(labelText: 'Sapeurs-pompiers'),
//           ),
//           const SizedBox(height: 18),
//           Row(
//             children: [
//               Switch(
//                 value: attachGPS,
//                 onChanged: (v) => setState(() => attachGPS = v),
//               ),
//               const SizedBox(width: 6),
//               const Text('Joindre ma position à l\'appel/SMS'),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Switch(
//                 value: voice2Voice,
//                 onChanged: (v) => setState(() => voice2Voice = v),
//               ),
//               const SizedBox(width: 6),
//               const Flexible(
//                 child: Text('Mode Voice-to-Voice (dialogue mains libres)'),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           const Text('Vitesse de la voix'),
//           Slider(
//             value: ttsRate,
//             min: 0.30,
//             max: 1.00,
//             divisions: 14,
//             label: ttsRate.toStringAsFixed(2),
//             onChanged: (v) => setState(() => ttsRate = v),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: () {
//               Navigator.of(context).pop({
//                 'police': policeC.text.trim(),
//                 'gendarmerie': gendarC.text.trim(),
//                 'pompiers': pompC.text.trim(),
//                 'attachGPS': attachGPS,
//                 'voiceToVoice': voice2Voice,
//                 'ttsRate': ttsRate,
//               });
//             },
//             icon: const Icon(Icons.save),
//             label: const Text('Enregistrer'),
//           ),
//         ],
//       ),
//     );
//   }
// }
// lib/main.dart
// SOS Citoyen — Version avancée (6–7 pages)
// Routes: '/', '/settings', '/onboarding', '/help', '/report', '/history', '/lang'
// Inclut: Home + Paramètres + Onboarding + Aide/Conf + Rapport rapide + Historique local + Langues (optionnel)
// Conserve le MVP (PTT + STT → TTS → Appel/SMS + GPS + Voice-to-Voice)
// lib/main.dart
// SOS Citoyen — Version avancée (6–7 pages)
// Routes: '/', '/settings', '/onboarding', '/help', '/report', '/history', '/lang'
// Inclut: Home + Paramètres + Onboarding + Aide/Conf + Rapport rapide + Historique local + Langues (optionnel)
// Conserve le MVP (PTT + STT → TTS → Appel/SMS + GPS + Voice-to-Voice)

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

// ------------ Storage helpers ------------
class AppPrefs {
  static Future<SharedPreferences> get _p async =>
      SharedPreferences.getInstance();
  static Future<bool> getOnboardingSeen() async =>
      (await _p).getBool('onb_seen') ?? false;
  static Future<void> setOnboardingSeen() async =>
      (await _p).setBool('onb_seen', true);

  static Future<Map<String, dynamic>> loadSettings() async {
    final p = await _p;
    return {
      'police': p.getString('police') ?? '17',
      'gend': p.getString('gend') ?? '000',
      'fire': p.getString('fire') ?? '18',
      'attach': p.getBool('attach') ?? true,
      'v2v': p.getBool('v2v') ?? true,
      'ttsRate': p.getDouble('ttsRate') ?? 0.50,
      'locale': p.getString('locale') ?? 'fr',
    };
  }

  static Future<void> saveSettings(Map<String, dynamic> m) async {
    final p = await _p;
    if (m.containsKey('police')) await p.setString('police', m['police']);
    if (m.containsKey('gend')) await p.setString('gend', m['gend']);
    if (m.containsKey('fire')) await p.setString('fire', m['fire']);
    if (m.containsKey('attach')) await p.setBool('attach', m['attach']);
    if (m.containsKey('v2v')) await p.setBool('v2v', m['v2v']);
    if (m.containsKey('ttsRate')) await p.setDouble('ttsRate', m['ttsRate']);
    if (m.containsKey('locale')) await p.setString('locale', m['locale']);
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final p = await _p;
    final raw = p.getString('history') ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list;
  }

  static Future<void> addHistory(Map<String, dynamic> item) async {
    final p = await _p;
    final list = await getHistory();
    list.insert(0, item);
    await p.setString('history', jsonEncode(list));
  }

  static Future<void> clearHistory() async {
    final p = await _p;
    await p.remove('history');
  }
}

// ------------ Enums core ------------
enum EmergencyIntent { police, gendarmerie, pompiers, unknown }

enum ConversationState { idle, askingTarget, awaitingConfirm }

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

// ------------ HOME --------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Services
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  // UI state
  bool _listening = false;
  String _lastText = '';

  // Settings
  String policeNumber = '17';
  String gendarmerieNumber = '000';
  String pompiersNumber = '18';
  bool attachGPS = true;
  bool voiceToVoice = true;
  double ttsRate = 0.50;

  // V2V
  ConversationState _conv = ConversationState.idle;
  String? _pendingLabel;
  String? _pendingNumber;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final m = await AppPrefs.loadSettings();
    setState(() {
      policeNumber = m['police'];
      gendarmerieNumber = m['gend'];
      pompiersNumber = m['fire'];
      attachGPS = m['attach'];
      voiceToVoice = m['v2v'];
      ttsRate = m['ttsRate'];
    });
    await _initTts();
  }

  Future<void> _initTts() async {
    // map de langue → code TTS basique
    final langCode = AppLocale.code == 'en'
        ? 'en-US'
        : 'fr-FR'; // Wolof non garanti → fr-FR fallback
    await _tts.setLanguage(langCode);
    await _tts.setSpeechRate(ttsRate);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
  }

  // ---- PTT ----
  Future<void> _startListen() async {
    final hasSpeech = await _speech.initialize(
      onStatus: (s) => debugPrint('STT status: $s'),
      onError: (e) => debugPrint('STT error: $e'),
    );
    if (!hasSpeech) {
      await _speakAndWait(tr('tts.sttNA'));
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: AppLocale.code == 'en' ? 'en_US' : 'fr_FR',
      onResult: (res) {
        setState(() => _lastText = res.recognizedWords);
        if (res.finalResult) {
          _onTranscript(_lastText);
          _stopListen();
        }
      },
    );
  }

  Future<void> _stopListen() async {
    await _speech.stop();
    setState(() => _listening = false);
  }

  Future<void> _speakAndWait(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  // Intent naïf
  EmergencyIntent _classify(String text) {
    final t = text.toLowerCase();
    final policeKeys = [
      'police',
      'agression',
      'vol',
      'attaque',
      'violence',
      'braquage',
      'violation',
      'assault',
      'robbery',
    ];
    final gendKeys = [
      'gendarme',
      'gendarmerie',
      'route',
      'accident',
      'controle',
      'barrages',
      'escorte',
    ];
    final pompKeys = [
      'pompier',
      'pompiers',
      'incendie',
      'feu',
      'brule',
      'brûle',
      'explosion',
      'gaz',
      'fumée',
      'samu',
      'secours',
      'evacuation',
      'blessé',
      'malade',
      'urgence médicale',
    ];
    bool any(List<String> k) => k.any((w) => t.contains(w));
    if (any(pompKeys)) return EmergencyIntent.pompiers;
    if (any(gendKeys)) return EmergencyIntent.gendarmerie;
    if (any(policeKeys)) return EmergencyIntent.police;
    if (t.contains('accident')) return EmergencyIntent.pompiers;
    return EmergencyIntent.unknown;
  }

  // Location
  Future<Position?> _getPosition() async {
    if (!attachGPS) return null;
    final status = await Permission.location.request();
    if (!status.isGranted) return null;
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // Call & SMS
  Future<void> _callNumber(String number) async {
    final tel = Uri(scheme: 'tel', path: number.replaceAll(RegExp(r'\s+'), ''));
    try {
      final ok = await launchUrl(tel, mode: LaunchMode.externalApplication);
      if (!ok) throw 'dialer failed';
    } catch (_) {
      await _speakAndWait(tr('tts.callFail'));
      await _sendFallbackSms(number);
    }
  }

  Future<void> _sendFallbackSms(String number) async {
    final pos = await _getPosition();
    final ts = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    String body = 'SOS citoyen — urgence à $ts.';
    if (pos != null) {
      body +=
          ' ${pos.latitude}, ${pos.longitude} https://maps.google.com/?q=${pos.latitude},${pos.longitude}';
    }
    final sms = Uri(
      scheme: Platform.isIOS ? 'sms' : 'smsto',
      path: number.replaceAll(RegExp(r'\s+'), ''),
      queryParameters: {'body': body},
    );
    final ok = await launchUrl(sms, mode: LaunchMode.externalApplication);
    await _speakAndWait(ok ? tr('tts.smsOk') : tr('tts.smsFail'));
  }

  Future<void> _onTranscript(String text) async {
    final intent = _classify(text);
    switch (intent) {
      case EmergencyIntent.police:
        await _confirmAndCall('police', policeNumber);
        break;
      case EmergencyIntent.gendarmerie:
        await _confirmAndCall('gendarmerie', gendarmerieNumber);
        break;
      case EmergencyIntent.pompiers:
        await _confirmAndCall('sapeurs‑pompiers', pompiersNumber);
        break;
      case EmergencyIntent.unknown:
        await _speakAndWait(tr('v2v.unknown'));
        break;
    }
  }

  Future<void> _confirmAndCall(String label, String number) async {
    final pos = await _getPosition();
    String msg = tr('tts.confirm.call').replaceFirst('{who}', label);
    if (pos != null) msg += tr('tts.addLocation');
    await _speakAndWait(msg);
    await Future.delayed(const Duration(milliseconds: 300));
    await _callNumber(number);

    // Historiser une action d'appel
    await AppPrefs.addHistory({
      'type': 'call',
      'target': label,
      'number': number,
      'ts': DateTime.now().toIso8601String(),
      'lat': pos?.latitude,
      'lon': pos?.longitude,
    });
  }

  // V2V helpers
  Future<String?> _listenOnce({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    String? heard;
    if (_speech.isListening) await _speech.stop();
    final inited = await _speech.initialize(
      onStatus: (s) => debugPrint('V2V status: $s'),
      onError: (e) => debugPrint('V2V error: $e'),
    );
    if (!inited) return null;
    final completer = Completer<String?>();
    final timer = Timer(timeout, () async {
      if (_speech.isListening) await _speech.stop();
      if (!completer.isCompleted) completer.complete(heard);
    });
    await _speech.listen(
      localeId: AppLocale.code == 'en' ? 'en_US' : 'fr_FR',
      partialResults: false,
      onResult: (res) {
        if (res.finalResult) {
          heard = res.recognizedWords.trim();
          timer.cancel();
          if (!completer.isCompleted) completer.complete(heard);
        }
      },
    );
    final out = await completer.future;
    await _speech.stop();
    return (out != null && out.isNotEmpty) ? out : null;
  }

  bool _isYes(String t) {
    final x = t.toLowerCase();
    return x.contains('oui') || x.contains('yes') || x.contains('waaw');
  }

  bool _isNo(String t) {
    final x = t.toLowerCase();
    return x.contains('non') ||
        x.contains('no') ||
        x.contains('déedéet') ||
        x.contains('deedeet');
  }

  Future<void> _startVoiceToVoiceFlow() async {
    _conv = ConversationState.askingTarget;
    await _speakAndWait(tr('v2v.prompt'));
    final first = await _listenOnce();
    if (first == null) {
      _conv = ConversationState.idle;
      await _speakAndWait(tr('v2v.notHeard'));
      return;
    }

    final intent = _classify(first);
    switch (intent) {
      case EmergencyIntent.police:
        _pendingLabel = 'police';
        _pendingNumber = policeNumber;
        break;
      case EmergencyIntent.gendarmerie:
        _pendingLabel = 'gendarmerie';
        _pendingNumber = gendarmerieNumber;
        break;
      case EmergencyIntent.pompiers:
        _pendingLabel = 'sapeurs‑pompiers';
        _pendingNumber = pompiersNumber;
        break;
      case EmergencyIntent.unknown:
        await _speakAndWait(tr('v2v.unknown'));
        final retry = await _listenOnce();
        if (retry == null) {
          _conv = ConversationState.idle;
          return;
        }
        final i2 = _classify(retry);
        if (i2 == EmergencyIntent.unknown) {
          _conv = ConversationState.idle;
          await _speakAndWait('Annulé.');
          return;
        }
        if (i2 == EmergencyIntent.police) {
          _pendingLabel = 'police';
          _pendingNumber = policeNumber;
        }
        if (i2 == EmergencyIntent.gendarmerie) {
          _pendingLabel = 'gendarmerie';
          _pendingNumber = gendarmerieNumber;
        }
        if (i2 == EmergencyIntent.pompiers) {
          _pendingLabel = 'sapeurs‑pompiers';
          _pendingNumber = pompiersNumber;
        }
        break;
    }

    if (_pendingLabel == null || _pendingNumber == null) {
      _conv = ConversationState.idle;
      return;
    }
    _conv = ConversationState.awaitingConfirm;
    await _speakAndWait(
      tr('v2v.confirm').replaceFirst('{who}', _pendingLabel!),
    );
    final conf = await _listenOnce(timeout: const Duration(seconds: 4));
    if (conf != null && _isNo(conf)) {
      _conv = ConversationState.idle;
      await _speakAndWait('Annulé.');
      return;
    }
    if (conf == null || _isYes(conf)) {
      final label = _pendingLabel!;
      final number = _pendingNumber!;
      _conv = ConversationState.idle;
      _pendingLabel = null;
      _pendingNumber = null;
      await _confirmAndCall(label, number);
      return;
    }
    _conv = ConversationState.idle;
    await _speakAndWait('Annulé.');
  }

  // UI
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('app.title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HelpScreen()));
              // await _loadSettings();
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
              // await _loadSettings();
            },
          ),
          IconButton(
            icon: const Icon(Icons.note_alt_outlined),
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ReportScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
              await _loadSettings();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(height: h * .02),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onLongPressStart: (_) => _startListen(),
                  onLongPressEnd: (_) => _stopListen(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _listening ? 220 : 180,
                    height: _listening ? 220 : 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _listening
                              ? const Color(0xFF25509D)
                              : const Color(0xFFE84143),
                          _listening
                              ? const Color(0xFF99CFBD)
                              : const Color(0xFFB21F2D),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.25),
                          blurRadius: 24,
                          spreadRadius: _listening ? 4 : 1,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _listening ? Icons.mic : Icons.mic_none,
                            color: Colors.white,
                            size: 56,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _listening
                                ? tr('home.speakNow')
                                : tr('home.speakHold'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_lastText.isNotEmpty)
              Text('"$_lastText"', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            if (voiceToVoice)
              _bigAction(
                icon: Icons.record_voice_over,
                label: tr('home.voice'),
                onTap: _startVoiceToVoiceFlow,
                color: const Color(0xFF2E7D32),
              ),
            if (voiceToVoice) const SizedBox(height: 12),
            _bigAction(
              icon: Icons.local_police,
              label: tr('home.callPolice'),
              onTap: () => _confirmAndCall('police', policeNumber),
            ),
            const SizedBox(height: 12),
            _bigAction(
              icon: Icons.shield,
              label: tr('home.callGendarmerie'),
              onTap: () => _confirmAndCall('gendarmerie', gendarmerieNumber),
              color: const Color(0xFF25509D),
            ),
            const SizedBox(height: 12),
            _bigAction(
              icon: Icons.local_fire_department,
              label: tr('home.callFire'),
              onTap: () => _confirmAndCall('sapeurs‑pompiers', pompiersNumber),
              color: const Color(0xFFE67E22),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Switch(
                  value: attachGPS,
                  onChanged: (v) async {
                    setState(() => attachGPS = v);
                    await AppPrefs.saveSettings({'attach': v});
                  },
                ),
                const SizedBox(width: 6),
                Text(tr('home.attach')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: color != null
                ? [color.withOpacity(.9), color]
                : [const Color(0xFFE84143), const Color(0xFFB21F2D)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------ ONBOARDING --------------
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _c = PageController();
  int _idx = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _c,
                onPageChanged: (i) => setState(() => _idx = i),
                children: [
                  _OnbPage(
                    title: tr('onb.title1'),
                    body: tr('onb.body1'),
                    icon: Icons.local_phone,
                  ),
                  _OnbPage(
                    title: tr('onb.title2'),
                    body: tr('onb.body2'),
                    icon: Icons.location_on,
                    button: TextButton(
                      onPressed: () async {
                        await Permission.location.request();
                      },
                      child: Text(tr('onb.enableLocation')),
                    ),
                  ),
                  _OnbPage(
                    title: tr('onb.title3'),
                    body: tr('onb.body3'),
                    icon: Icons.check_circle_outline,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () async {
                      await AppPrefs.setOnboardingSeen();
                      if (context.mounted)
                        Navigator.pushReplacementNamed(context, '/');
                    },
                    child: Text(tr('onb.start')),
                  ),
                  Row(
                    children: List.generate(
                      3,
                      (i) => Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _idx
                              ? Colors.redAccent
                              : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _c.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnbPage extends StatelessWidget {
  final String title, body;
  final IconData icon;
  final Widget? button;
  const _OnbPage({
    required this.title,
    required this.body,
    required this.icon,
    this.button,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
          if (button != null) ...[const SizedBox(height: 12), button!],
        ],
      ),
    );
  }
}

// ------------ HELP --------------
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('help.title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(tr('help.faq1q')),
            subtitle: Text(tr('help.faq1a')),
          ),
          ListTile(
            title: Text(tr('help.faq2q')),
            subtitle: Text(tr('help.faq2a')),
          ),
          const Divider(),
          Text(tr('help.privacy')),
        ],
      ),
    );
  }
}

// ------------ REPORT --------------
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _desc = TextEditingController();
  String _cat = 'agression';
  bool _attach = true;
  bool _saving = false;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('report.title'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _cat,
              items: const [
                DropdownMenuItem(
                  value: 'agression',
                  child: Text('Agression/menace'),
                ),
                DropdownMenuItem(
                  value: 'accident',
                  child: Text('Accident de circulation'),
                ),
                DropdownMenuItem(
                  value: 'incendie',
                  child: Text('Incendie/fumée'),
                ),
                DropdownMenuItem(value: 'autre', child: Text('Autre')),
              ],
              onChanged: (v) => setState(() => _cat = v ?? 'agression'),
              decoration: InputDecoration(labelText: tr('report.category')),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 5,
              decoration: InputDecoration(labelText: tr('report.desc')),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Switch(
                  value: _attach,
                  onChanged: (v) => setState(() => _attach = v),
                ),
                const SizedBox(width: 6),
                Text(tr('report.attach')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      Position? pos;
                      if (_attach) {
                        final st = await Permission.location.request();
                        if (st.isGranted) {
                          pos = await Geolocator.getCurrentPosition(
                            desiredAccuracy: LocationAccuracy.high,
                          );
                        }
                      }
                      final item = {
                        'type': 'report',
                        'cat': _cat,
                        'desc': _desc.text.trim(),
                        'ts': DateTime.now().toIso8601String(),
                        'lat': pos?.latitude,
                        'lon': pos?.longitude,
                      };
                      await AppPrefs.addHistory(item);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(tr('report.saved'))),
                        );
                        Navigator.pop(context);
                      }
                    },
              icon: const Icon(Icons.save),
              label: Text(tr('report.save')),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------ HISTORY --------------
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> items = [];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await AppPrefs.getHistory();
    setState(() => items = list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('history.title')),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: () async {
                await AppPrefs.clearHistory();
                await _load();
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(child: Text(tr('history.empty')))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (ctx, i) {
                final it = items[i];
                final ts = DateTime.tryParse(it['ts'] ?? '') ?? DateTime.now();
                final when = DateFormat('yyyy-MM-dd HH:mm').format(ts);
                return ListTile(
                  leading: Icon(
                    it['type'] == 'call'
                        ? Icons.phone
                        : Icons.note_alt_outlined,
                  ),
                  title: Text(
                    it['type'] == 'call'
                        ? 'Appel ${it['target']}'
                        : 'Rapport ${it['cat']}',
                  ),
                  subtitle: Text(
                    '${it['desc'] ?? ''}\n$when\n${it['lat'] ?? ''} ${it['lon'] ?? ''}',
                  ),
                  isThreeLine: true,
                );
              },
            ),
    );
  }
}
