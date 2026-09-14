import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class AttendanceLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String remarks;

  const AttendanceLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.remarks,
  });
}

class LocationService {
  static const double defaultLat = 28.6139;
  static const double defaultLng = 77.2090;
  static const String defaultAddress = "Nyxora HQ, Sector 62, Noida";

  /// Ensures location permissions are requested before proceeding to camera / punch-in
  static Future<bool> ensurePermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services disabled on device.');
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permission denied by user.');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permission permanently denied.');
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('ensurePermission error: $e');
      return false;
    }
  }

  static Future<AttendanceLocation> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled.');
        return const AttendanceLocation(
          latitude: defaultLat,
          longitude: defaultLng,
          address: defaultAddress,
          remarks: "Out Location: $defaultAddress",
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          return const AttendanceLocation(
            latitude: defaultLat,
            longitude: defaultLng,
            address: defaultAddress,
            remarks: "Out Location: $defaultAddress",
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        return const AttendanceLocation(
          latitude: defaultLat,
          longitude: defaultLng,
          address: defaultAddress,
          remarks: "Out Location: $defaultAddress",
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 8),
          ),
        );
      } catch (e) {
        debugPrint('getCurrentPosition timeout or error: $e, trying lastKnownPosition');
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        return const AttendanceLocation(
          latitude: defaultLat,
          longitude: defaultLng,
          address: defaultAddress,
          remarks: "Out Location: $defaultAddress",
        );
      }

      String resolvedAddress = "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
      try {
        final placemarks = await Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 5));

        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final List<String> components = [];

          if (p.subLocality != null && p.subLocality!.isNotEmpty) {
            components.add(p.subLocality!);
          } else if (p.street != null && p.street!.isNotEmpty && !p.street!.contains('+')) {
            components.add(p.street!);
          } else if (p.name != null && p.name!.isNotEmpty && !p.name!.contains('+') && p.name != p.locality) {
            components.add(p.name!);
          }

          if (p.locality != null && p.locality!.isNotEmpty) {
            if (!components.contains(p.locality)) {
              components.add(p.locality!);
            }
          } else if (p.subAdministrativeArea != null && p.subAdministrativeArea!.isNotEmpty) {
            if (!components.contains(p.subAdministrativeArea)) {
              components.add(p.subAdministrativeArea!);
            }
          }

          if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty) {
            if (!components.contains(p.administrativeArea)) {
              components.add(p.administrativeArea!);
            }
          }

          if (components.isNotEmpty) {
            resolvedAddress = components.join(', ');
          }
        }
      } catch (e) {
        debugPrint('Reverse geocoding error: $e');
      }

      return AttendanceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        address: resolvedAddress,
        remarks: "Out Location: $resolvedAddress",
      );
    } catch (e) {
      debugPrint('LocationService unexpected error: $e');
      return const AttendanceLocation(
        latitude: defaultLat,
        longitude: defaultLng,
        address: defaultAddress,
        remarks: "Out Location: $defaultAddress",
      );
    }
  }
}
