import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/service.dart';
import '../../models/appointment.dart';
import '../../models/staff.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

// Helper function to check if two dates are the same day
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class CustomerBookingScreen extends StatefulWidget {
  final Service service;

  const CustomerBookingScreen({super.key, required this.service});

  @override
  State<CustomerBookingScreen> createState() => _CustomerBookingScreenState();
}

class _CustomerBookingScreenState extends State<CustomerBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  Staff? _selectedStaff;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  List<Staff> _staffList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _loadStaff() {
    _firestoreService.getStaff().listen((staffList) {
      if (mounted) {
        setState(() {
          _staffList = staffList;
        });
      }
    });
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a time slot'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser!;

    final appointment = Appointment(
      id: _firestoreService.generateId(),
      userId: user.id,
      userName: user.name,
      userEmail: user.email,
      serviceId: widget.service.id,
      serviceName: widget.service.name,
      staffId: _selectedStaff?.id,
      staffName: _selectedStaff?.name,
      appointmentDate: _selectedDate,
      timeSlot: _selectedTimeSlot!,
      paymentMethod: _paymentMethod,
      status: AppointmentStatus.pending,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
      totalPrice: widget.service.price,
    );

    try {
      await _firestoreService.addAppointment(appointment);

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment booked successfully!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to book appointment: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.service.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOliveGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(widget.service.description),
                      const SizedBox(height: 12),
                      Text(
                        '\$${widget.service.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOliveGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Date Selection
              const Text(
                'Select Date',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOliveGreen,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 90)),
                  focusedDay: _selectedDate,
                  selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDate = selectedDay;
                      _selectedTimeSlot = null;
                    });
                  },
                  calendarStyle: const CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: AppTheme.primaryOliveGreen,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppTheme.lightOliveGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Time Slot Selection
              const Text(
                'Select Time',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOliveGreen,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.timeSlots.map((time) {
                  final isSelected = _selectedTimeSlot == time;
                  return ChoiceChip(
                    label: Text(time),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTimeSlot = selected ? time : null;
                      });
                    },
                    selectedColor: AppTheme.primaryOliveGreen,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.darkOliveGreen,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Staff Selection (Optional)
              if (_staffList.isNotEmpty) ...[
                const Text(
                  'Select Staff (Optional)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryOliveGreen,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Staff>(
                  value: _selectedStaff,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Staff',
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: [
                    const DropdownMenuItem<Staff>(
                      value: null,
                      child: Text('No preference'),
                    ),
                    ..._staffList.map((staff) => DropdownMenuItem<Staff>(
                          value: staff,
                          child: Text(staff.name),
                        )),
                  ],
                  onChanged: (staff) {
                    setState(() {
                      _selectedStaff = staff;
                    });
                  },
                ),
                const SizedBox(height: 24),
              ],

              // Payment Method
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOliveGreen,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<PaymentMethod>(
                      title: const Text('Cash at Salon'),
                      value: PaymentMethod.cash,
                      groupValue: _paymentMethod,
                      onChanged: (value) {
                        setState(() {
                          _paymentMethod = value!;
                        });
                      },
                      activeColor: AppTheme.primaryOliveGreen,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<PaymentMethod>(
                      title: const Text('Visa (Online)'),
                      value: PaymentMethod.visa,
                      groupValue: _paymentMethod,
                      onChanged: (value) {
                        setState(() {
                          _paymentMethod = value!;
                        });
                      },
                      activeColor: AppTheme.primaryOliveGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Additional Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Book Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _bookAppointment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Book Appointment',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
