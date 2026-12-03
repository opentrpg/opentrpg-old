import 'package:material_ui/material_ui.dart';

class PersonalityTextField extends StatefulWidget {
  const PersonalityTextField({
    super.key,
    required this.fieldKey,
    required this.value,
    required this.label,
    required this.maxLength,
    required this.onChanged,
  });

  final Key fieldKey;
  final String value;
  final String label;
  final int maxLength;
  final ValueChanged<String> onChanged;

  @override
  State<PersonalityTextField> createState() => _PersonalitySyncedTextFieldState();
}

class _PersonalitySyncedTextFieldState extends State<PersonalityTextField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(PersonalityTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: widget.fieldKey,
    controller: _controller,
    minLines: 1,
    maxLines: 4,
    maxLength: widget.maxLength,
    decoration: InputDecoration(labelText: widget.label, counterText: ''),
    onChanged: widget.onChanged,
  );
}
