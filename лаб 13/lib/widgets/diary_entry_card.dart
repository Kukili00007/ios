import 'dart:io';

import 'package:flutter/material.dart';

import '../models/diary_entry.dart';

class DiaryEntryCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onDelete;

  const DiaryEntryCard({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  String get formattedTime {
    final time = entry.timestamp.toLocal();
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-'
        '${time.day.toString().padLeft(2, '0')} '
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final hasImage =
        entry.imagePath != null && File(entry.imagePath!).existsSync();
    final location = entry.latitude == null || entry.longitude == null
        ? 'Location not saved'
        : '${entry.latitude!.toStringAsFixed(4)}°, '
              '${entry.longitude!.toStringAsFixed(4)}°';

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 58,
            height: 58,
            child: hasImage
                ? Image.file(File(entry.imagePath!), fit: BoxFit.cover)
                : const ColoredBox(
                    color: Colors.black12,
                    child: Icon(Icons.photo_outlined),
                  ),
          ),
        ),
        title: Text(entry.caption),
        subtitle: Text('$location\n$formattedTime'),
        isThreeLine: true,
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
