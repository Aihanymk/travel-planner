import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trip.dart';
import 'trip_form_args.dart';
import 'trips_model.dart';
import 'widgets/confirm_dialog.dart';
import 'widgets/trip_tile.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  static Future<void> openForm(BuildContext context, TripFormArgs args) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed<Trip>(Routes.tripForm, arguments: args);
    if (!context.mounted) return;
    if (saved == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${saved.countryName} saved')));
  }

  Future<void> _delete(BuildContext context, Trip trip) async {
    final model = context.read<TripsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await confirm(
      context,
      title: 'Delete this trip?',
      message: '${trip.countryName} will be removed from the server.',
      yes: 'Delete',
    );
    if (!yes) return;
    try {
      await model.delete(trip);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();

    final Widget content;
    if (m.loading && m.items.isEmpty) {
      content = const LoadingView();
    } else if (m.error case final error?) {
      content = ErrorView(error: error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = EmptyView(
        icon: Icons.luggage_outlined,
        message: 'No trips yet. Pick a country or plan one from scratch.',
        actionLabel: 'Plan a trip',
        onAction: () => openForm(context, const TripFormArgs.empty()),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: m.load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: m.items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final trip = m.items[i];
            return TripTile(
              trip: trip,
              deleting: m.isDeleting(trip.id ?? ''),
              onEdit: () => openForm(context, TripFormArgs.edit(trip)),
              onDelete: () => _delete(context, trip),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New trip',
        onPressed: () => openForm(context, const TripFormArgs.empty()),
        child: const Icon(Icons.add),
      ),
      body: content,
    );
  }
}
