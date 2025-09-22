// ------------ REPORT --------------
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/homepage.dart';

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
