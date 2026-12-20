import 'package:material_ui/material_ui.dart';

/// Shows a dialog to rename an outfit, safely managing the TextEditingController
/// lifecycle until the dialog unmounts.
Future<String?> showRenameOutfitDialog(
  BuildContext context, {
  required String currentName,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RenameOutfitDialog(currentName: currentName),
  );
}

class _RenameOutfitDialog extends StatefulWidget {
  const _RenameOutfitDialog({required this.currentName});

  final String currentName;

  @override
  State<_RenameOutfitDialog> createState() => _RenameOutfitDialogState();
}

class _RenameOutfitDialogState extends State<_RenameOutfitDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename Outfit'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Outfit name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
