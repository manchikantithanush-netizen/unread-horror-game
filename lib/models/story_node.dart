import 'choice.dart';

class StoryNode {
  final String id;
  final List<String> text;
  final List<Choice> choices;

  /// The contact this node belongs to. When null, defaults to 'sally'.
  final String? contactId;

  const StoryNode({
    required this.id,
    this.text = const [],
    this.choices = const [],
    this.contactId,
  });
}
