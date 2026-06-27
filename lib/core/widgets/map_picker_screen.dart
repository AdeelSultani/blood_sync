import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../core/constants/app_colors.dart';

class MapPickerScreen extends StatefulWidget {
  final Color primaryColor;

  const MapPickerScreen({super.key, this.primaryColor = AppColors.primaryRed});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? _mapController;
  LatLng _selectedPosition = const LatLng(33.6844, 73.0479); // default: Islamabad
  String _selectedAddress = "Move map to select location";
  bool _isLoadingAddress = false;
  bool _isLoadingCurrentLocation = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingCurrentLocation = false);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingCurrentLocation = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final newPosition = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedPosition = newPosition;
        _isLoadingCurrentLocation = false;
      });

      _mapController?.animateCamera(CameraUpdate.newLatLng(newPosition));
      _updateAddress(newPosition);
    } catch (e) {
      setState(() => _isLoadingCurrentLocation = false);
    }
  }

  Future<void> _updateAddress(LatLng position) async {
    setState(() => _isLoadingAddress = true);
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address = [place.street, place.locality, place.administrativeArea]
            .where((e) => e != null && e.isNotEmpty)
            .join(", ");

        setState(() => _selectedAddress = address.isEmpty ? "Unknown location" : address);
      }
    } catch (e) {
      setState(() => _selectedAddress = "Could not fetch address");
    } finally {
      setState(() => _isLoadingAddress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.primaryColor,
        foregroundColor: AppColors.white,
        title: Text("Pick Your Location", style: TextStyle(fontSize: 16.sp)),
      ),
      body: _isLoadingCurrentLocation
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(target: _selectedPosition, zoom: 15),
                  onMapCreated: (controller) => _mapController = controller,
                  onCameraMove: (position) => _selectedPosition = position.target,
                  onCameraIdle: () => _updateAddress(_selectedPosition),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                ),
                // fixed center pin — map move hota hai, pin center pe fixed rehta hai
                Center(
                  child: Icon(Icons.location_pin, color: widget.primaryColor, size: 45.sp),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Selected Location",
                            style: TextStyle(fontSize: 12.sp, color: AppColors.grey)),
                        SizedBox(height: 4.h),
                        _isLoadingAddress
                            ? SizedBox(height: 20.h, child: const LinearProgressIndicator())
                            : Text(
                                _selectedAddress,
                                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                              ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            onPressed: _isLoadingAddress
                                ? null
                                : () {
                                    Navigator.pop(context, {
                                      'address': _selectedAddress,
                                      'lat': _selectedPosition.latitude,
                                      'lng': _selectedPosition.longitude,
                                    });
                                  },
                            child: Text(
                              "Confirm Location",
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}