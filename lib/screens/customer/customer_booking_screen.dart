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
  final Service? initialService;

  const CustomerBookingScreen({super.key, this.initialService});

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
  List<Service> _selectedServices = [];
  List<Service> _availableServices = [];
  List<String> _guestNames = [];
  bool _isLoading = false;
  bool _isLoadingServices = false;

  @override
  void initState() {
    super.initState();
    _loadStaff();
    _loadServices();
    if (widget.initialService != null) {
      _selectedServices.add(widget.initialService!);
    }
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
          _staffList = _filterAvailableStaff(staffList);
        });
      }
    });
  }

  List<Staff> _filterAvailableStaff(List<Staff> staffList) {
    final selectedDay = _selectedDate.weekday % 7; // Convert to 0-6 (Sunday-Saturday)
    final selectedTime = _selectedTimeSlot;
    
    return staffList.where((staff) {
      // Check if staff is active
      if (!staff.isActive) return false;
      
      // If no availability restrictions, staff is available
      if (staff.availableFromDay == null && staff.availableFromHour == null) {
        return true;
      }
      
      // Check day restriction
      if (staff.availableFromDay != null) {
        if (selectedDay < staff.availableFromDay!) {
          return false;
        }
      }
      
      // Check hour restriction
      if (staff.availableFromHour != null && selectedTime != null) {
        try {
          final staffHour = _parseTime24Hour(staff.availableFromHour!);
          final selectedHour = _parseTimeSlot(selectedTime);
          if (selectedHour < staffHour) {
            return false;
          }
        } catch (e) {
          // If parsing fails, allow the staff member
          return true;
        }
      }
      
      return true;
    }).toList();
  }

  int _parseTime24Hour(String timeStr) {
    // Parse "HH:MM" format (24-hour)
    final parts = timeStr.split(':');
    if (parts.length != 2) return 0;
    return int.tryParse(parts[0]) ?? 0;
  }

  int _parseTimeSlot(String timeSlot) {
    // Parse "H:MM AM/PM" format to 24-hour
    final parts = timeSlot.split(' ');
    if (parts.length != 2) return 0;
    
    final timePart = parts[0];
    final period = parts[1].toUpperCase();
    
    final timeParts = timePart.split(':');
    if (timeParts.length != 2) return 0;
    
    var hour = int.tryParse(timeParts[0]) ?? 0;
    final minute = int.tryParse(timeParts[1]) ?? 0;
    
    if (period == 'PM' && hour != 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }
    
    return hour * 100 + minute; // Return as HHMM for comparison
  }

  void _loadServices() {
    setState(() {
      _isLoadingServices = true;
    });
    _firestoreService.getServices().listen((services) {
      if (mounted) {
        setState(() {
          _availableServices = services;
          _isLoadingServices = false;
        });
      }
    });
  }

  void _addService() async {
    final service = await showDialog<Service>(
      context: context,
      builder: (context) => _ServiceSelectionDialog(services: _availableServices, selectedServices: _selectedServices),
    );
    if (service != null) {
      setState(() {
        _selectedServices.add(service);
      });
    }
  }

  void _removeService(Service service) {
    setState(() {
      _selectedServices.remove(service);
    });
  }

  void _addGuest() {
    setState(() {
      _guestNames.add('');
    });
  }

  void _removeGuest(int index) {
    setState(() {
      _guestNames.removeAt(index);
    });
  }

  Future<void> _bookAppointment() async {
    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one service'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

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

    final services = _selectedServices.map((s) => AppointmentService(
      serviceId: s.id,
      serviceName: s.name,
      price: s.price,
    )).toList();

    final totalPrice = _selectedServices.fold<double>(0.0, (sum, service) => sum + service.price);

    final cleanedGuestNames = _guestNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList();

    final appointment = Appointment(
      id: _firestoreService.generateId(),
      userId: user.id,
      userName: user.name,
      userEmail: user.email,
      services: services,
      staffId: _selectedStaff?.id,
      staffName: _selectedStaff?.name,
      appointmentDate: _selectedDate,
      timeSlot: _selectedTimeSlot!,
      paymentMethod: _paymentMethod,
      status: AppointmentStatus.pending,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
      totalPrice: totalPrice,
      guestCount: 1 + cleanedGuestNames.length,
      guestNames: cleanedGuestNames.isEmpty ? null : cleanedGuestNames,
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
              // Services Selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Selected Services',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOliveGreen,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppTheme.primaryOliveGreen),
                    onPressed: _addService,
                    tooltip: 'Add Service',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_selectedServices.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppTheme.lightOliveGreen),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'No services selected. Tap the + icon to add services.',
                            style: TextStyle(color: AppTheme.lightOliveGreen),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._selectedServices.map((service) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      service.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(service.description),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '\$${service.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryOliveGreen,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: AppTheme.errorRed),
                          onPressed: () => _removeService(service),
                        ),
                      ],
                    ),
                  ),
                )),
              if (_selectedServices.isNotEmpty) ...[
                const SizedBox(height: 8),
                Card(
                  color: AppTheme.veryLightOlive,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Price:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${_selectedServices.fold<double>(0.0, (sum, s) => sum + s.price).toStringAsFixed(2)}',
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
              ],
              const SizedBox(height: 24),

              // Guests (Group booking)
              const Text(
                'Guests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOliveGreen,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'You (main guest)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkOliveGreen,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._guestNames.asMap().entries.map((entry) {
                        final index = entry.key;
                        final value = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  initialValue: value,
                                  decoration: InputDecoration(
                                    labelText: 'Guest ${index + 2} name',
                                    prefixIcon: const Icon(Icons.person_outline),
                                  ),
                                  onChanged: (text) {
                                    _guestNames[index] = text;
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle, color: AppTheme.errorRed),
                                onPressed: () => _removeGuest(index),
                              ),
                            ],
                          ),
                        );
                      }),
                      TextButton.icon(
                        onPressed: _addGuest,
                        icon: const Icon(Icons.group_add, color: AppTheme.primaryOliveGreen),
                        label: const Text('Add guest'),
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
                      _selectedStaff = null; // Reset staff selection when date changes
                    });
                    // Reload staff to filter by availability
                    _firestoreService.getStaff().listen((staffList) {
                      if (mounted) {
                        setState(() {
                          _staffList = _filterAvailableStaff(staffList);
                        });
                      }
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
                        _selectedStaff = null; // Reset staff selection when time changes
                        // Reload staff to filter by availability
                        _firestoreService.getStaff().listen((staffList) {
                          if (mounted) {
                            setState(() {
                              _staffList = _filterAvailableStaff(staffList);
                            });
                          }
                        });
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

class _ServiceSelectionDialog extends StatelessWidget {
  final List<Service> services;
  final List<Service> selectedServices;

  const _ServiceSelectionDialog({
    required this.services,
    required this.selectedServices,
  });

  @override
  Widget build(BuildContext context) {
    final availableServices = services.where((s) => !selectedServices.any((selected) => selected.id == s.id)).toList();

    return AlertDialog(
      title: const Text('Select Service'),
      content: SizedBox(
        width: double.maxFinite,
        child: availableServices.isEmpty
            ? const Text('No more services available to add.')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: availableServices.length,
                itemBuilder: (context, index) {
                  final service = availableServices[index];
                  return ListTile(
                    title: Text(service.name),
                    subtitle: Text(service.description),
                    trailing: Text(
                      '\$${service.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryOliveGreen,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context, service);
                    },
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
