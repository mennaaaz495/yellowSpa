import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/staff.dart';
import '../../services/firestore_service.dart';
import '../../services/cloudinary_service.dart';
import '../../utils/app_theme.dart';

class AdminStaffFormScreen extends StatefulWidget {
  final Staff? staff;

  const AdminStaffFormScreen({super.key, this.staff});

  @override
  State<AdminStaffFormScreen> createState() => _AdminStaffFormScreenState();
}

class _AdminStaffFormScreenState extends State<AdminStaffFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _bioController = TextEditingController();
  File? _imageFile;
  String? _imageUrl;
  bool _isLoading = false;
  bool _isActive = true;
  int? _availableFromDay;
  String? _availableFromHour;

  final cloudinaryService = CloudinaryService(); // Cloudinary instance
  final firestoreService = FirestoreService();

  final List<String> _daysOfWeek = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.staff != null) {
      _nameController.text = widget.staff!.name;
      _roleController.text = widget.staff!.role;
      _bioController.text = widget.staff!.bio ?? '';
      _imageUrl = widget.staff!.imageUrl;
      _isActive = widget.staff!.isActive;
      _availableFromDay = widget.staff!.availableFromDay;
      _availableFromHour = widget.staff!.availableFromHour;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _imageUrl = null; // Clear old image URL
      });
    }
  }

  Future<void> _saveStaff() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String? finalImageUrl = _imageUrl;

      // Upload image to Cloudinary if selected
      if (_imageFile != null) {
        final staffId = widget.staff?.id ?? firestoreService.generateId();
        finalImageUrl = await cloudinaryService.uploadImage(_imageFile!, 'staff/$staffId');
      }

      final staff = Staff(
        id: widget.staff?.id ?? firestoreService.generateId(),
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
        bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
        imageUrl: finalImageUrl,
        createdAt: widget.staff?.createdAt ?? DateTime.now(),
        isActive: _isActive,
        availableFromDay: _availableFromDay,
        availableFromHour: _availableFromHour,
      );

      if (widget.staff != null) {
        await firestoreService.updateStaff(staff);
      } else {
        await firestoreService.addStaff(staff);
      }

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.staff != null ? 'Staff updated' : 'Staff added'),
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
          content: Text('Failed to save: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.staff != null ? 'Edit Staff' : 'Add Staff'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppTheme.veryLightOlive,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.lightOliveGreen, width: 3),
                    ),
                    child: _imageFile != null
                        ? ClipOval(child: Image.file(_imageFile!, fit: BoxFit.cover))
                        : _imageUrl != null
                        ? ClipOval(child: Image.network(_imageUrl!, fit: BoxFit.cover))
                        : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, size: 48, color: AppTheme.primaryOliveGreen),
                        SizedBox(height: 8),
                        Text('Add Photo', style: TextStyle(color: AppTheme.darkOliveGreen)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter name';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Role
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(
                    labelText: 'Role (e.g., Hair Stylist, Nail Technician)',
                    prefixIcon: Icon(Icons.work)),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter role';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Bio
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(labelText: 'Bio (Optional)', prefixIcon: Icon(Icons.description)),
                maxLines: 4,
              ),
              const SizedBox(height: 16),

              // Is Active Toggle
              SwitchListTile(
                title: const Text('Active Status'),
                subtitle: Text(_isActive ? 'Staff is active and available for booking' : 'Staff is inactive'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                activeColor: AppTheme.primaryOliveGreen,
              ),
              const SizedBox(height: 16),

              // Available From Day
              DropdownButtonFormField<int>(
                value: _availableFromDay,
                decoration: const InputDecoration(
                  labelText: 'Available From Day (Optional)',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('No restriction'),
                  ),
                  ...List.generate(7, (index) => DropdownMenuItem<int>(
                    value: index,
                    child: Text(_daysOfWeek[index]),
                  )),
                ],
                onChanged: (value) {
                  setState(() {
                    _availableFromDay = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Available From Hour
              TextFormField(
                initialValue: _availableFromHour,
                decoration: const InputDecoration(
                  labelText: 'Available From Hour (Optional)',
                  hintText: 'Format: HH:MM (24-hour, e.g., 09:00)',
                  prefixIcon: Icon(Icons.access_time),
                ),
                onChanged: (value) {
                  setState(() {
                    _availableFromHour = value.trim().isEmpty ? null : value.trim();
                  });
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveStaff,
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                )
                    : Text(widget.staff != null ? 'Update Staff' : 'Add Staff'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
