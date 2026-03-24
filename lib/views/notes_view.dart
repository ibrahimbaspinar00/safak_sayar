import 'package:flutter/material.dart';

import '../models/note_item.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/note_card.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class NotesView extends StatefulWidget {
  const NotesView({
    super.key,
    required this.appState,
  });

  final AppStateService appState;

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final content = _noteController.text.trim();
    if (content.isEmpty) {
      _showSnackBar('Bos not ekleyemezsin.');
      return;
    }

    await widget.appState.addNote(content);

    if (!mounted) {
      return;
    }

    _noteController.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _deleteNote(NoteItem note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Not silinsin mi?'),
          content: const Text('Bu not kalici olarak silinecek.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await widget.appState.deleteNote(note.id);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final notes = widget.appState.notes;

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
          child: Column(
            children: [
              const PageHeader(
                title: 'Notlar',
                subtitle: 'Askerlik surecindeki anlarini ve planlarini kaydet.',
              ),
              const SizedBox(height: 18),
              PremiumCard(
                style: PremiumCardStyle.elevated,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _noteController,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Yeni not ekle...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _addNote,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Ekle'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: notes.isEmpty
                    ? PremiumCard(
                        style: PremiumCardStyle.elevated,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 36,
                              color: tokens.iconPrimary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Henuz not yok.',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ilk notunu ekleyerek bu sayfayi aktif hale getirebilirsin.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: notes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return NoteCard(
                            note: note,
                            onDelete: () => _deleteNote(note),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
