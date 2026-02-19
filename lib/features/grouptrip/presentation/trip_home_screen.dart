import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/trip_model.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/trip_detail_screen.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/provider/trip_provider.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/custom_app_bar.dart';

class TripHomeScreen extends ConsumerStatefulWidget {
  const TripHomeScreen({super.key});

  @override
  ConsumerState<TripHomeScreen> createState() => _TripHomeScreenState();
}

class _TripHomeScreenState extends ConsumerState<TripHomeScreen> {
  @override
  Widget build(BuildContext context) {
    final tripRepo = ref.watch(tripRepositoryProvider);
    final trips = tripRepo.getAllTrips();

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Construction Projects',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTripDialog(context),
          ),
        ],
      ),
      body: trips.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.construction,
                    size: 80,
                    color: AppColors.deepTeal.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No projects yet',
                    style: GoogleFonts.rubik(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first renovation project!',
                    style: GoogleFonts.rubik(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TripDetailScreen(trip: trip),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Image
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.adventureOrange,
                                AppColors.softTeal,
                              ],
                            ),
                            image: trip.imagePath != null
                                ? DecorationImage(
                                    image: FileImage(File(trip.imagePath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: trip.imagePath == null
                              ? Center(
                                  child: Icon(
                                    Icons.landscape,
                                    size: 60,
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                )
                              : null,
                        ),
                        // Content
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Trip Name
                              Text(
                                trip.name,
                                style: GoogleFonts.rubik(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepTravelBlue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Dates
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: AppColors.adventureOrange,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${trip.startDate.month}/${trip.startDate.day} - ${trip.endDate.month}/${trip.endDate.day}, ${trip.endDate.year}',
                                    style: GoogleFonts.rubik(
                                      fontSize: 14,
                                      color: AppColors.deepTravelBlue
                                          .withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                              // Description
                              if (trip.description != null &&
                                  trip.description!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  trip.description!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.rubik(
                                    fontSize: 13,
                                    color: AppColors.deepTravelBlue
                                        .withOpacity(0.6),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              // Stats
                              Row(
                                children: [
                                  _buildStatChip(
                                    Icons.engineering,
                                    '${trip.memberIds.length} contractors',
                                    AppColors.deepTeal,
                                  ),
                                  const SizedBox(width: 8),
                                  _buildStatChip(
                                    Icons.construction,
                                    '${trip.itinerary.length} phases',
                                    AppColors.architecturalBeige,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Action Buttons
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () =>
                                      _showEditTripDialog(context, trip),
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: Text(
                                    'Edit',
                                    style: GoogleFonts.rubik(),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.deepTravelBlue,
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.grey.shade200,
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () =>
                                      _showDeleteConfirmation(context, trip),
                                  icon: const Icon(Icons.delete, size: 18),
                                  label: Text(
                                    'Delete',
                                    style: GoogleFonts.rubik(),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.coralRed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.rubik(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTripDialog(BuildContext context) {
    final tripNameController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));
    String? selectedImagePath;
    final tripRepo = ref.read(tripRepositoryProvider);
    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Image Section
                  Stack(
                    children: [
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: AppColors.softTeal.withOpacity(0.2),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          image: selectedImagePath != null
                              ? DecorationImage(
                                  image: FileImage(File(selectedImagePath!)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: selectedImagePath == null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.landscape,
                                      size: 60,
                                      color: AppColors.deepTravelBlue
                                          .withOpacity(0.3),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Add Header Image',
                                      style: GoogleFonts.rubik(
                                        fontSize: 14,
                                        color: AppColors.deepTravelBlue
                                            .withOpacity(0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
                      ),
                      // Close button
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      // Camera button
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: FloatingActionButton.small(
                          heroTag: 'trip_image_picker',
                          onPressed: () async {
                            final pickedFile = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (pickedFile != null) {
                              setDialogState(() {
                                selectedImagePath = pickedFile.path;
                              });
                            }
                          },
                          child: const Icon(Icons.camera_alt, size: 20),
                        ),
                      ),
                    ],
                  ),

                  // Form Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.architecturalBeige
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.construction,
                                color: AppColors.architecturalBeige,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'New Renovation Project',
                              style: GoogleFonts.rubik(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Project Name
                        TextField(
                          controller: tripNameController,
                          decoration: InputDecoration(
                            labelText: 'Project Name*',
                            hintText: 'e.g., Kitchen Renovation 2025',
                            prefixIcon: const Icon(Icons.handyman),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.architecturalBeige,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Description
                        TextField(
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Description (Optional)',
                            hintText: 'Renovation details, goals, etc.',
                            prefixIcon: const Icon(Icons.description),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.adventureOrange,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Date Selection
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.sandYellow.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.sandYellow,
                            ),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.softTeal.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today,
                                    color: AppColors.softTeal,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  'Start Date',
                                  style: GoogleFonts.rubik(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  '${startDate.year}/${startDate.month}/${startDate.day}',
                                  style: GoogleFonts.rubik(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepTravelBlue,
                                  ),
                                ),
                                trailing: const Icon(Icons.edit, size: 20),
                                onTap: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: startDate,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (pickedDate != null) {
                                    setDialogState(
                                        () => startDate = pickedDate);
                                  }
                                },
                              ),
                              const Divider(),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.softTeal.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.event,
                                    color: AppColors.softTeal,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  'End Date',
                                  style: GoogleFonts.rubik(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  '${endDate.year}/${endDate.month}/${endDate.day}',
                                  style: GoogleFonts.rubik(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepTravelBlue,
                                  ),
                                ),
                                trailing: const Icon(Icons.edit, size: 20),
                                onTap: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: endDate,
                                    firstDate: startDate,
                                    lastDate: DateTime(2100),
                                  );
                                  if (pickedDate != null) {
                                    setDialogState(() => endDate = pickedDate);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  side: const BorderSide(
                                      color: AppColors.deepTravelBlue),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.rubik(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.deepTravelBlue,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (tripNameController.text.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            'Project name is required!'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                    return;
                                  }
                                  final newTrip = Trip(
                                    id: DateTime.now().toString(),
                                    name: tripNameController.text,
                                    startDate: startDate,
                                    endDate: endDate,
                                    memberIds: [],
                                    itinerary: [],
                                    description:
                                        descriptionController.text.isEmpty
                                            ? null
                                            : descriptionController.text,
                                    imagePath: selectedImagePath,
                                  );
                                  tripRepo.addTrip(newTrip);
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                          'Project created successfully! 🎉'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                  setState(() {}); // Refresh the UI
                                },
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add_circle_outline,
                                        size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Create Project',
                                      style: GoogleFonts.rubik(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditTripDialog(BuildContext context, Trip trip) {
    String tripName = trip.name;
    DateTime startDate = trip.startDate;
    DateTime endDate = trip.endDate;
    final tripRepo = ref.read(tripRepositoryProvider);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Trip'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: tripName,
                decoration: const InputDecoration(labelText: 'Trip Name'),
                onChanged: (value) => tripName = value,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Start Date'),
                subtitle: Text(
                    '${startDate.year}/${startDate.month}/${startDate.day}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setDialogState(() => startDate = pickedDate);
                  }
                },
              ),
              ListTile(
                title: const Text('End Date'),
                subtitle:
                    Text('${endDate.year}/${endDate.month}/${endDate.day}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: endDate,
                    firstDate: startDate,
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setDialogState(() => endDate = pickedDate);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (tripName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Trip name cannot be empty!')),
                  );
                  return;
                }
                final updatedTrip = Trip(
                  id: trip.id,
                  name: tripName,
                  startDate: startDate,
                  endDate: endDate,
                  memberIds: trip.memberIds,
                  itinerary: trip.itinerary,
                  description: trip.description,
                  imagePath: trip.imagePath,
                );
                tripRepo.updateTrip(updatedTrip);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Trip updated successfully!')),
                );
                setState(() {}); // Refresh the UI
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Trip trip) {
    final tripRepo = ref.read(tripRepositoryProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip?'),
        content: Text(
          'Are you sure you want to delete "${trip.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              tripRepo.deleteTrip(trip.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${trip.name} deleted')),
              );
              setState(() {}); // Refresh the UI
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
