class Contact {
  final String id;
  final String name;
  final String fingerprint;
  final bool isOnline;

  const Contact({
    required this.id,
    required this.name,
    required this.fingerprint,
    this.isOnline = false,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
