import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<bool> isPermissionPermanentlyDenied() async {
    final status = await Geolocator.checkPermission();
    return status == LocationPermission.deniedForever;
  }

  Future<bool> requestPermission() async {
    if (!await isLocationServiceEnabled()) {
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  Future<Position?> getCurrentPosition() async {
    if (!await isLocationServiceEnabled()) {
      return null;
    }

    final permissionGranted = await requestPermission();
    if (!permissionGranted) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 10),
    );
  }

  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return 'Unknown location';

      final place = placemarks.first;
      final components = [
        place.street,
        place.locality,
        place.administrativeArea,
        place.country,
      ];

      return components.where((value) => value != null && value.isNotEmpty).join(', ');
    } catch (_) {
      return 'Unknown location';
    }
  }

  /// Format a full address string for display in the compact Home AppBar.
  /// Keeps village/city, administrative area and country; filters out
  /// street/house numbers and plus-codes like "FQWR+F89".
  String formatAddressForAppBar(String fullAddress) {
    final trimmed = fullAddress.trim();
    if (trimmed.isEmpty) return trimmed;

    // Split the address into comma-separated parts
    final parts = trimmed.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    // Regex to detect plus codes (simple heuristic: contain a '+' with alphanum around it)
    final plusCode = RegExp(r'[A-Z0-9]+\+[A-Z0-9]+', caseSensitive: false);

    // Filter out parts that are likely house numbers or plus codes (contain digits or plus-code pattern)
    final filtered = parts.where((p) {
      if (plusCode.hasMatch(p)) return false;
      // if the part contains a digit and also other letters (like street numbers), exclude it
      if (RegExp(r'\d').hasMatch(p)) return false;
      return true;
    }).toList();

    // If filtering removed everything, fallback to removing only plus codes and leading numbers
    List<String> finalParts = filtered;
    if (finalParts.isEmpty) {
      finalParts = parts.map((p) => p.replaceAll(plusCode, '').trim()).map((p) => p.replaceAll(RegExp(r'^\d+\s*'), '')).where((p) => p.isNotEmpty).toList();
    }

    // Prefer the last up-to-three meaningful parts (village/city, admin area, country)
    if (finalParts.length > 3) {
      finalParts = finalParts.sublist(finalParts.length - 3);
    }

    return finalParts.join(', ');
  }
}
