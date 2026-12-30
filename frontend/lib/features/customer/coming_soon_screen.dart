import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9F4),
        title: Text(title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            context.l10n.comingSoon,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF788579), fontSize: 15),
          ),
        ),
      ),
    );
  }
}
