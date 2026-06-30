class Choice {
  final String text;
  final String nextId;

  /// When true, picking this choice awards a fixed charisma bonus. The scoring
  /// lines are deliberately never the obvious "smooth" pick.
  final bool charisma;

  const Choice({
    required this.text,
    required this.nextId,
    this.charisma = false,
  });
}
