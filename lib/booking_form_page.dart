import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  _RoomMeta get _selectedRoomMeta {
    switch (_room) {
      case RoomPreference.single:
        return const _RoomMeta(
          title: 'Single Sanctuary',
          subtitle: '1 single bed • Garden view • Up to 1 guest',
          rate: 120,
          icon: Icons.single_bed_rounded,
          bgColor: Color(0xFFF0F9FF),
          accentColor: Color(0xFF0369A1),
        );
      case RoomPreference.double:
        return const _RoomMeta(
          title: 'Double Deluxe',
          subtitle: '1 queen bed • City skyline view • Up to 2 guests',
          rate: 180,
          icon: Icons.bed_rounded,
          bgColor: Color(0xFFFEF3C7),
          accentColor: Color(0xFFB45309),
        );
      case RoomPreference.family:
        return const _RoomMeta(
          title: 'Family Suite',
          subtitle: '2 queen beds • Living lounge • Up to 4 guests',
          rate: 260,
          icon: Icons.family_restroom_rounded,
          bgColor: Color(0xFFECFDF5),
          accentColor: Color(0xFF047857),
        );
    }
  }

  int get _breakfastFee => _breakfast ? _guests.round() * 25 : 0;
  int get _estimatedTotal => _selectedRoomMeta.rate + _breakfastFee;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Animation 4: Smooth fade + slide route transition to RoomListPage
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );
    final roomMeta = _selectedRoomMeta;

    return Scaffold(
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification notification) {
            notification.disallowIndicator();
            return true;
          },
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Scrollable Luxury Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'SHERATON 2.0',
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF334155),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Color(0xFFFBBF24),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '4.9',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Book a Room',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Kuching Waterfront, Sarawak',
                              style: TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Section 01: Guest Information
                  _SectionCard(
                    stepNumber: '01',
                    title: 'Guest Information',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person_outline_rounded),
                            labelText: 'Guest name',
                          ),
                          validator: validateName,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.phone_outlined),
                            labelText: 'Phone number',
                          ),
                          validator: validatePhone,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 02: Check-In & Occupancy
                  _SectionCard(
                    stepNumber: '02',
                    title: 'Check-In & Occupancy',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 15,
                            ),
                            backgroundColor: _checkIn == null
                                ? const Color(0xFFF8FAFC)
                                : const Color(0xFFF0FDF4),
                            side: BorderSide(
                              color: _dateError != null
                                  ? Theme.of(context).colorScheme.error
                                  : _checkIn != null
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFCBD5E1),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.calendar_month_rounded),
                          label: Text(
                            _checkIn == null
                                ? 'Choose check-in date'
                                : MaterialLocalizations.of(context)
                                      .formatShortDate(_checkIn!),
                          ),
                        ),
                        if (_dateError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 12),
                            child: Text(_dateError!, style: errorStyle),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.group_outlined,
                                  size: 18,
                                  color: Color(0xFF475569),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Guests: ${_guests.round()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_guests.round()} Pax',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _guests,
                          min: 1,
                          max: 6,
                          divisions: 5,
                          label: _guests.round().toString(),
                          onChanged: (double value) =>
                              setState(() => _guests = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 03: Room Tier & Breakfast
                  _SectionCard(
                    stepNumber: '03',
                    title: 'Room Tier & Breakfast',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<RoomPreference>(
                          segments: const [
                            ButtonSegment(
                              value: RoomPreference.single,
                              label: Text('Single'),
                              icon: Icon(Icons.single_bed_rounded),
                            ),
                            ButtonSegment(
                              value: RoomPreference.double,
                              label: Text('Double'),
                              icon: Icon(Icons.bed_rounded),
                            ),
                            ButtonSegment(
                              value: RoomPreference.family,
                              label: Text('Family'),
                              icon: Icon(Icons.family_restroom_rounded),
                            ),
                          ],
                          selected: {_room},
                          onSelectionChanged: (Set<RoomPreference> next) =>
                              setState(() => _room = next.first),
                        ),
                        const SizedBox(height: 12),

                        // Animation 1 & 2: Color/border shift + crisp fade swap (fixed height)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: roomMeta.bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: roomMeta.accentColor,
                              width: 1.2,
                            ),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Row(
                              key: ValueKey<RoomPreference>(_room),
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  foregroundColor: roomMeta.accentColor,
                                  child: Icon(roomMeta.icon),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        roomMeta.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: roomMeta.accentColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        roomMeta.subtitle,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'RM ${roomMeta.rate}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: roomMeta.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(
                            Icons.free_breakfast_outlined,
                            color: Color(0xFFB45309),
                          ),
                          title: const Text(
                            'Include breakfast',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: const Text(
                            'Artisanal buffet • +RM 25 per guest',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: _breakfast,
                          onChanged: (bool value) =>
                              setState(() => _breakfast = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 04: Rate Summary + Policy + Reserve (fixed height, no vertical stretch)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _accepted ? const Color(0xFFECFDF5) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _policyError != null
                            ? Theme.of(context).colorScheme.error
                            : _accepted
                            ? const Color(0xFF059669)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              roomMeta.title,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF475569),
                              ),
                            ),
                            Text(
                              'RM ${roomMeta.rate}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Breakfast (${_guests.round()} pax)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF475569),
                              ),
                            ),
                            // Animation 3: Fixed-height fade swap (never stretches layout)
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                _breakfast ? '+RM $_breakfastFee' : 'Optional',
                                key: ValueKey<String>(
                                  '$_breakfast-$_breakfastFee',
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _breakfast
                                      ? const Color(0xFFB45309)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimated Nightly Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                'RM $_estimatedTotal',
                                key: ValueKey<int>(_estimatedTotal),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Material(
                          type: MaterialType.transparency,
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'I accept the hotel policy',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            subtitle: const Text(
                              'Check-in from 2:00 PM • Free 24h cancellation',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: _accepted,
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (bool? value) {
                              setState(() {
                                _accepted = value ?? false;
                                _policyError = null;
                              });
                            },
                          ),
                        ),
                        if (_policyError != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, bottom: 8),
                            child: Text(_policyError!, style: errorStyle),
                          ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text(
                            'Reserve',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.stepNumber,
    required this.title,
    required this.child,
  });

  final String stepNumber;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  stepNumber,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB45309),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Material(type: MaterialType.transparency, child: child),
        ],
      ),
    );
  }
}

class _RoomMeta {
  const _RoomMeta({
    required this.title,
    required this.subtitle,
    required this.rate,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final int rate;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
}
