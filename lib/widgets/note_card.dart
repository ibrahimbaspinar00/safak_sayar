import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_strings.dart';
import '../models/note_item.dart';
import '../theme/app_theme_tokens.dart';
import 'premium_card.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.onDelete});

  final NoteItem note;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(note.createdAt);
    final textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      style: PremiumCardStyle.elevated,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(note.content, style: textTheme.bodyLarge),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.badgeBackground,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tokens.cardBorder),
                  ),
                  child: Text(
                    formattedDate,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: NotesStrings.deleteTooltip,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
