import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LatLngResult {
  final double lat;
  final double lng;
  const LatLngResult({required this.lat, required this.lng});
}

class MapServices {
  Future<Position> determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition();
  }

  /// Geocodes a free-text [query] and returns the first result's coordinates.
  /// Throws if no results found.
  Future<LatLngResult> getLatLngFromAddress(String query) async {
    final locations = await locationFromAddress(query);
    if (locations.isEmpty) throw Exception('No location found for "$query"');
    final loc = locations.first;
    return LatLngResult(lat: loc.latitude, lng: loc.longitude);
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      } else {
        return 'No address found';
      }
    } catch (e) {
      print(e);
      return 'Error occurred: $e';
    }
  }
}
