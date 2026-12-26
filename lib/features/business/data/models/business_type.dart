import 'package:flutter/material.dart';

/// Supported business verticals powered by the same core RoomP engine.
enum BusinessType {
  roomPg,
  gym,
  library,
  labour,
  hotel;

  String get storageKey {
    switch (this) {
      case BusinessType.roomPg:
        return 'room_pg';
      case BusinessType.gym:
        return 'gym';
      case BusinessType.library:
        return 'library';
      case BusinessType.labour:
        return 'labour';
      case BusinessType.hotel:
        return 'hotel';
    }
  }

  IconData get icon {
    switch (this) {
      case BusinessType.roomPg:
        return Icons.home_work_rounded;
      case BusinessType.gym:
        return Icons.fitness_center_rounded;
      case BusinessType.library:
        return Icons.local_library_rounded;
      case BusinessType.labour:
        return Icons.engineering_rounded;
      case BusinessType.hotel:
        return Icons.hotel_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case BusinessType.roomPg:
        return const Color(0xFF2563EB);
      case BusinessType.gym:
        return const Color(0xFFEA580C);
      case BusinessType.library:
        return const Color(0xFF7C3AED);
      case BusinessType.labour:
        return const Color(0xFF0D9488);
      case BusinessType.hotel:
        return const Color(0xFF4F46E5);
    }
  }

  static BusinessType? fromStorageKey(String? key) {
    switch (key) {
      case 'room_pg':
        return BusinessType.roomPg;
      case 'gym':
        return BusinessType.gym;
      case 'library':
        return BusinessType.library;
      case 'labour':
        return BusinessType.labour;
      case 'hotel':
        return BusinessType.hotel;
      default:
        return null;
    }
  }
}
