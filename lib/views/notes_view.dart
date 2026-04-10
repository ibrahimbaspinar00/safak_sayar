import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_strings.dart';
import '../models/note_item.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/note_card.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key, required this.appState});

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
      _showSnackBar(NotesStrings.emptyNoteError);
      return;
    }

    final saved = await widget.appState.addNote(content);

    if (!mounted) {
      return;
    }

    if (!saved) {
      _showSnackBar(
        widget.appState.errorMessage ?? NotesStrings.saveErrorFallback,
      );
      return;
    }

    _noteController.clear();
    FocusScope.of(context).unfocus();
    if (!widget.appState.isSignedIn) {
      _showSnackBar('Bulut yedekleme için giriş yapabilirsin.');
    }
  }

  Future<void> _deleteNote(NoteItem note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(NotesStrings.deleteConfirmTitle),
          content: const Text(NotesStrings.deleteConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(CommonStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(CommonStrings.delete),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      final deleted = await widget.appState.deleteNote(note.id);
      if (!mounted) {
        return;
      }
      if (!deleted) {
        _showSnackBar(
          widget.appState.errorMessage ?? NotesStrings.deleteErrorFallback,
        );
      }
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
    final textTheme = Theme.of(context).textTheme;
    final notes = widget.appState.notes;
    final latestNote = notes.isNotEmpty ? notes.first : null;
    final latestDate = latestNote == null
        ? '-'
        : DateFormat('dd.MM.yyyy').format(latestNote.createdAt);

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
          child: Column(
            children: [
              const PageHeader(
                title: NavigationStrings.notes,
                subtitle: NotesStrings.pageSubtitle,
              ),
              const SizedBox(height: 20),
              PremiumCard(
                style: PremiumCardStyle.elevated,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      NotesStrings.quickAddTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _noteController,
                      minLines: 2,
                      maxLines: 5,
                      maxLength: AppStateService.maxNoteLength,
                      decoration: const InputDecoration(
                        hintText: NotesStrings.hint,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _addNote,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(NotesStrings.addButton),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _NotesMetricTile(
                        label: NotesStrings.totalNotes,
                        value: notes.length.toString(),
                        icon: Icons.library_books_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _NotesMetricTile(
                        label: NotesStrings.latestRecord,
                        value: latestDate,
                        icon: Icons.schedule_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
                              NotesStrings.emptyTitle,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              NotesStrings.emptyBody,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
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

class _NotesMetricTile extends StatelessWidget {
  const _NotesMetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.listRowBackground,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: tokens.iconSecondary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
