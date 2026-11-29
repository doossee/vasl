String? validatePhrase(String raw) =>
    raw.trim().isEmpty ? 'phraseRequired' : null;

String? validateTarget(String raw) {
  final target = int.tryParse(raw.trim(), radix: 10);
  if (target == null || target < 1 || target > 99999) return 'targetRange';
  return null;
}
