import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'design.dart';

Future<bool> confirm(
  BuildContext context,
  String title,
  String message, {
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final p = context.palette;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message, style: TextStyle(color: p.textMuted)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: p.danger,
                      foregroundColor: Colors.white,
                    )
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;
}

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 28),
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(padding: padding, children: children),
      ),
    ),
  );
}

class SaveError extends StatelessWidget {
  final AppController controller;
  const SaveError(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final msg = controller.error;
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        msg,
        style: TextStyle(color: context.palette.danger, fontSize: 13),
      ),
    );
  }
}
