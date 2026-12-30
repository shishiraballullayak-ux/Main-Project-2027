import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/api_error_message.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/services/customer_api_client.dart';

const _forestGreen = Color(0xFF245C35);
const _pageBackground = Color(0xFFF7F9F4);
const _secondaryText = Color(0xFF788579);

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({required this.onLanguageSelected, super.key});

  /// Saves the choice to the customer's account.
  final Future<void> Function(String code) onLanguageSelected;

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _savingCode;

  Future<void> _select(String code) async {
    setState(() => _savingCode = code);
    final messenger = ScaffoldMessenger.of(context);
    final currentStrings = context.l10n;
    String message;
    try {
      await widget.onLanguageSelected(code);
      // The screen has not rebuilt yet, so look up the new language directly.
      message = lookupAppLocalizations(Locale(code)).languageSaved;
    } on CustomerApiException catch (error) {
      message = apiErrorMessage(currentStrings, error);
    } catch (_) {
      message = currentStrings.errorGeneric;
    }
    if (!mounted) return;
    setState(() => _savingCode = null);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final selected = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        title: Text(context.l10n.settingsLanguage),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                context.l10n.languageHint,
                style: const TextStyle(color: _secondaryText, fontSize: 14),
              ),
            ),
            for (final language in appLanguages)
              ListTile(
                key: ValueKey('language-${language.code}'),
                title: Text(language.name),
                selected: language.code == selected,
                selectedColor: _forestGreen,
                trailing: language.code == _savingCode
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : language.code == selected
                    ? const Icon(Icons.check_circle_rounded)
                    : null,
                onTap: _savingCode != null || language.code == selected
                    ? null
                    : () => _select(language.code),
              ),
          ],
        ),
      ),
    );
  }
}
