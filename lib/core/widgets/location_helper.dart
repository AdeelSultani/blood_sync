import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationHelper {
 
  static Future<LatLng?> getPointFromAddress(String address) async {
    try {
      final List<Location> locations = await locationFromAddress(address);
      if (locations.isEmpty) return null;

      final Location loc = locations.first;
      return LatLng(loc.latitude, loc.longitude);
    } catch (e) {
      return null; 
    }
  }

 
  static Future<String?> getAddressFromPoint(LatLng point) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isEmpty) return null;

      final Placemark place = placemarks.first;

      // sirf non-empty parts join karo
      final String address = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
      ].where((e) => e != null && e.isNotEmpty).join(', ');

      return address.isEmpty ? null : address;
    } catch (e) {
      return null;
    }
  }
}