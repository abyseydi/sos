// ------------ LANG ------------
import 'package:flutter/material.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/homepage.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _code = AppLocale.code;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('lang.title'))),
      body: ListView(
        children: [
          RadioListTile<String>(
            value: 'fr',
            groupValue: _code,
            onChanged: (v) => setState(() => _code = v!),
            title: Text(tr('lang.fr')),
          ),
          RadioListTile<String>(
            value: 'en',
            groupValue: _code,
            onChanged: (v) => setState(() => _code = v!),
            title: Text(tr('lang.en')),
          ),
          RadioListTile<String>(
            value: 'wo',
            groupValue: _code,
            onChanged: (v) => setState(() => _code = v!),
            title: Text(tr('lang.wo')),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () async {
                AppLocale.code = _code;
                await AppPrefs.saveSettings({'locale': _code});
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: Text(tr('settings.save')),
            ),
          ),
        ],
      ),
    );
  }
}
