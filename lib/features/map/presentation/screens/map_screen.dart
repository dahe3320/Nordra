import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/presentation/provider/trip_provider.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/custom_app_bar.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  String _mapType = 'street'; // street, satellite
  bool _showProjects = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Location services are disabled',
                style: GoogleFonts.rubik(),
              ),
              backgroundColor: AppColors.coralRed,
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingLocation = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Location permission denied',
                  style: GoogleFonts.rubik(),
                ),
                backgroundColor: AppColors.coralRed,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });

      // Center map on current location
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        13.0,
      );
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error getting location: $e',
              style: GoogleFonts.rubik(),
            ),
            backgroundColor: AppColors.coralRed,
          ),
        );
      }
    }
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // Add project location markers
    if (_showProjects) {
      final projectRepo = ref.watch(tripRepositoryProvider);
      final projects = projectRepo.getAllProjects();
      for (var project in projects) {
        // Show project site location if available
        if (project.latitude != null && project.longitude != null) {
          markers.add(
            Marker(
              point: LatLng(
                project.latitude!,
                project.longitude!,
              ),
              width: 45,
              height: 45,
              builder: (context) => GestureDetector(
                onTap: () => _showMarkerInfo(
                  project.name,
                  'Construction Project',
                  '${project.phases.length} phases',
                  AppColors.architecturalBeige,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.architecturalBeige,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.construction,
                    color: AppColors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          );
        }

        // Also show phase locations within the project
        for (var phase in project.phases) {
          if (phase.latitude != null && phase.longitude != null) {
            markers.add(
              Marker(
                point: LatLng(
                  phase.latitude!,
                  phase.longitude!,
                ),
                width: 40,
                height: 40,
                builder: (context) => GestureDetector(
                  onTap: () => _showMarkerInfo(
                    phase.title,
                    'Phase: ${project.name}',
                    phase.location,
                    AppColors.deepTeal,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.deepTeal,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.place,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            );
          }
        }
      }
    }

    // Add current location marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          point: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          width: 50,
          height: 50,
          builder: (context) => Container(
            decoration: BoxDecoration(
              color: AppColors.softTeal,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.my_location,
              color: AppColors.white,
              size: 24,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  void _showMarkerInfo(String title, String type, String details, Color color) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: color, width: 2),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                type.contains('Project') ? Icons.construction : Icons.place,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.rubik(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepTravelBlue,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type,
              style: GoogleFonts.rubik(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              details,
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: AppColors.darkGray,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Map',
        actions: [
          // Map type toggle
          PopupMenuButton<String>(
            icon: const Icon(Icons.layers, size: 26),
            onSelected: (value) {
              setState(() => _mapType = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'street',
                child: Row(
                  children: [
                    Icon(
                      Icons.map,
                      color: _mapType == 'street'
                          ? AppColors.adventureOrange
                          : AppColors.darkGray,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Street Map',
                      style: GoogleFonts.rubik(
                        fontWeight: _mapType == 'street'
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'satellite',
                child: Row(
                  children: [
                    Icon(
                      Icons.satellite_alt,
                      color: _mapType == 'satellite'
                          ? AppColors.adventureOrange
                          : AppColors.darkGray,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Satellite',
                      style: GoogleFonts.rubik(
                        fontWeight: _mapType == 'satellite'
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _currentPosition != null
                  ? LatLng(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                    )
                  : const LatLng(51.5074, -0.1278), // Default to London
              zoom: 13.0,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: _mapType == 'street'
                    ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
                    : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName:
                    'com.example.digital_trip_planner_travel_group',
              ),
              MarkerLayer(
                markers: _buildMarkers(),
              ),
            ],
          ),

          // Loading indicator
          if (_isLoadingLocation)
            Container(
              color: AppColors.deepTravelBlue.withOpacity(0.8),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.adventureOrange,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Getting your location...',
                      style: GoogleFonts.rubik(
                        fontSize: 16,
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Filter Button
          Positioned(
            top: 16,
            right: 16,
            child: _buildFilterButton(
              icon: Icons.construction,
              label: 'Projects',
              color: AppColors.architecturalBeige,
              isActive: _showProjects,
              onTap: () {
                setState(() => _showProjects = !_showProjects);
              },
            ),
          ),

          // Legend
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lightGray, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.architecturalBeige,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Project Site',
                        style: GoogleFonts.rubik(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.deepTravelBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.deepTeal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Phase Location',
                        style: GoogleFonts.rubik(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.deepTravelBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.softTeal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Your Location',
                        style: GoogleFonts.rubik(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.deepTravelBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        backgroundColor: AppColors.architecturalBeige,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Widget _buildFilterButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.white : color,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.rubik(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
