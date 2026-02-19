import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/trip_model.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/itinerary_item.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/expense.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/provider/trip_provider.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/provider/expense_provider.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/full_screen_image_gallery.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/widgets/trip_timeline_view.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/presentation/provider/contractor_provider.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
  final Trip trip;
  const TripDetailScreen({super.key, required this.trip});

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Add listener to rebuild when tab changes (for FAB)
    _tabController.addListener(() {
      setState(() {});
    });
  }

  void _showEditItineraryDialog(BuildContext context, ItineraryItem item) {
    final _titleController = TextEditingController(text: item.title);
    final _locationController = TextEditingController(text: item.location);
    final _notesController = TextEditingController(text: item.notes);
    DateTime _selectedDate = item.dateTime;
    final tripRepo = ref.read(tripRepositoryProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Activity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes (Optional)'),
            ),
            ListTile(
              title: const Text('Date & Time'),
              subtitle: Text(
                  '${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (pickedDate != null) {
                  setState(() => _selectedDate = pickedDate);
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
              final updatedItem = ItineraryItem(
                id: item.id,
                title: _titleController.text,
                location: _locationController.text,
                dateTime: _selectedDate,
                notes: _notesController.text.isEmpty
                    ? null
                    : _notesController.text,
              );
              tripRepo.updateItineraryItem(widget.trip.id, updatedItem);
              Navigator.pop(context);
              setState(() {}); // Refresh the UI
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Activity updated!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddItineraryDialog(BuildContext context) {
    final tripRepo = ref.read(tripRepositoryProvider);
    // Get current trip data from repository
    final currentTrip = tripRepo.getAllTrips().firstWhere(
          (t) => t.id == widget.trip.id,
          orElse: () => widget.trip,
        );
    final _titleController = TextEditingController();
    final _locationController = TextEditingController();
    final _notesController = TextEditingController();
    DateTime _startDate = DateTime.now();
    DateTime? _endDate;
    List<String> _selectedParticipants = [];
    List<PhaseItem> _phaseItems = [];
    final _itemController = TextEditingController();
    final _quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side:
                const BorderSide(color: AppColors.architecturalBeige, width: 2),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softTeal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.construction,
                  color: AppColors.deepTeal,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Project Phase',
                style: GoogleFonts.rubik(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Phase Title*',
                      hintText: 'e.g., Roof Construction, Foundation Work',
                      prefixIcon: const Icon(Icons.title),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: 'Location/Area*',
                      hintText: 'e.g., Second Floor, West Wing',
                      prefixIcon: const Icon(Icons.location_city),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes (Optional)',
                      hintText: 'Additional details or instructions...',
                      prefixIcon: const Icon(Icons.notes),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // Date Range Section
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softMint.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.softTeal, width: 1),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.calendar_today,
                              color: AppColors.deepTeal),
                          title: Text(
                            'Start Date*',
                            style:
                                GoogleFonts.rubik(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                            style:
                                TextStyle(color: AppColors.architecturalBeige),
                          ),
                          trailing: const Icon(Icons.edit, size: 20),
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setDialogState(() => _startDate = pickedDate);
                            }
                          },
                        ),
                        const Divider(height: 8),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_available,
                              color: AppColors.deepTeal),
                          title: Text(
                            'End Date (Optional)',
                            style:
                                GoogleFonts.rubik(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            _endDate != null
                                ? '${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}'
                                : 'Not set',
                            style:
                                TextStyle(color: AppColors.architecturalBeige),
                          ),
                          trailing: _endDate != null
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () {
                                    setDialogState(() => _endDate = null);
                                  },
                                )
                              : const Icon(Icons.edit, size: 20),
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _endDate ??
                                  _startDate.add(const Duration(days: 7)),
                              firstDate: _startDate,
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setDialogState(() => _endDate = pickedDate);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Materials & Tasks Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Materials & Tasks',
                        style: GoogleFonts.rubik(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepTeal,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle,
                            color: AppColors.architecturalBeige),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title:
                                  Text('Add Item', style: GoogleFonts.rubik()),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    controller: _itemController,
                                    decoration: InputDecoration(
                                      labelText: 'Description*',
                                      hintText:
                                          'e.g., 2x4 lumber, Install drywall',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _quantityController,
                                    decoration: InputDecoration(
                                      labelText: 'Quantity (Optional)',
                                      hintText: 'e.g., 50 units, 10 bags',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text('Cancel',
                                      style: GoogleFonts.rubik()),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    if (_itemController.text.isNotEmpty) {
                                      setDialogState(() {
                                        _phaseItems.add(
                                          PhaseItem(
                                            id: DateTime.now().toString(),
                                            description: _itemController.text,
                                            quantity:
                                                _quantityController.text.isEmpty
                                                    ? null
                                                    : _quantityController.text,
                                          ),
                                        );
                                      });
                                      _itemController.clear();
                                      _quantityController.clear();
                                      Navigator.pop(ctx);
                                    }
                                  },
                                  child:
                                      Text('Add', style: GoogleFonts.rubik()),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_phaseItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.softMint.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 20, color: AppColors.mediumGray),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No items yet. Add materials or tasks for this phase.',
                              style: GoogleFonts.rubik(
                                fontSize: 12,
                                color: AppColors.darkGray,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.lightGray),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _phaseItems.length,
                        itemBuilder: (context, index) {
                          final item = _phaseItems[index];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.circle,
                                size: 8, color: AppColors.deepTeal),
                            title: Text(
                              item.description,
                              style: GoogleFonts.rubik(fontSize: 14),
                            ),
                            subtitle: item.quantity != null
                                ? Text(
                                    'Qty: ${item.quantity}',
                                    style: GoogleFonts.rubik(fontSize: 12),
                                  )
                                : null,
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline,
                                  size: 20),
                              color: AppColors.coralRed,
                              onPressed: () {
                                setDialogState(() {
                                  _phaseItems.removeAt(index);
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Workers/Contractors Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Assigned Workers',
                          style: GoogleFonts.rubik(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.deepTeal,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          await _showAddParticipantDialog(context);
                          if (context.mounted) {
                            _showAddItineraryDialog(context);
                          }
                        },
                        icon: const Icon(Icons.person_add, size: 18),
                        label:
                            Text('Add', style: GoogleFonts.rubik(fontSize: 12)),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.architecturalBeige,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (currentTrip.memberIds.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softMint.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.softMint,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 20, color: AppColors.deepTeal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No contractors yet. Add contractors from the Contractors tab first.',
                              style: GoogleFonts.rubik(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Consumer(builder: (context, ref, _) {
                      final contractors = ref.watch(contractorsProvider);
                      final projectContractors = contractors
                          .where((c) =>
                              c.assignedProjectIds.contains(widget.trip.id))
                          .toList();

                      if (projectContractors.isEmpty) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.softMint.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.softMint,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline,
                                  size: 20, color: AppColors.deepTeal),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'No contractors assigned to this project yet.',
                                  style: GoogleFonts.rubik(
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: projectContractors.map((contractor) {
                          final isSelected =
                              _selectedParticipants.contains(contractor.id);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Row(
                              children: [
                                Text(
                                  Contractor.getRoleIcon(contractor.role),
                                  style: TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        contractor.name,
                                        style: GoogleFonts.rubik(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        contractor.role,
                                        style: GoogleFonts.rubik(
                                          fontSize: 12,
                                          color: AppColors.mediumGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            value: isSelected,
                            activeColor: AppColors.architecturalBeige,
                            onChanged: (bool? value) {
                              setDialogState(() {
                                if (value == true) {
                                  _selectedParticipants.add(contractor.id);
                                } else {
                                  _selectedParticipants.remove(contractor.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      );
                    }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.rubik()),
            ),
            ElevatedButton(
              onPressed: () {
                if (_titleController.text.isEmpty ||
                    _locationController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Title and location are required!'),
                      backgroundColor: AppColors.coralRed,
                    ),
                  );
                  return;
                }

                final newItem = Phase(
                  id: DateTime.now().toString(),
                  title: _titleController.text,
                  location: _locationController.text,
                  startDate: _startDate,
                  endDate: _endDate,
                  notes: _notesController.text.isEmpty
                      ? null
                      : _notesController.text,
                  assignedContractorIds: _selectedParticipants,
                  items: _phaseItems,
                );
                tripRepo.addItineraryItem(widget.trip.id, newItem);
                Navigator.pop(context);
                setState(() {}); // Refresh the UI
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Phase added successfully!'),
                    backgroundColor: AppColors.softTeal,
                  ),
                );
              },
              child: Text('Add Phase', style: GoogleFonts.rubik()),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddParticipantDialog(BuildContext context) async {
    final tripRepo = ref.read(tripRepositoryProvider);
    final nameController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.softTeal, width: 2),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.softTeal.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.person_add,
                color: AppColors.softTeal,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Add Participant',
              style: GoogleFonts.rubik(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name*',
                hintText: 'Enter participant name',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softTeal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: AppColors.deepTravelBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Later: Connect with Firebase users',
                      style: GoogleFonts.rubik(
                        fontSize: 11,
                        color: AppColors.mediumGray,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.rubik()),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter a name'),
                    backgroundColor: AppColors.coralRed,
                  ),
                );
                return;
              }

              // Get current trip and add participant
              final currentTrip = tripRepo.getAllTrips().firstWhere(
                    (t) => t.id == widget.trip.id,
                    orElse: () => widget.trip,
                  );

              final updatedMemberIds = List<String>.from(currentTrip.memberIds)
                ..add(nameController.text.trim());

              final updatedTrip = Trip(
                id: currentTrip.id,
                name: currentTrip.name,
                startDate: currentTrip.startDate,
                endDate: currentTrip.endDate,
                memberIds: updatedMemberIds,
                itinerary: currentTrip.itinerary,
                description: currentTrip.description,
                imagePath: currentTrip.imagePath,
              );

              tripRepo.updateTrip(updatedTrip);
              Navigator.pop(context);
              setState(() {}); // Refresh the UI
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${nameController.text.trim()} added to trip!',
                    style: GoogleFonts.rubik(),
                  ),
                  backgroundColor: AppColors.softTeal,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softTeal,
            ),
            child: Text('Add', style: GoogleFonts.rubik()),
          ),
        ],
      ),
    );
  }

  Future<void> _showManageParticipantsDialog(BuildContext context) async {
    final tripRepo = ref.read(tripRepositoryProvider);
    final currentTrip = tripRepo.getAllTrips().firstWhere(
          (t) => t.id == widget.trip.id,
          orElse: () => widget.trip,
        );

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.softTeal, width: 2),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softTeal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.people,
                  color: AppColors.softTeal,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Participants',
                style: GoogleFonts.rubik(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentTrip.memberIds.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.sandYellow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.person_off,
                            size: 48, color: AppColors.mediumGray),
                        const SizedBox(height: 8),
                        Text(
                          'No participants yet',
                          style: GoogleFonts.rubik(
                            fontSize: 14,
                            color: AppColors.deepTravelBlue,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: currentTrip.memberIds.length,
                      itemBuilder: (context, index) {
                        final participant = currentTrip.memberIds[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.adventureOrange.withOpacity(0.2),
                              child: Text(
                                participant[0].toUpperCase(),
                                style: TextStyle(
                                  color: AppColors.adventureOrange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              participant,
                              style: GoogleFonts.rubik(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: IconButton(
                              icon:
                                  Icon(Icons.delete, color: AppColors.coralRed),
                              onPressed: () {
                                final updatedMemberIds =
                                    List<String>.from(currentTrip.memberIds)
                                      ..removeAt(index);

                                final updatedTrip = Trip(
                                  id: currentTrip.id,
                                  name: currentTrip.name,
                                  startDate: currentTrip.startDate,
                                  endDate: currentTrip.endDate,
                                  memberIds: updatedMemberIds,
                                  itinerary: currentTrip.itinerary,
                                  description: currentTrip.description,
                                  imagePath: currentTrip.imagePath,
                                );

                                tripRepo.updateTrip(updatedTrip);
                                setDialogState(() {});
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('$participant removed'),
                                    backgroundColor: AppColors.coralRed,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: GoogleFonts.rubik()),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                if (context.mounted) {
                  await _showAddParticipantDialog(context);
                }
              },
              icon: const Icon(Icons.person_add, size: 18),
              label: Text('Add', style: GoogleFonts.rubik()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.softTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationTab() {
    final tripRepo = ref.watch(tripRepositoryProvider);
    final currentTrip = tripRepo.getAllTrips().firstWhere(
          (t) => t.id == widget.trip.id,
          orElse: () => widget.trip,
        );

    if (currentTrip.itinerary.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off,
                size: 64, color: AppColors.deepTeal.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'No locations to display',
              style: TextStyle(
                  color: AppColors.textPrimary.withOpacity(0.7), fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Add location to the project to see it here',
              style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 14),
            ),
          ],
        ),
      );
    }

    // Filter itinerary items that have coordinates
    final itemsWithCoordinates = currentTrip.itinerary
        .where((item) => item.latitude != null && item.longitude != null)
        .toList();

    if (itemsWithCoordinates.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_searching,
                size: 64, color: AppColors.deepTeal.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'No coordinates available',
              style: TextStyle(
                  color: AppColors.textPrimary.withOpacity(0.7), fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Add lat/lng coordinates to events in the Itinerary tab',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 14),
            ),
          ],
        ),
      );
    }

    // Use first location as center or calculate average
    final firstItem = itemsWithCoordinates.first;
    final defaultCenter = LatLng(firstItem.latitude!, firstItem.longitude!);

    return FlutterMap(
      options: MapOptions(
        center: defaultCenter,
        zoom: 12.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.digital_trip_planner_travel_group',
        ),
        MarkerLayer(
          markers: itemsWithCoordinates.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Marker(
              point: LatLng(item.latitude!, item.longitude!),
              width: 40,
              height: 40,
              builder: (context) => GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(item.title),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16),
                              const SizedBox(width: 4),
                              Expanded(child: Text(item.location)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                  '${item.dateTime.year}/${item.dateTime.month}/${item.dateTime.day}'),
                            ],
                          ),
                          if (item.participants.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Consumer(builder: (context, ref, _) {
                              final contractorsList =
                                  ref.watch(contractorsProvider);
                              final contractorNames =
                                  item.participants.map((id) {
                                final contractor = contractorsList
                                    .where((c) => c.id == id)
                                    .firstOrNull;
                                return contractor != null
                                    ? '${Contractor.getRoleIcon(contractor.role)} ${contractor.name}'
                                    : 'Unknown';
                              }).join(', ');

                              return Row(
                                children: [
                                  const Icon(Icons.engineering, size: 16),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(contractorNames),
                                  ),
                                ],
                              );
                            }),
                          ],
                          if (item.notes != null) ...[
                            const SizedBox(height: 8),
                            Text(item.notes!,
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.architecturalBeige,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.textPrimary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get the latest trip data from repository
    final tripRepo = ref.watch(tripRepositoryProvider);
    final currentTrip = tripRepo.getAllTrips().firstWhere(
          (t) => t.id == widget.trip.id,
          orElse: () => widget.trip,
        );

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: currentTrip.imagePath != null ? 200 : 120,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  currentTrip.name,
                  style: GoogleFonts.rubik(
                    fontWeight: FontWeight.w600,
                    shadows: currentTrip.imagePath != null
                        ? [
                            const Shadow(
                              blurRadius: 10.0,
                              color: Colors.black54,
                            ),
                          ]
                        : null,
                    color: AppColors.softMint,
                  ),
                ),
                background: currentTrip.imagePath != null
                    ? GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullScreenImageGallery(
                                imagePaths: [currentTrip.imagePath!],
                                initialIndex: 0,
                                title: currentTrip.name,
                              ),
                            ),
                          );
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(currentTrip.imagePath!),
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.7),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.adventureOrange,
                              AppColors.softTeal,
                            ],
                          ),
                        ),
                      ),
              ),
              actions: [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'participants') {
                      _showManageParticipantsDialog(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'participants',
                      child: Row(
                        children: [
                          Icon(Icons.people, color: AppColors.deepTravelBlue),
                          const SizedBox(width: 12),
                          Text('Manage Contractors',
                              style: GoogleFonts.rubik(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.textPrimary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.architecturalBeige,
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(icon: Icon(Icons.construction), text: 'Phases'),
                    Tab(icon: Icon(Icons.calendar_month), text: 'Timeline'),
                    Tab(icon: Icon(Icons.location_on), text: 'Location'),
                    Tab(icon: Icon(Icons.attach_money), text: 'Budget'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            currentTrip.itinerary.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.engineering,
                            size: 64,
                            color: AppColors.deepTeal.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'No phases yet',
                          style: TextStyle(
                              color: AppColors.textPrimary.withOpacity(0.7),
                              fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to add your first phase in the project',
                          style: TextStyle(
                              color: AppColors.textSecondary.withOpacity(0.5),
                              fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: currentTrip.itinerary.length,
                    itemBuilder: (context, index) {
                      final item = currentTrip.itinerary[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: item.isCompleted ? 2 : 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                              color: item.isCompleted
                                  ? AppColors.softMint
                                  : AppColors.architecturalBeige,
                              width: 2),
                        ),
                        child: Dismissible(
                          key: Key(item.id),
                          background: Container(
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete,
                                color: Colors.white, size: 32),
                          ),
                          onDismissed: (direction) {
                            ref
                                .read(tripRepositoryProvider)
                                .deleteItineraryItem(widget.trip.id, item.id);
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Deleted ${item.title}')),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // Completion Checkbox
                                    Checkbox(
                                      value: item.isCompleted,
                                      activeColor: AppColors.softTeal,
                                      onChanged: (bool? value) {
                                        if (value != null) {
                                          final updatedItem = item.copyWith(
                                            isCompleted: value,
                                            status: value
                                                ? PhaseStatus.done
                                                : PhaseStatus.pending,
                                          );
                                          ref
                                              .read(tripRepositoryProvider)
                                              .updateItineraryItem(
                                                  widget.trip.id, updatedItem);
                                          setState(() {});
                                        }
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: item.isCompleted
                                            ? AppColors.softMint
                                                .withOpacity(0.3)
                                            : AppColors.architecturalBeige
                                                .withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        item.isCompleted
                                            ? Icons.check_circle
                                            : Icons.construction,
                                        color: item.isCompleted
                                            ? AppColors.softTeal
                                            : AppColors.architecturalBeige,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: GoogleFonts.rubik(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: item.isCompleted
                                                  ? AppColors.mediumGray
                                                  : AppColors.deepTeal,
                                              decoration: item.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(Icons.location_city,
                                                  size: 14,
                                                  color: AppColors.mediumGray),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  item.location,
                                                  style: GoogleFonts.rubik(
                                                    fontSize: 14,
                                                    color: AppColors.darkGray,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: AppColors.deepTeal),
                                      onPressed: () => _showEditItineraryDialog(
                                          context, item),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Date Range Display
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.softMint.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today,
                                          size: 14, color: AppColors.deepTeal),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${item.startDate.year}-${item.startDate.month.toString().padLeft(2, '0')}-${item.startDate.day.toString().padLeft(2, '0')}',
                                        style: GoogleFonts.rubik(
                                          fontSize: 13,
                                          color: AppColors.darkGray,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (item.endDate != null) ...[
                                        const SizedBox(width: 8),
                                        Icon(Icons.arrow_forward,
                                            size: 14,
                                            color: AppColors.mediumGray),
                                        const SizedBox(width: 8),
                                        Icon(Icons.event_available,
                                            size: 14,
                                            color: AppColors.deepTeal),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${item.endDate!.year}-${item.endDate!.month.toString().padLeft(2, '0')}-${item.endDate!.day.toString().padLeft(2, '0')}',
                                          style: GoogleFonts.rubik(
                                            fontSize: 13,
                                            color: AppColors.darkGray,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                // Materials & Tasks
                                if (item.items.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    'Materials & Tasks:',
                                    style: GoogleFonts.rubik(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ...item.items.take(3).map((phaseItem) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            phaseItem.isCompleted
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            size: 16,
                                            color: phaseItem.isCompleted
                                                ? AppColors.softTeal
                                                : AppColors.mediumGray,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              phaseItem.description,
                                              style: GoogleFonts.rubik(
                                                fontSize: 12,
                                                color: AppColors.darkGray,
                                                decoration: phaseItem
                                                        .isCompleted
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          if (phaseItem.quantity != null)
                                            Text(
                                              phaseItem.quantity!,
                                              style: GoogleFonts.rubik(
                                                fontSize: 11,
                                                color: AppColors.mediumGray,
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  if (item.items.length > 3)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        '+${item.items.length - 3} more items',
                                        style: GoogleFonts.rubik(
                                          fontSize: 11,
                                          color: AppColors.architecturalBeige,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                ],

                                if (item.participants.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Consumer(builder: (context, refInner, _) {
                                    final contractorsList =
                                        refInner.watch(contractorsProvider);
                                    final contractorNames =
                                        item.participants.map((id) {
                                      final contractor = contractorsList
                                          .where((c) => c.id == id)
                                          .firstOrNull;
                                      return contractor != null
                                          ? '${Contractor.getRoleIcon(contractor.role)} ${contractor.name}'
                                          : 'Unknown';
                                    }).join(', ');

                                    return Row(
                                      children: [
                                        Icon(Icons.engineering,
                                            size: 14,
                                            color: AppColors.mediumGray),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            'Workers: $contractorNames',
                                            style: GoogleFonts.rubik(
                                              fontSize: 13,
                                              color: AppColors.darkGray,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ],
                                if (item.notes != null &&
                                    item.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    item.notes!,
                                    style: GoogleFonts.rubik(
                                      fontSize: 13,
                                      color: AppColors.mediumGray,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            // Timeline Tab
            TripTimelineView(trip: currentTrip),
            // Location Tab
            _buildLocationTab(),
            // Expenses Tab
            _buildExpenseTab(),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: () => _showAddItineraryDialog(context),
              child: const Icon(Icons.add),
            )
          : _tabController.index == 3
              ? FloatingActionButton(
                  onPressed: () => _showAddExpenseDialog(context),
                  child: const Icon(Icons.add),
                )
              : null,
    );
  }

  Widget _buildExpenseTab() {
    final expenses = ref.watch(expensesProvider);

    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 64,
              color: AppColors.textPrimary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No expenses yet',
              style: GoogleFonts.rubik(
                color: AppColors.textPrimary.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Track expenses here',
              style: GoogleFonts.rubik(
                color: AppColors.textSecondary.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final balances =
        ref.read(expensesProvider.notifier).calculateBalances(expenses);
    final totalExpenses =
        expenses.fold(0.0, (sum, expense) => sum + expense.amount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.deepTeal, AppColors.deepTeal.withBlue(100)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepTeal.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Expenses',
                style: GoogleFonts.rubik(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${totalExpenses.toStringAsFixed(2)}',
                style: GoogleFonts.rubik(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${expenses.length} transaction${expenses.length != 1 ? 's' : ''}',
                style: GoogleFonts.rubik(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Who Owes Whom Section
        if (balances.isNotEmpty) ...[
          Text(
            'Settlement Summary',
            style: GoogleFonts.rubik(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...balances.entries.expand((debtor) {
            return debtor.value.entries.map((creditor) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softTeal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.softTeal, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.softTeal.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: AppColors.deepTeal,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${debtor.key} owes ${creditor.key}',
                        style: GoogleFonts.rubik(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '\$${creditor.value.toStringAsFixed(2)}',
                      style: GoogleFonts.rubik(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          }).toList(),
          const SizedBox(height: 20),
        ],

        // Expense List
        Text(
          'All Expenses',
          style: GoogleFonts.rubik(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...expenses.map((expense) {
          return Dismissible(
            key: Key(expense.id),
            background: Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.coralRed,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              ref.read(expensesProvider.notifier).deleteExpense(expense.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Deleted ${expense.description}'),
                  backgroundColor: AppColors.coralRed,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lightGray, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(expense.category)
                              .withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getCategoryIcon(expense.category),
                          color: _getCategoryColor(expense.category),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.description,
                              style: GoogleFonts.rubik(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              expense.category,
                              style: GoogleFonts.rubik(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '\$${expense.amount.toStringAsFixed(2)}',
                        style: GoogleFonts.rubik(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Paid by ${expense.paidBy}',
                        style: GoogleFonts.rubik(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.people,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Split ${expense.splitBetween.length} ways',
                        style: GoogleFonts.rubik(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (expense.notes != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      expense.notes!,
                      style: GoogleFonts.rubik(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Materials':
        return Icons.build;
      case 'Tools':
        return Icons.build_circle;
      case 'Labor':
        return Icons.people;
      case 'Transport':
        return Icons.directions_car;
      case 'Permit':
        return Icons.assignment;
      default:
        return Icons.attach_money;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Materials':
        return AppColors.architecturalBeige;
      case 'Tools':
        return AppColors.softTeal;
      case 'Labor':
        return AppColors.coralRed;
      case 'Transport':
        return AppColors.warning;
      case 'Permit':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showAddExpenseDialog(BuildContext context) {
    final tripRepo = ref.read(tripRepositoryProvider);
    final currentTrip = tripRepo.getAllTrips().firstWhere(
          (t) => t.id == widget.trip.id,
          orElse: () => widget.trip,
        );

    final descriptionController = TextEditingController();
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    String selectedCategory = 'Materials';
    String paidBy =
        currentTrip.memberIds.isNotEmpty ? currentTrip.memberIds.first : 'Me';
    List<String> splitBetween = List.from(
        currentTrip.memberIds.isNotEmpty ? currentTrip.memberIds : ['Me']);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.adventureOrange, width: 2),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adventureOrange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.add_card,
                  color: AppColors.adventureOrange,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Expense',
                style: GoogleFonts.rubik(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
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
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description*',
                    prefixIcon: const Icon(Icons.description),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: 'Amount*',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ['Materials', 'Tools', 'Labor', 'Transport', 'Permit']
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedCategory = value!);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: paidBy,
                  decoration: InputDecoration(
                    labelText: 'Paid by',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: (currentTrip.memberIds.isNotEmpty
                          ? currentTrip.memberIds
                          : ['Me'])
                      .map((member) =>
                          DropdownMenuItem(value: member, child: Text(member)))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() => paidBy = value!);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Split between:',
                      style: GoogleFonts.rubik(
                          fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          final allMembers = currentTrip.memberIds.isNotEmpty
                              ? currentTrip.memberIds
                              : ['Me'];
                          if (splitBetween.length == allMembers.length) {
                            // If all selected, deselect all except first
                            splitBetween = [allMembers.first];
                          } else {
                            // Select all
                            splitBetween = List.from(allMembers);
                          }
                        });
                      },
                      icon: Icon(
                        splitBetween.length ==
                                (currentTrip.memberIds.isNotEmpty
                                        ? currentTrip.memberIds
                                        : ['Me'])
                                    .length
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 18,
                      ),
                      label: Text(
                        'Select All',
                        style: GoogleFonts.rubik(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (currentTrip.memberIds.isNotEmpty
                          ? currentTrip.memberIds
                          : ['Me'])
                      .map((member) {
                    final isSelected = splitBetween.contains(member);
                    return FilterChip(
                      label: Text(member),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          if (selected) {
                            splitBetween.add(member);
                          } else {
                            if (splitBetween.length > 1) {
                              splitBetween.remove(member);
                            }
                          }
                        });
                      },
                      selectedColor: AppColors.softTeal.withOpacity(0.3),
                      checkmarkColor: AppColors.deepTravelBlue,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
                    prefixIcon: const Icon(Icons.notes),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.rubik()),
            ),
            ElevatedButton(
              onPressed: () {
                if (descriptionController.text.isEmpty ||
                    amountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Description and amount are required!'),
                      backgroundColor: AppColors.coralRed,
                    ),
                  );
                  return;
                }

                final amount = double.tryParse(amountController.text);
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please enter a valid amount'),
                      backgroundColor: AppColors.coralRed,
                    ),
                  );
                  return;
                }

                final newExpense = Expense(
                  id: DateTime.now().toString(),
                  description: descriptionController.text,
                  amount: amount,
                  paidBy: paidBy,
                  splitBetween: splitBetween,
                  category: selectedCategory,
                  date: DateTime.now(),
                  notes: notesController.text.isEmpty
                      ? null
                      : notesController.text,
                );

                ref.read(expensesProvider.notifier).addExpense(newExpense);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Expense added!'),
                    backgroundColor: AppColors.softTeal,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(),
              child: Text('Add', style: GoogleFonts.rubik()),
            ),
          ],
        ),
      ),
    );
  }
}

// Sticky TabBar Delegate for SliverPersistentHeader
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.surface,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return false;
  }
}
