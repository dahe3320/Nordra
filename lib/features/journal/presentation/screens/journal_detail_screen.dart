import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/models/journal_entry.dart';
import 'package:digital_trip_planner_travel_group/features/journal/presentation/provider/journal_provider.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/full_screen_image_gallery.dart';

class JournalDetailScreen extends ConsumerStatefulWidget {
  final JournalEntry entry;

  const JournalDetailScreen({super.key, required this.entry});

  @override
  ConsumerState<JournalDetailScreen> createState() =>
      _JournalDetailScreenState();
}

class _JournalDetailScreenState extends ConsumerState<JournalDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late List<String> _imagePaths;
  bool _isEditing = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry.title);
    _contentController = TextEditingController(text: widget.entry.content);
    _imagePaths = List.from(widget.entry.imagePaths);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isNotEmpty) {
        setState(() {
          _imagePaths.addAll(images.map((img) => img.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick images: $e'),
            backgroundColor: AppColors.coralRed,
          ),
        );
      }
    }
  }

  Future<void> _takePicture() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (photo != null) {
        setState(() {
          _imagePaths.add(photo.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to take picture: $e'),
            backgroundColor: AppColors.coralRed,
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
    });
  }

  void _saveChanges() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Title is required!',
            style: GoogleFonts.rubik(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppColors.coralRed,
        ),
      );
      return;
    }

    final updatedEntry = JournalEntry(
      id: widget.entry.id,
      title: _titleController.text,
      content: _contentController.text,
      date: widget.entry.date,
      imagePaths: _imagePaths,
      latitude: widget.entry.latitude,
      longitude: widget.entry.longitude,
      tags: widget.entry.tags,
      voiceNotePath: widget.entry.voiceNotePath,
    );

    ref.read(journalEntriesProvider.notifier).updateEntry(updatedEntry);

    setState(() => _isEditing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.white),
            const SizedBox(width: 12),
            Text(
              'Changes saved!',
              style:
                  GoogleFonts.rubik(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: AppColors.softTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _deleteEntry() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: AppColors.coralRed),
            const SizedBox(width: 12),
            Text(
              'Delete Entry?',
              style: GoogleFonts.rubik(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Text(
          'This action cannot be undone. Are you sure you want to delete this note?',
          style: GoogleFonts.rubik(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.rubik()),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(journalEntriesProvider.notifier)
                  .deleteEntry(widget.entry.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Note deleted',
                    style: GoogleFonts.rubik(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  backgroundColor: AppColors.coralRed,
                ),
              );
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
            child: Text('Delete', style: GoogleFonts.rubik()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Note' : 'Note Details',
          style: GoogleFonts.rubik(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteEntry,
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _titleController.text = widget.entry.title;
                  _contentController.text = widget.entry.content;
                  _imagePaths = List.from(widget.entry.imagePaths);
                });
              },
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveChanges,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Gallery
            if (_imagePaths.isNotEmpty) ...[
              SizedBox(
                height: 300,
                child: PageView.builder(
                  itemCount: _imagePaths.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        GestureDetector(
                          onTap: _isEditing
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          FullScreenImageGallery(
                                        imagePaths: _imagePaths,
                                        initialIndex: index,
                                        title: _titleController.text,
                                      ),
                                    ),
                                  );
                                },
                          child: Image.file(
                            File(_imagePaths[index]),
                            width: double.infinity,
                            height: 300,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.mediumGray.withOpacity(0.3),
                                child: const Center(
                                  child: Icon(Icons.broken_image,
                                      size: 64, color: AppColors.mediumGray),
                                ),
                              );
                            },
                          ),
                        ),
                        if (_isEditing)
                          Positioned(
                            top: 16,
                            right: 16,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppColors.coralRed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${index + 1} / ${_imagePaths.length}',
                              style: GoogleFonts.rubik(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ] else ...[
              Container(
                height: 200,
                width: double.infinity,
                color: AppColors.adventureOrange.withOpacity(0.1),
                child: const Center(
                  child: Icon(Icons.image,
                      size: 64, color: AppColors.adventureOrange),
                ),
              ),
            ],

            if (_isEditing) ...[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickImages,
                        icon: const Icon(Icons.photo_library, size: 20),
                        label: Text('Add from Gallery',
                            style: GoogleFonts.rubik(fontSize: 14)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.adventureOrange,
                          side: const BorderSide(
                              color: AppColors.adventureOrange),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _takePicture,
                        icon: const Icon(Icons.camera_alt, size: 20),
                        label: Text('Take Photo',
                            style: GoogleFonts.rubik(fontSize: 14)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.adventureOrange,
                          side: const BorderSide(
                              color: AppColors.adventureOrange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 18, color: AppColors.adventureOrange),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.entry.date.year}-${widget.entry.date.month.toString().padLeft(2, '0')}-${widget.entry.date.day.toString().padLeft(2, '0')}',
                        style: GoogleFonts.rubik(
                          fontSize: 14,
                          color: AppColors.mediumGray,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Title
                  if (_isEditing)
                    TextField(
                      controller: _titleController,
                      style: GoogleFonts.rubik(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Title',
                        hintStyle:
                            GoogleFonts.rubik(color: AppColors.mediumGray),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.adventureOrange),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.adventureOrange, width: 2),
                        ),
                      ),
                    )
                  else
                    Text(
                      widget.entry.title,
                      style: GoogleFonts.rubik(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Content
                  if (_isEditing)
                    TextField(
                      controller: _contentController,
                      style: GoogleFonts.rubik(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.white,
                        height: 1.6,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Your story...',
                        hintStyle:
                            GoogleFonts.rubik(color: AppColors.mediumGray),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.adventureOrange),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.adventureOrange, width: 2),
                        ),
                      ),
                      maxLines: 10,
                    )
                  else
                    Text(
                      widget.entry.content.isEmpty
                          ? 'No story written yet.'
                          : widget.entry.content,
                      style: GoogleFonts.rubik(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.white,
                        height: 1.6,
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Location Section
                  if (widget.entry.latitude != null &&
                      widget.entry.longitude != null) ...[
                    const Divider(color: AppColors.mediumGray),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 20, color: AppColors.softTeal),
                        const SizedBox(width: 8),
                        Text(
                          'Location',
                          style: GoogleFonts.rubik(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lat: ${widget.entry.latitude!.toStringAsFixed(6)}, '
                      'Long: ${widget.entry.longitude!.toStringAsFixed(6)}',
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: AppColors.sandYellow,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Mini Map
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.adventureOrange, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FlutterMap(
                          options: MapOptions(
                            center: LatLng(
                              widget.entry.latitude!,
                              widget.entry.longitude!,
                            ),
                            zoom: 14.0,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.example.digital_trip_planner_travel_group',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(
                                    widget.entry.latitude!,
                                    widget.entry.longitude!,
                                  ),
                                  width: 40,
                                  height: 40,
                                  builder: (context) => const Icon(
                                    Icons.location_on,
                                    color: AppColors.coralRed,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
