// ------------ HELP --------------
import 'package:flutter/material.dart';
import 'package:sos/main.dart';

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
