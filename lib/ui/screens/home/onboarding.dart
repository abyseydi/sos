// ------------ ONBOARDING --------------
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sos/main.dart';
import 'package:sos/ui/screens/home/homepage.dart';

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
