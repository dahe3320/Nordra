import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/models/journal_entry.dart';
import 'package:digital_trip_planner_travel_group/features/journal/presentation/provider/journal_provider.dart';
import 'package:digital_trip_planner_travel_group/features/journal/presentation/screens/journal_detail_screen.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/custom_app_bar.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/provider/trip_provider.dart';

class JournalHomeScreen extends ConsumerWidget {
  const JournalHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(journalEntriesProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notepad',
      ),
      body: entries.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _buildJournalCard(context, ref, entry);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEntryDialog(context, ref),
        label: Row(
          children: [
            Text(
              'New Notepad Entry',
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.add, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.architecturalBeige.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.architecturalBeige,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 80,
              color: AppColors.architecturalBeige,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Notepad Entries Yet!',
            style: GoogleFonts.rubik(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Start documenting your project progress.\nTap the button below to create your first notepad entry.',
              textAlign: TextAlign.center,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary.withOpacity(0.9),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalCard(
      BuildContext context, WidgetRef ref, JournalEntry entry) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGray,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepTravelBlue.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => JournalDetailScreen(entry: entry),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section
                if (entry.imagePaths.isNotEmpty)
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.lightGray,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Image.file(
                      File(entry.imagePaths.first),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.sandYellow,
                        child: const Icon(
                          Icons.image_outlined,
                          size: 64,
                          color: AppColors.mediumGray,
                        ),
                      ),
                    ),
                  ),

                // Content Section
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        entry.title,
                        style: GoogleFonts.rubik(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepTravelBlue,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Date with icon
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softTeal.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.softTeal,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: AppColors.deepTravelBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                                  style: GoogleFonts.rubik(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.deepTravelBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),

                          // Delete button
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.coralRed,
                              size: 24,
                            ),
                            onPressed: () => _showDeleteConfirmation(
                              context,
                              ref,
                              entry,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  AppColors.coralRed.withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Content preview (if exists)
                      if (entry.content.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          entry.content,
                          style: GoogleFonts.rubik(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.darkGray,
                            height: 1.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      // Project/Phase/Cost Info
                      if (entry.projectId != null ||
                          entry.linkedPhaseId != null ||
                          entry.costLogged != null) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (entry.projectId != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.architecturalBeige
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppColors.architecturalBeige),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.handyman,
                                        size: 14,
                                        color: AppColors.architecturalBeige),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Project',
                                      style: GoogleFonts.rubik(
                                        fontSize: 12,
                                        color: AppColors.architecturalBeige,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (entry.linkedPhaseId != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.softTeal.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.softTeal),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.construction,
                                        size: 14, color: AppColors.softTeal),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Phase',
                                      style: GoogleFonts.rubik(
                                        fontSize: 12,
                                        color: AppColors.softTeal,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (entry.costLogged != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.coralRed.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.coralRed),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.attach_money,
                                        size: 14, color: AppColors.coralRed),
                                    const SizedBox(width: 4),
                                    Text(
                                      '\$${entry.costLogged!.toStringAsFixed(2)}',
                                      style: GoogleFonts.rubik(
                                        fontSize: 12,
                                        color: AppColors.coralRed,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, WidgetRef ref, JournalEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightGray, width: 2),
        ),
        title: Text(
          'Delete Entry?',
          style: GoogleFonts.rubik(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.deepTravelBlue,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${entry.title}"? This action cannot be undone.',
          style: GoogleFonts.rubik(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.darkGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(journalEntriesProvider.notifier).deleteEntry(entry.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _AddEntryDialog(ref: ref),
    );
  }
}

class _AddEntryDialog extends StatefulWidget {
  final WidgetRef ref;

  const _AddEntryDialog({required this.ref});

  @override
  State<_AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<_AddEntryDialog> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final costController = TextEditingController();
  final List<XFile> _selectedImages = [];
  Position? _currentLocation;
  bool _captureLocation = true;
  bool _isLoadingLocation = false;
  final ImagePicker _picker = ImagePicker();
  String? selectedProjectId;
  String? selectedPhaseId;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    if (!_captureLocation) return;

    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      _currentLocation = await Geolocator.getCurrentPosition();
    } catch (e) {
      // Silently fail - location is optional
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 80,
      );
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images);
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
          _selectedImages.add(photo);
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
      _selectedImages.removeAt(index);
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.adventureOrange, width: 2),
      ),
      backgroundColor: AppColors.white,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.adventureOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.create,
              color: AppColors.adventureOrange,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'New Note',
            style: GoogleFonts.rubik(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.deepTravelBlue,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: GoogleFonts.rubik(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mediumGray,
                ),
                prefixIcon: const Icon(
                  Icons.title,
                  color: AppColors.adventureOrange,
                ),
                filled: true,
                fillColor: AppColors.offWhite,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                labelText: 'Your Story',
                labelStyle: GoogleFonts.rubik(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mediumGray,
                ),
                prefixIcon: const Icon(
                  Icons.notes,
                  color: AppColors.adventureOrange,
                ),
                filled: true,
                fillColor: AppColors.offWhite,
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            // Image picker section
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.photo_library, size: 20),
                    label: Text(
                      'Gallery',
                      style: GoogleFonts.rubik(fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.adventureOrange,
                      side: const BorderSide(color: AppColors.adventureOrange),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _takePicture,
                    icon: const Icon(Icons.camera_alt, size: 20),
                    label: Text(
                      'Camera',
                      style: GoogleFonts.rubik(fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.adventureOrange,
                      side: const BorderSide(color: AppColors.adventureOrange),
                    ),
                  ),
                ),
              ],
            ),
            if (_selectedImages.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selectedImages[index].path),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.coralRed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Location toggle
            Row(
              children: [
                Icon(
                  _isLoadingLocation
                      ? Icons.location_searching
                      : (_currentLocation != null
                          ? Icons.location_on
                          : Icons.location_off),
                  color: _currentLocation != null
                      ? AppColors.softTeal
                      : AppColors.mediumGray,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isLoadingLocation
                        ? 'Getting location...'
                        : (_currentLocation != null
                            ? 'Location captured'
                            : 'Location not available'),
                    style: GoogleFonts.rubik(
                      fontSize: 12,
                      color: AppColors.darkGray,
                    ),
                  ),
                ),
                Switch(
                  value: _captureLocation,
                  onChanged: (value) {
                    setState(() => _captureLocation = value);
                    if (value) _getCurrentLocation();
                  },
                  activeColor: AppColors.softTeal,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Project Selection
            Consumer(builder: (context, ref, _) {
              final projectRepo = ref.watch(tripRepositoryProvider);
              final projects = projectRepo.getAllProjects();
              return DropdownButtonFormField<String>(
                value: selectedProjectId,
                decoration: InputDecoration(
                  labelText: 'Link to Project (Optional)',
                  labelStyle: GoogleFonts.rubik(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mediumGray,
                  ),
                  prefixIcon: const Icon(
                    Icons.handyman,
                    color: AppColors.architecturalBeige,
                  ),
                  filled: true,
                  fillColor: AppColors.offWhite,
                ),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(
                      'None',
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: AppColors.mediumGray,
                      ),
                    ),
                  ),
                  ...projects.map((project) => DropdownMenuItem<String>(
                        value: project.id,
                        child: Text(
                          project.name,
                          style: GoogleFonts.rubik(fontSize: 14),
                        ),
                      )),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedProjectId = value;
                    selectedPhaseId = null; // Reset phase when project changes
                  });
                },
              );
            }),
            // Phase Selection
            if (selectedProjectId != null) ...[
              const SizedBox(height: 16),
              Consumer(builder: (context, ref, _) {
                final projectRepo = ref.watch(tripRepositoryProvider);
                final projects = projectRepo.getAllProjects();
                final selectedProject = projects.firstWhere(
                  (p) => p.id == selectedProjectId,
                  orElse: () => projects.first,
                );
                final phases = selectedProject.itinerary;
                return DropdownButtonFormField<String>(
                  value: selectedPhaseId,
                  decoration: InputDecoration(
                    labelText: 'Link to Phase (Optional)',
                    labelStyle: GoogleFonts.rubik(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mediumGray,
                    ),
                    prefixIcon: const Icon(
                      Icons.construction,
                      color: AppColors.softTeal,
                    ),
                    filled: true,
                    fillColor: AppColors.offWhite,
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                        'None',
                        style: GoogleFonts.rubik(
                          fontSize: 14,
                          color: AppColors.mediumGray,
                        ),
                      ),
                    ),
                    ...phases.map((phase) => DropdownMenuItem<String>(
                          value: phase.id,
                          child: Text(
                            phase.title,
                            style: GoogleFonts.rubik(fontSize: 14),
                          ),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedPhaseId = value;
                    });
                  },
                );
              }),
            ],
            const SizedBox(height: 16),
            // Cost Input
            TextField(
              controller: costController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                labelText: 'Cost (Optional)',
                labelStyle: GoogleFonts.rubik(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mediumGray,
                ),
                prefixIcon: const Icon(
                  Icons.attach_money,
                  color: AppColors.coralRed,
                ),
                filled: true,
                fillColor: AppColors.offWhite,
                hintText: '0.00',
                hintStyle: GoogleFonts.rubik(
                  fontSize: 14,
                  color: AppColors.mediumGray,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.mediumGray, width: 2),
            foregroundColor: AppColors.darkGray,
          ),
          child: Text(
            'Cancel',
            style: GoogleFonts.rubik(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            if (titleController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Title is required!',
                    style: GoogleFonts.rubik(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: AppColors.coralRed,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
              return;
            }
            // Parse cost if provided
            double? parsedCost;
            if (costController.text.isNotEmpty) {
              parsedCost = double.tryParse(costController.text);
              if (parsedCost == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Invalid cost format!',
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: AppColors.coralRed,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
                return;
              }
            }

            final newEntry = JournalEntry(
              id: DateTime.now().toString(),
              title: titleController.text,
              content: contentController.text,
              date: DateTime.now(),
              imagePaths: _selectedImages.map((img) => img.path).toList(),
              latitude: _captureLocation && _currentLocation != null
                  ? _currentLocation!.latitude
                  : null,
              longitude: _captureLocation && _currentLocation != null
                  ? _currentLocation!.longitude
                  : null,
              projectId: selectedProjectId,
              linkedPhaseId: selectedPhaseId,
              costLogged: parsedCost,
            );
            widget.ref.read(journalEntriesProvider.notifier).addEntry(newEntry);
            Navigator.pop(context);

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.white,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Note saved successfully!',
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppColors.softTeal,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.save, size: 20),
              const SizedBox(width: 8),
              Text(
                'Save',
                style: GoogleFonts.rubik(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
