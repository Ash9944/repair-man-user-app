// ================================================================
// Fixzo — USER BOOKING SERVICE
//
// ┌─────────────────────────────────────────────────────────────┐
// │  API CONFIGURATION — Update endpoints below to match your  │
// │  backend. Every method documents its HTTP verb + payload.  │
// └─────────────────────────────────────────────────────────────┘
// ================================================================

import 'package:repair_man_test/api/httpRequests.dart';
import 'package:repair_man_test/models/booking.model.dart';

class BookingService {
  // ── Endpoint constants ───────────────────────────────────────
  // Change these strings to your actual backend routes.

  /// GET  — Body: { lat, lng, vehicleType, issues[] }
  static const _findMechanics = '/mechanics/nearby';

  /// POST — Body: { lat, lng, address, vehicleType, issues[], mechanicId }
  static const _createBooking = '/bookings/create';

  /// GET  — Path param: bookingId
  /// Returns: { id, status, mechanic?, otp?, invoice? }
  static const _bookingStatus = '/bookings/:id/status';

  /// GET  — Path param: bookingId
  /// Returns: { otp: "1234" }
  static const _bookingOTP = '/bookings/:id/otp';

  /// POST — Path param: bookingId
  /// Returns: { success: true }
  static const _payBooking = '/bookings/:id/pay';

  /// POST — Path param: bookingId, Body: { reason }
  /// Returns: { success: true }
  static const _raiseDispute = '/bookings/:id/dispute';

  // ── Helper ───────────────────────────────────────────────────
  static String _path(String tpl, String id) => tpl.replaceFirst(':id', id);

  // ── Public API ───────────────────────────────────────────────

  /// Fetches mechanics near [lat]/[lng] matching [vehicleType].
  /// [issues] is the list of selected service types.
  static Future<List<MechanicModel>> findNearbyMechanics({
    required double lat,
    required double lng,
    required String vehicleType,
    required List<String> issues,
  }) async {
    final api = await ApiClient.create();
    final res = await api.get(
      _findMechanics,
      queryParams: {
        'lat': lat,
        'lng': lng,
        'vehicleType': vehicleType,
        'issues': issues.join(','),
      },
    );
    final List data = res.data is List
        ? res.data
        : (res.data['mechanics'] ?? []);
    return data.map((m) => MechanicModel.fromJson(m)).toList();
  }

  /// Creates a new booking for the selected [mechanicId].
  /// Returns the new [BookingModel] (contains the booking id).
  static Future<BookingModel> createBooking({
    required double lat,
    required double lng,
    required String address,
    required String vehicleType,
    required List<String> issues,
    required String mechanicId,
  }) async {
    final api = await ApiClient.create();
    final res = await api.post(
      _createBooking,
      data: {
        'lat': lat,
        'lng': lng,
        'address': address,
        'vehicleType': vehicleType,
        'issues': issues,
        'mechanicId': mechanicId,
      },
    );
    return BookingModel.fromJson(res.data['booking'] ?? res.data);
  }

  /// Polls the current status of [bookingId].
  /// Call this every 5 s on the waiting / active screens.
  static Future<BookingModel> getBookingStatus(String bookingId) async {
    final api = await ApiClient.create();
    final res = await api.get(_path(_bookingStatus, bookingId));
    return BookingModel.fromJson(res.data['booking'] ?? res.data);
  }

  /// Returns the OTP string the customer shows to the mechanic.
  static Future<String> getBookingOTP(String bookingId) async {
    final api = await ApiClient.create();
    final res = await api.get(_path(_bookingOTP, bookingId));
    return res.data['otp']?.toString() ?? '';
  }

  /// Marks the booking as paid.
  static Future<void> payBooking(String bookingId) async {
    final api = await ApiClient.create();
    await api.post(_path(_payBooking, bookingId), data: {});
  }

  /// Raises a dispute with an optional [reason].
  static Future<void> raiseDispute(
    String bookingId, {
    String reason = '',
  }) async {
    final api = await ApiClient.create();
    await api.post(_path(_raiseDispute, bookingId), data: {'reason': reason});
  }
}
