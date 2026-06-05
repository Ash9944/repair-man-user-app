// ================================================================
// Fixzo — BOOKING MODELS
// Shared data models for the entire booking flow.
// ================================================================

// ── Mechanic ──────────────────────────────────────────────────
class MechanicModel {
  final String id;
  final String name;
  final String? profileImage;
  final double rating;
  final int completedJobs;
  final double distanceKm;
  final String vehicleSpecialty;
  final double lat;
  final double lng;
  final bool isAvailable;
  final String? phone;

  const MechanicModel({
    required this.id,
    required this.name,
    this.profileImage,
    required this.rating,
    required this.completedJobs,
    required this.distanceKm,
    required this.vehicleSpecialty,
    required this.lat,
    required this.lng,
    required this.isAvailable,
    this.phone,
  });

  factory MechanicModel.fromJson(Map<String, dynamic> j) => MechanicModel(
    id: j['id'] ?? '',
    name: j['name'] ?? 'Unknown',
    profileImage: j['profileImage'],
    rating: (j['rating'] ?? 0).toDouble(),
    completedJobs: j['completedJobs'] ?? 0,
    distanceKm: (j['distanceKm'] ?? 0).toDouble(),
    vehicleSpecialty: j['vehicleSpecialty'] ?? 'All Vehicles',
    lat: (j['lat'] ?? 0).toDouble(),
    lng: (j['lng'] ?? 0).toDouble(),
    isAvailable: j['isAvailable'] ?? false,
    phone: j['phone'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'profileImage': profileImage,
    'rating': rating,
    'completedJobs': completedJobs,
    'distanceKm': distanceKm,
    'vehicleSpecialty': vehicleSpecialty,
    'lat': lat,
    'lng': lng,
    'isAvailable': isAvailable,
    'phone': phone,
  };
}

// ── Booking Status ────────────────────────────────────────────
enum BookingStatus {
  pending, // Created, waiting for mechanic to accept
  accepted, // Mechanic accepted, waiting for OTP verification
  inProgress, // OTP verified, job in progress
  completed, // Job done, invoice sent
  disputed, // Customer raised dispute
  cancelled; // Rejected or timed out

  static BookingStatus fromString(String s) {
    switch (s) {
      case 'accepted':
        return BookingStatus.accepted;
      case 'in_progress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'disputed':
        return BookingStatus.disputed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Waiting for Mechanic';
      case BookingStatus.accepted:
        return 'Mechanic on the Way';
      case BookingStatus.inProgress:
        return 'Job in Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.disputed:
        return 'Dispute Raised';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

// ── Invoice ───────────────────────────────────────────────────
class InvoiceItem {
  final String description;
  final String type; // 'labour' | 'parts' | 'service' | 'tax'
  final double amount;
  final int quantity;

  const InvoiceItem({
    required this.description,
    required this.type,
    required this.amount,
    this.quantity = 1,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> j) => InvoiceItem(
    description: j['description'] ?? '',
    type: j['type'] ?? 'service',
    amount: (j['amount'] ?? 0).toDouble(),
    quantity: j['quantity'] ?? 1,
  );

  Map<String, dynamic> toJson() => {
    'description': description,
    'type': type,
    'amount': amount,
    'quantity': quantity,
  };

  double get total => amount * quantity;
}

class Invoice {
  final String bookingId;
  final List<InvoiceItem> items;
  final double subtotal;
  final double taxRate;
  final double tax;
  final double total;
  final String status; // 'pending_payment' | 'paid' | 'disputed'

  const Invoice({
    required this.bookingId,
    required this.items,
    required this.subtotal,
    required this.taxRate,
    required this.tax,
    required this.total,
    required this.status,
  });

  factory Invoice.fromJson(Map<String, dynamic> j) {
    final items = (j['items'] as List? ?? [])
        .map((i) => InvoiceItem.fromJson(i))
        .toList();
    return Invoice(
      bookingId: j['bookingId'] ?? '',
      items: items,
      subtotal: (j['subtotal'] ?? 0).toDouble(),
      taxRate: (j['taxRate'] ?? 0).toDouble(),
      tax: (j['tax'] ?? 0).toDouble(),
      total: (j['total'] ?? 0).toDouble(),
      status: j['status'] ?? 'pending_payment',
    );
  }
}

// ── Booking ───────────────────────────────────────────────────
class BookingModel {
  final String id;
  final String status;
  final String vehicleType;
  final List<String> issues;
  final double lat;
  final double lng;
  final String address;
  final String? otp;
  final MechanicModel? mechanic;
  final Invoice? invoice;
  final DateTime? createdAt;

  const BookingModel({
    required this.id,
    required this.status,
    required this.vehicleType,
    required this.issues,
    required this.lat,
    required this.lng,
    required this.address,
    this.otp,
    this.mechanic,
    this.invoice,
    this.createdAt,
  });

  BookingStatus get bookingStatus => BookingStatus.fromString(status);

  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
    id: j['id'] ?? '',
    status: j['status'] ?? 'pending',
    vehicleType: j['vehicleType'] ?? '',
    issues: List<String>.from(j['issues'] ?? []),
    lat: (j['lat'] ?? 0).toDouble(),
    lng: (j['lng'] ?? 0).toDouble(),
    address: j['address'] ?? '',
    otp: j['otp'],
    mechanic: j['mechanic'] != null
        ? MechanicModel.fromJson(j['mechanic'])
        : null,
    invoice: j['invoice'] != null ? Invoice.fromJson(j['invoice']) : null,
    createdAt: j['createdAt'] != null
        ? DateTime.tryParse(j['createdAt'])
        : null,
  );
}
