import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/features/rooms/data/models/room_model.dart';
import 'package:rentmt/features/rooms/presentation/bloc/room_bloc.dart';
import 'package:rentmt/features/rooms/presentation/bloc/room_event.dart';
import 'package:rentmt/features/rooms/presentation/bloc/room_state.dart';
import 'package:rentmt/features/rooms/presentation/screens/add_edit_room_screen.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_state.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        title: Text(l10n.roomsAndBedsTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l10n.addRoomBtn),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditRoomScreen()),
          );
        },
      ),
      body: BlocBuilder<RoomBloc, RoomState>(
        builder: (context, roomState) {
          if (roomState is RoomLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (roomState is RoomLoaded) {
            if (roomState.rooms.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.meeting_room_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      l10n.noRoomsYet,
                      style: TextStyle(fontSize: 16, color: p.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddEditRoomScreen()),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addFirstRoomBtn),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: roomState.rooms.length,
              itemBuilder: (context, index) {
                final room = roomState.rooms[index];
                return _buildRoomCard(context, room);
              },
            );
          }
          if (roomState is RoomError) {
            return Center(child: Text(l10n.errorPrefix(roomState.message)));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildRoomCard(BuildContext context, RoomModel room) {
    final l10n = context.l10n;
    final p = context.palette;
    final isFull = room.isFull;

    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final occupants = (tenantState is TenantLoaded)
            ? tenantState.getTenantsByRoom(room.id)
            : [];

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isFull ? p.border : AppColors.secondary.withOpacity(0.5),
              width: 1.2,
            ),
          ),
          color: p.surface,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.roomNumberTitle(room.roomNumber),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: p.primaryOnSoft,
                              ),
                            ),
                          ),
                          if (room.floor.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.floorShort(room.floor),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textSecondary, fontSize: 13),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isFull
                            ? AppColors.danger.withOpacity(0.12)
                            : AppColors.secondary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isFull ? l10n.roomFullBadge(room.capacity) : l10n.vacantBedsBadge(room.availableBeds),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isFull ? AppColors.danger : AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.currency_rupee, size: 16, color: p.textSecondary),
                    Text(
                      l10n.rentPerPersonLabel(room.rentPerPerson),
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: p.textPrimary),
                    ),
                  ],
                ),
                const Divider(height: 24),
                // Occupants list inside room
                Text(
                  l10n.currentOccupantsLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                if (occupants.isEmpty)
                  Text(
                    l10n.noOccupantsText,
                    style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: occupants.map((t) {
                      return Chip(
                        avatar: CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            t.name.isNotEmpty ? t.name[0].toUpperCase() : '?',
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                        label: Text(t.name, style: TextStyle(fontSize: 12, color: p.textPrimary)),
                        backgroundColor: p.surfaceElevated,
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text(l10n.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditRoomScreen(room: room),
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.danger),
                      label: Text(l10n.delete, style: const TextStyle(color: AppColors.danger)),
                      onPressed: () => _confirmDeleteRoom(context, room),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteRoom(BuildContext context, RoomModel room) {
    final l10n = context.readL10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteRoomTitle(room.roomNumber)),
        content: Text(l10n.deleteRoomWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<RoomBloc>().add(DeleteRoomEvent(room.id));
              Navigator.pop(ctx);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
