import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';
import '../widgets/diary_entry_card.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final picker = ImagePicker();
  final captionController = TextEditingController();
  final List<DiaryEntry> entries = [];
  XFile? selectedPhoto;
  Position? currentPosition;
  bool loadingLocation = false;

  @override
  void initState() {
    super.initState();
    loadEntries();
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  Future<void> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('photo_diary_entries');
    if (saved == null) return;
    try {
      final list = jsonDecode(saved) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        entries.addAll(
          list.map((item) => DiaryEntry.fromJson(item as Map<String, dynamic>)),
        );
      });
    } catch (_) {
      showMessage('Could not load saved diary entries');
    }
  }

  Future<void> saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(entries.map((entry) => entry.toJson()).toList());
    await prefs.setString('photo_diary_entries', data);
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final photo = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (photo != null && mounted) {
        setState(() => selectedPhoto = photo);
      }
    } catch (error) {
      showMessage('Could not open photo: $error');
    }
  }

  Future<void> fetchLocation() async {
    setState(() => loadingLocation = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (!mounted) return;
        setState(() => loadingLocation = false);
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('GPS is turned off'),
            content: const Text(
              'Turn on location services to add coordinates.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Geolocator.openLocationSettings();
                },
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        showMessage('Location permission was denied');
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        showMessage('Enable location permission in app settings');
        await Geolocator.openAppSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (mounted) setState(() => currentPosition = position);
    } catch (error) {
      showMessage('Could not get GPS location: $error');
    } finally {
      if (mounted) setState(() => loadingLocation = false);
    }
  }

  Future<String?> copyPhotoToAppFolder() async {
    if (selectedPhoto == null) return null;
    final directory = await getApplicationDocumentsDirectory();
    final path =
        '${directory.path}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(selectedPhoto!.path).copy(path);
    return path;
  }

  Future<void> saveEntry() async {
    final caption = captionController.text.trim();
    if (caption.isEmpty && selectedPhoto == null) {
      showMessage('Add a photo or caption first');
      return;
    }

    final imagePath = await copyPhotoToAppFolder();
    final position = currentPosition;
    setState(() {
      entries.insert(
        0,
        DiaryEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          imagePath: imagePath,
          caption: caption.isEmpty ? 'My moment' : caption,
          latitude: position?.latitude,
          longitude: position?.longitude,
          accuracy: position?.accuracy,
          timestamp: DateTime.now(),
        ),
      );
      selectedPhoto = null;
      currentPosition = null;
      captionController.clear();
    });
    await saveEntries();
    showMessage('Entry saved');
  }

  Future<void> deleteEntry(DiaryEntry entry) async {
    setState(() => entries.removeWhere((item) => item.id == entry.id));
    if (entry.imagePath != null) {
      final imageFile = File(entry.imagePath!);
      if (await imageFile.exists()) await imageFile.delete();
    }
    await saveEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photo Diary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 210,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: selectedPhoto == null
                ? const Icon(Icons.photo_camera_outlined, size: 64)
                : Image.file(File(selectedPhoto!.path), fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => pickPhoto(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
              OutlinedButton.icon(
                onPressed: () => pickPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: loadingLocation ? null : fetchLocation,
            icon: loadingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.location_on_outlined),
            label: Text(loadingLocation ? 'Getting GPS...' : 'Fetch GPS'),
          ),
          if (currentPosition != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Lat: ${currentPosition!.latitude.toStringAsFixed(5)}  '
                'Lng: ${currentPosition!.longitude.toStringAsFixed(5)}\n'
                'Accuracy: ±${currentPosition!.accuracy.toStringAsFixed(1)} m',
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: captionController,
            decoration: const InputDecoration(
              labelText: 'Caption',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: saveEntry,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Entry'),
          ),
          const Divider(height: 28),
          Text(
            'Diary Entries (${entries.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No diary entries yet')),
            ),
          ...entries.map(
            (entry) => DiaryEntryCard(
              entry: entry,
              onDelete: () => deleteEntry(entry),
            ),
          ),
        ],
      ),
    );
  }
}
