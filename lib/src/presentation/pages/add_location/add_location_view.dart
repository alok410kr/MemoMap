import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:memomap/src/core/utils/save_note_options.dart';
import 'package:memomap/src/domain/entities/note.dart';
import 'package:memomap/src/presentation/providers/note_provider.dart';
import 'package:provider/provider.dart';

class MapScreen extends StatefulWidget {
  final String NoteId;
  final Function(LatLng) onLocationSelected;

  const MapScreen(
      {super.key, required this.onLocationSelected, required this.NoteId});

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _controller;
  late LatLng _initialCameraPosition;
  bool _isLoading = true;
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  LatLng? _selectedLocation;

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  List<Location> _searchResults = [];
  bool _isSearching = false;
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _initialCameraPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
    } catch (error) {
      print("Error getting location: $error");
      setState(() {
        // Fallback to a default location if GPS fails
        _initialCameraPosition = const LatLng(23.1785, 80.0228);
        _isLoading = false;
      });
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      List<Location> locations = await locationFromAddress(query);
      setState(() {
        _searchResults = locations;
        _showSearchResults = locations.isNotEmpty;
        _isSearching = false;
      });
    } catch (e) {
      print('Search error: $e');
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
        _isSearching = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location not found. Try a different search.'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  Future<void> _goToSearchResult(Location location) async {
    final latLng = LatLng(location.latitude, location.longitude);

    setState(() {
      _showSearchResults = false;
      _searchController.clear();
    });

    // Move camera to the location
    _controller?.animateCamera(
      CameraUpdate.newLatLngZoom(latLng, 16),
    );

    // Select this location
    _onLocationSelected(latLng);
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Note? localNote;
    try {
      localNote =
          noteProvider.notes.firstWhere((note) => note.noteId == widget.NoteId);
    } catch (e) {
      print('Note not found: ${widget.NoteId}');
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.grey[300] : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Select Location',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color:
                isDarkMode ? const Color(0xFF1B2838) : const Color(0xFFE4E7EC),
            height: 1,
          ),
        ),
        actions: [
          if (_selectedLocation != null)
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check, color: Color(0xFF156FEE)),
              label: const Text(
                'Done',
                style: TextStyle(
                  color: Color(0xFF156FEE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF156FEE),
              ),
            )
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: localNote != null &&
                            localNote.address != 'No Location Selected'
                        ? LatLng(localNote.latitude, localNote.longitude)
                        : _initialCameraPosition,
                    zoom: 15,
                  ),
                  onMapCreated: (controller) {
                    setState(() {
                      _controller = controller;
                    });
                  },
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false, // We'll add our own button
                  markers: _markers,
                  circles: _circles,
                  onTap: (LatLng location) {
                    _onLocationSelected(location);
                    setState(() {
                      _showSearchResults = false;
                    });
                  },
                ),

                // Search bar at the top
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search for a location...',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            prefixIcon: const Icon(Icons.search,
                                color: Color(0xFF156FEE)),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear,
                                        color: Colors.grey),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchResults = [];
                                        _showSearchResults = false;
                                      });
                                    },
                                  )
                                : (_isSearching
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF156FEE),
                                          ),
                                        ),
                                      )
                                    : null),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          onSubmitted: _searchLocation,
                          onChanged: (value) {
                            setState(() {}); // Update suffix icon
                          },
                        ),
                      ),

                      // Search results dropdown
                      if (_showSearchResults && _searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: _searchResults.length > 5
                                ? 5
                                : _searchResults.length,
                            itemBuilder: (context, index) {
                              final location = _searchResults[index];
                              return ListTile(
                                leading: const Icon(Icons.location_on,
                                    color: Color(0xFF156FEE)),
                                title: Text(
                                  '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Text(
                                  'Tap to select this location',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[600]),
                                ),
                                onTap: () => _goToSearchResult(location),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                // My location button
                Positioned(
                  right: 16,
                  bottom: 120,
                  child: FloatingActionButton.small(
                    heroTag: 'my_location',
                    backgroundColor: Colors.white,
                    onPressed: () async {
                      try {
                        Position position = await Geolocator.getCurrentPosition(
                            desiredAccuracy: LocationAccuracy.high);
                        final latLng =
                            LatLng(position.latitude, position.longitude);
                        _controller?.animateCamera(
                          CameraUpdate.newLatLngZoom(latLng, 16),
                        );
                      } catch (e) {
                        print('Error getting location: $e');
                      }
                    },
                    child:
                        const Icon(Icons.my_location, color: Color(0xFF156FEE)),
                  ),
                ),

                // Instruction banner at the bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF156FEE).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                _selectedLocation == null
                                    ? Icons.touch_app
                                    : Icons.check_circle,
                                color: const Color(0xFF156FEE),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedLocation == null
                                        ? 'Search or tap on the map'
                                        : 'Location selected!',
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    _selectedLocation == null
                                        ? 'Select a location to set reminder'
                                        : 'Tap Done to save or select different location',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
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
    );
  }

  void _onLocationSelected(LatLng location) async {
    setState(() {
      _selectedLocation = location;
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: location,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    });

    // Save the location
    await _saveLocation(location);

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              const Text('Location saved successfully'),
            ],
          ),
          backgroundColor: const Color(0xFF156FEE),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _saveLocation(LatLng location) async {
    try {
      String address = await _getAddress(location);
      print('🗺️ MAP SCREEN - Saving location');
      print('   📍 Location: ${location.latitude}, ${location.longitude}');
      print('   📮 Address: $address');
      print('   🆔 Note ID: ${widget.NoteId}');

      if (widget.NoteId.isNotEmpty) {
        NoteUtils.updateNoteLocation(context, widget.NoteId, address, location);
        print('   ✅ Location update called');
      } else {
        print('   ❌ Note ID is empty, cannot save location');
      }
    } catch (e) {
      print('   ❌ Error saving location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String> _getAddress(LatLng location) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(location.latitude, location.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = <String>[];

        if (place.street != null && place.street!.isNotEmpty) {
          parts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          parts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        }

        return parts.isNotEmpty ? parts.join(', ') : 'Selected Location';
      }
      return 'Selected Location';
    } catch (e) {
      print('Error getting address: $e');
      return 'Selected Location';
    }
  }
}
