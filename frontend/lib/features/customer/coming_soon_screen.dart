import 'package:material_ui/material_ui.dart';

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
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text(
            'This section is coming soon.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF788579), fontSize: 15),
          ),
        ),
      ),
    );
  }
}
