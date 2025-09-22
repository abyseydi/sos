// import 'package:flutter/material.dart';
// import 'package:sos/main.dart';
// import 'package:sos/ui/screens/home/homepage.dart';

// class SettingsScreen extends StatefulWidget {
//   const SettingsScreen({super.key});

//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }

// class _SettingsScreenState extends State<SettingsScreen> {
//   // ✅ controllers initialisés tout de suite (pas de `late`)
//   final TextEditingController policeC = TextEditingController();
//   final TextEditingController gendarC = TextEditingController();
//   final TextEditingController pompC = TextEditingController();

//   bool attach = true;
//   bool v2v = true;
//   double rate = 0.50;
//   bool _loading = true; // loader pendant le fetch

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     // adapte à ta couche prefs
//     final m = await AppPrefs.loadSettings();
//     policeC.text = (m['police'] ?? '17').toString();
//     gendarC.text = (m['gend'] ?? '000').toString();
//     pompC.text = (m['fire'] ?? '18').toString();

//     setState(() {
//       attach = (m['attach'] ?? true) as bool;
//       v2v = (m['v2v'] ?? true) as bool;
//       rate = (m['ttsRate'] ?? 0.50) as double;
//       _loading = false;
//     });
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
//     if (_loading) {
//       return Scaffold(
//         appBar: AppBar(title: Text(tr('settings.title'))),
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(title: Text(tr('settings.title'))),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           Text(
//             tr('settings.numbers'),
//             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: policeC,
//             keyboardType: TextInputType.phone,
//             decoration: InputDecoration(labelText: tr('settings.police')),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: gendarC,
//             keyboardType: TextInputType.phone,
//             decoration: InputDecoration(labelText: tr('settings.gend')),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: pompC,
//             keyboardType: TextInputType.phone,
//             decoration: InputDecoration(labelText: tr('settings.fire')),
//           ),
//           const SizedBox(height: 18),
//           Row(
//             children: [
//               Switch(
//                 value: attach,
//                 onChanged: (v) => setState(() => attach = v),
//               ),
//               const SizedBox(width: 6),
//               Flexible(child: Text(tr('settings.attach'))),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Switch(value: v2v, onChanged: (v) => setState(() => v2v = v)),
//               const SizedBox(width: 6),
//               Flexible(child: Text(tr('settings.v2v'))),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Text(tr('settings.tts')),
//           Slider(
//             value: rate,
//             min: 0.30,
//             max: 1.00,
//             divisions: 14,
//             label: rate.toStringAsFixed(2),
//             onChanged: (v) => setState(() => rate = v),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: () async {
//               await AppPrefs.saveSettings({
//                 'police': policeC.text.trim(),
//                 'gend': gendarC.text.trim(),
//                 'fire': pompC.text.trim(),
//                 'attach': attach,
//                 'v2v': v2v,
//                 'ttsRate': rate,
//               });
//               if (context.mounted)
//                 Navigator.pop(
//                   context,
//                   true,
//                 ); // <- renvoie 'true' si tu veux recharger côté Home
//             },
//             icon: const Icon(Icons.save),
//             label: Text(tr('settings.save')),
//           ),
//         ],
//       ),
//     );
//   }
// }
// ------------ SETTINGS --------------
import 'package:flutter/material.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/homepage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController policeC, gendarC, pompC;
  bool attach = true, v2v = true;
  double rate = 0.50;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final m = await AppPrefs.loadSettings();
    setState(() {
      policeC = TextEditingController(text: m['police']);
      gendarC = TextEditingController(text: m['gend']);
      pompC = TextEditingController(text: m['fire']);
      attach = m['attach'];
      v2v = m['v2v'];
      rate = m['ttsRate'];
    });
  }

  @override
  void dispose() {
    policeC.dispose();
    gendarC.dispose();
    pompC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('settings.title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr('settings.numbers'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: policeC,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: tr('settings.police')),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: gendarC,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: tr('settings.gend')),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: pompC,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: tr('settings.fire')),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Switch(
                value: attach,
                onChanged: (v) => setState(() => attach = v),
              ),
              const SizedBox(width: 6),
              Flexible(child: Text(tr('settings.attach'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Switch(value: v2v, onChanged: (v) => setState(() => v2v = v)),
              const SizedBox(width: 6),
              Flexible(child: Text(tr('settings.v2v'))),
            ],
          ),
          const SizedBox(height: 16),
          Text(tr('settings.tts')),
          Slider(
            value: rate,
            min: 0.30,
            max: 1.0,
            divisions: 14,
            label: rate.toStringAsFixed(2),
            onChanged: (v) => setState(() => rate = v),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr('lang.title')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/lang'),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await AppPrefs.saveSettings({
                'police': policeC.text.trim(),
                'gend': gendarC.text.trim(),
                'fire': pompC.text.trim(),
                'attach': attach,
                'v2v': v2v,
                'ttsRate': rate,
              });
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.save),
            label: Text(tr('settings.save')),
          ),
        ],
      ),
    );
  }
}
