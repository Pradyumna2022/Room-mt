import 'package:equatable/equatable.dart';

class RoomModel extends Equatable {
  final String id;
  final String roomNumber;
  final String floor;
  final int capacity;
  final int currentOccupantsCount;
  final double rentPerPerson;
  final String notes;

  const RoomModel({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.capacity,
    this.currentOccupantsCount = 0,
    required this.rentPerPerson,
    this.notes = '',
  });

  bool get isFull => currentOccupantsCount >= capacity;
  int get availableBeds => (capacity - currentOccupantsCount).clamp(0, capacity);

  RoomModel copyWith({
    String? id,
    String? roomNumber,
    String? floor,
    int? capacity,
    int? currentOccupantsCount,
    double? rentPerPerson,
    String? notes,
  }) {
    return RoomModel(
      id: id ?? this.id,
      roomNumber: roomNumber ?? this.roomNumber,
      floor: floor ?? this.floor,
      capacity: capacity ?? this.capacity,
      currentOccupantsCount: currentOccupantsCount ?? this.currentOccupantsCount,
      rentPerPerson: rentPerPerson ?? this.rentPerPerson,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomNumber': roomNumber,
      'floor': floor,
      'capacity': capacity,
      'currentOccupantsCount': currentOccupantsCount,
      'rentPerPerson': rentPerPerson,
      'notes': notes,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map, String docId) {
    return RoomModel(
      id: docId,
      roomNumber: map['roomNumber'] ?? '',
      floor: map['floor'] ?? '',
      capacity: (map['capacity'] ?? 1) as int,
      currentOccupantsCount: (map['currentOccupantsCount'] ?? 0) as int,
      rentPerPerson: (map['rentPerPerson'] ?? 0.0).toDouble(),
      notes: map['notes'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        roomNumber,
        floor,
        capacity,
        currentOccupantsCount,
        rentPerPerson,
        notes,
      ];
}
