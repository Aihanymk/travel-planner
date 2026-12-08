import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import 'trip.dart';
import 'trip_form_args.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';
import 'widgets/confirm_dialog.dart';
import 'widgets/trip_form_fields.dart';

/// Create and edit in one screen. Returns the saved trip through pop.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.args});

  final TripFormArgs args;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Trip? _original = widget.args.trip;
  late final _country = TextEditingController(
    text: _original?.countryName ?? widget.args.countryName ?? '',
  );
  late final _budget = TextEditingController(
    text: _original?.budget.round().toString() ?? '',
  );
  late final _notes = TextEditingController(text: _original?.notes ?? '');
  late DateTime? _start = _original?.startDate;
  late DateTime? _end = _original?.endDate;
  late int _rating = _original?.rating ?? 3;
  late TripStatus _status = _original?.status ?? TripStatus.planned;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_country, _budget, _notes]) {
      c.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    _country.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _change(VoidCallback update) => setState(() {
    update();
    _dirty = true;
  });

  Trip _draft() => Trip(
    id: _original?.id,
    countryCode:
        _original?.countryCode ??
        widget.args.countryCode ??
        _country.text.trim().toUpperCase(),
    countryName: _country.text.trim(),
    startDate: _start ?? DateTime.now(),
    endDate: _end ?? DateTime.now(),
    budget: parseBudget(_budget.text),
    notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    rating: _rating,
    status: _status,
  );

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final model = context.read<TripsModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final saved = await model.save(_draft());
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await confirm(
      context,
      title: 'Discard changes?',
      message: 'The trip has unsaved changes.',
      yes: 'Discard',
    );
    if (!leave) return;
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_original == null ? 'New trip' : 'Edit trip'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TripFormFields(
                  country: _country,
                  countryLocked: widget.args.countryCode != null,
                  budget: _budget,
                  notes: _notes,
                  start: _start,
                  end: _end,
                  rating: _rating,
                  status: _status,
                  onStart: (d) => _change(() => _start = d),
                  onEnd: (d) => _change(() => _end = d),
                  onRating: (r) => _change(() => _rating = r),
                  onStatus: (s) => _change(() => _status = s),
                  onDone: _save,
                ),
                const SizedBox(height: 24),
                BusyButton(label: 'Save', busy: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
