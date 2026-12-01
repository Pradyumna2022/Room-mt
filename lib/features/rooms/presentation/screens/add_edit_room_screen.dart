import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/features/rooms/data/models/room_model.dart';
import 'package:rentmt/features/rooms/presentation/bloc/room_bloc.dart';
import 'package:rentmt/features/rooms/presentation/bloc/room_event.dart';

class AddEditRoomScreen extends StatefulWidget {
  final RoomModel? room;
  const AddEditRoomScreen({super.key, this.room});

  @override
  State<AddEditRoomScreen> createState() => _AddEditRoomScreenState();
}

class _AddEditRoomScreenState extends State<AddEditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roomNumberController;
  late final TextEditingController _floorController;
  late final TextEditingController _capacityController;
  late final TextEditingController _rentController;
  late final TextEditingController _notesController;

  bool get isEditing => widget.room != null;

  @override
  void initState() {
    super.initState();
    _roomNumberController = TextEditingController(text: widget.room?.roomNumber ?? '');
    _floorController = TextEditingController(text: widget.room?.floor ?? '');
    _capacityController = TextEditingController(
      text: widget.room?.capacity.toString() ?? '2',
    );
    _rentController = TextEditingController(
      text: widget.room?.rentPerPerson.toStringAsFixed(0) ?? '3000',
    );
    _notesController = TextEditingController(text: widget.room?.notes ?? '');
  }

  @override
  void dispose() {
    _roomNumberController.dispose();
    _floorController.dispose();
    _capacityController.dispose();
    _rentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveRoom() {
    if (_formKey.currentState!.validate()) {
      final room = RoomModel(
        id: widget.room?.id ?? '',
        roomNumber: _roomNumberController.text.trim(),
        floor: _floorController.text.trim(),
        capacity: int.tryParse(_capacityController.text.trim()) ?? 1,
        currentOccupantsCount: widget.room?.currentOccupantsCount ?? 0,
        rentPerPerson: double.tryParse(_rentController.text.trim()) ?? 0.0,
        notes: _notesController.text.trim(),
      );

      if (isEditing) {
        context.read<RoomBloc>().add(UpdateRoomEvent(room));
      } else {
        context.read<RoomBloc>().add(AddRoomEvent(room));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Room' : 'Add New Room'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _roomNumberController,
                decoration: const InputDecoration(
                  labelText: 'Room Number (e.g. 101, A-1)',
                  prefixIcon: Icon(Icons.meeting_room),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Room number required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _floorController,
                decoration: const InputDecoration(
                  labelText: 'Floor (e.g. Ground, 1st, 2nd)',
                  prefixIcon: Icon(Icons.layers),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Capacity (Beds)',
                        prefixIcon: Icon(Icons.people),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        final n = int.tryParse(val ?? '');
                        if (n == null || n <= 0) return 'Valid beds count';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextFormField(
                      controller: _rentController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Rent / Person (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        final n = double.tryParse(val ?? '');
                        if (n == null || n < 0) return 'Valid rent';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes / Facilities (e.g. Attached washroom, AC)',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saveRoom,
                child: Text(
                  isEditing ? 'Save Changes' : 'Create Room',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
