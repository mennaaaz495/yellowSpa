import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/staff.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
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

  @override
  void initState() {
    super.initState();
    if (widget.staff != null) {
      _nameController.text = widget.staff!.name;
      _roleController.text = widget.staff!.role;
      _bioController.text = widget.staff!.bio ?? '';
      _imageUrl = widget.staff!.imageUrl;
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
        _imageUrl = null;
      });
    }
  }

  Future<void> _saveStaff() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final firestoreService = FirestoreService();
    final storageService = StorageService();

    try {
      String? finalImageUrl = _imageUrl;

      // Upload new image if selected
      if (_imageFile != null) {
        final staffId = widget.staff?.id ?? firestoreService.generateId();
        finalImageUrl = await storageService.uploadStaffImage(_imageFile!, staffId);
      }

      final staff = Staff(
        id: widget.staff?.id ?? firestoreService.generateId(),
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
        bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
        imageUrl: finalImageUrl,
        createdAt: widget.staff?.createdAt ?? DateTime.now(),
        isActive: true,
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
                        ? ClipOval(
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        : _imageUrl != null
                            ? ClipOval(
                                child: Image.network(_imageUrl!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    size: 48,
                                    color: AppTheme.primaryOliveGreen,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Add Photo',
                                    style: TextStyle(color: AppTheme.darkOliveGreen),
                                  ),
                                ],
                              ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(
                  labelText: 'Role (e.g., Hair Stylist, Nail Technician)',
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter role';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(
                  labelText: 'Bio (Optional)',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _saveStaff,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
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
