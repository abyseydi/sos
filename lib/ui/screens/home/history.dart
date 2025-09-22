// ------------ HISTORY --------------
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/homepage.dart';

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
