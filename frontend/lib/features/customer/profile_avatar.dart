import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({required this.image, required this.size, super.key});

  /// A `data:` URL, an https URL, or empty for no photo.
  final String image;
  final double size;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  // Kept across rebuilds so data URLs are not decoded (and flicker) each time.
  ImageProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = _resolve(widget.image);
  }

  @override
  void didUpdateWidget(ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _provider = _resolve(widget.image);
  }

  ImageProvider? _resolve(String image) {
    if (image.isEmpty) return null;
    if (!image.startsWith('data:')) return NetworkImage(image);
    final bytes = Uri.tryParse(image)?.data?.contentAsBytes();
    return bytes == null ? null : MemoryImage(bytes);
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: widget.size / 2,
      backgroundColor: const Color(0xFFE7EEDF),
      foregroundImage: _provider,
      child: _provider == null
          ? Icon(
              Icons.person_rounded,
              color: const Color(0xFF245C35),
              size: widget.size * 0.5,
            )
          : null,
    );
  }
}
