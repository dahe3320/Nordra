import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/trip_model.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/itinerary_item.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/presentation/provider/contractor_provider.dart';

class TripTimelineView extends ConsumerStatefulWidget {
  final Trip trip;

  const TripTimelineView({Key? key, required this.trip}) : super(key: key);

  @override
  ConsumerState<TripTimelineView> createState() => _TripTimelineViewState();
}

class _TripTimelineViewState extends ConsumerState<TripTimelineView> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  late Map<DateTime, List<ItineraryItem>> _events;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.trip.startDate;
    _selectedDay = widget.trip.startDate;
    _events = _groupEventsByDay();
  }

  Map<DateTime, List<ItineraryItem>> _groupEventsByDay() {
    Map<DateTime, List<ItineraryItem>> events = {};
    for (var item in widget.trip.itinerary) {
      final date = DateTime(
        item.dateTime.year,
        item.dateTime.month,
        item.dateTime.day,
      );
      if (events[date] == null) {
        events[date] = [];
      }
      events[date]!.add(item);
    }
    // Sort events by time for each day
    events.forEach((key, value) {
      value.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    });
    return events;
  }

  List<ItineraryItem> _getEventsForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _events[date] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Calendar
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TableCalendar(
            firstDay: widget.trip.startDate,
            lastDay: widget.trip.endDate,
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.softTeal.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.adventureOrange,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: AppColors.deepTravelBlue,
                shape: BoxShape.circle,
              ),
              outsideDaysVisible: false,
            ),
            headerStyle: HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
              titleTextStyle: GoogleFonts.rubik(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.deepTravelBlue,
              ),
              leftChevronIcon: const Icon(
                Icons.chevron_left,
                color: AppColors.deepTravelBlue,
              ),
              rightChevronIcon: const Icon(
                Icons.chevron_right,
                color: AppColors.deepTravelBlue,
              ),
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
          ),
        ),

        // Selected Day Info
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 20,
                color: AppColors.adventureOrange,
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('EEEE, MMMM d, y').format(_selectedDay),
                style: GoogleFonts.rubik(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepTravelBlue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Events for selected day
        Expanded(
          child: _buildEventsList(),
        ),
      ],
    );
  }

  Widget _buildEventsList() {
    final events = _getEventsForDay(_selectedDay);

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 64,
              color: AppColors.textPrimary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No phases planned for this day',
              style: GoogleFonts.rubik(
                fontSize: 16,
                color: AppColors.textSecondary.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        final isFirst = index == 0;
        final isLast = index == events.length - 1;

        return _buildTimelineItem(event, isFirst, isLast);
      },
    );
  }

  Widget _buildTimelineItem(ItineraryItem item, bool isFirst, bool isLast) {
    final dateRange = item.endDate != null
        ? '${DateFormat('MMM d').format(item.startDate)} - ${DateFormat('MMM d').format(item.endDate!)}'
        : DateFormat('MMM d').format(item.startDate);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line
          SizedBox(
            width: 60,
            child: Column(
              children: [
                // Time/Date
                Text(
                  DateFormat('HH:mm').format(item.startDate),
                  style: GoogleFonts.rubik(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepTeal,
                  ),
                ),
                const SizedBox(height: 4),
                // Dot with completion status
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: item.isCompleted
                        ? AppColors.softTeal
                        : AppColors.architecturalBeige,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (item.isCompleted
                                ? AppColors.softTeal
                                : AppColors.architecturalBeige)
                            .withOpacity(0.3),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: item.isCompleted
                      ? const Icon(
                          Icons.check,
                          size: 10,
                          color: Colors.white,
                        )
                      : null,
                ),
                // Line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.lightGray,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Event card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.isCompleted
                      ? AppColors.softMint
                      : AppColors.architecturalBeige,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        item.isCompleted
                            ? Icons.check_circle
                            : Icons.construction,
                        size: 20,
                        color: item.isCompleted
                            ? AppColors.softTeal
                            : AppColors.architecturalBeige,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.rubik(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: item.isCompleted
                                ? AppColors.mediumGray
                                : AppColors.deepTeal,
                            decoration: item.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Date Range
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.softMint.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: AppColors.deepTeal,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dateRange,
                          style: GoogleFonts.rubik(
                            fontSize: 12,
                            color: AppColors.darkGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Location
                  if (item.location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.location_city,
                          size: 16,
                          color: AppColors.architecturalBeige,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.location,
                            style: GoogleFonts.rubik(
                              fontSize: 14,
                              color: AppColors.mediumGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  // Items (Materials & Tasks)
                  if (item.items.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Items: ${item.items.where((i) => i.isCompleted).length}/${item.items.length} completed',
                      style: GoogleFonts.rubik(
                        fontSize: 12,
                        color: AppColors.deepTeal,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  // Notes
                  if (item.notes != null && item.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.notes!,
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: AppColors.darkGray,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  // Contractors
                  if (item.participants.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    () {
                      final contractors = ref.watch(contractorsProvider);
                      final contractorNames = item.participants.map((id) {
                        final contractor =
                            contractors.where((c) => c.id == id).firstOrNull;
                        return contractor != null
                            ? '${Contractor.getRoleIcon(contractor.role)} ${contractor.name}'
                            : 'Unknown';
                      }).join(', ');

                      return Row(
                        children: [
                          const Icon(
                            Icons.engineering,
                            size: 16,
                            color: AppColors.softTeal,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              contractorNames,
                              style: GoogleFonts.rubik(
                                fontSize: 12,
                                color: AppColors.mediumGray,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                    }(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
