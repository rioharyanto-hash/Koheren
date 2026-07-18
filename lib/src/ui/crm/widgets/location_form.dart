import 'package:flutter/material.dart';
import '../../../domain/crm/entities/location.dart';
import 'package:uuid/uuid.dart';

class LocationForm extends StatefulWidget {
  final CustomerLocation? initialLocation;
  final bool isKontraktor;
  final Function(CustomerLocation) onSave;

  const LocationForm({
    super.key,
    this.initialLocation,
    required this.onSave,
    this.isKontraktor = false,
  });

  @override
  State<LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends State<LocationForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  String? _selectedBuildingType;
  late TextEditingController _floorsController;
  late TextEditingController _notesController;
  late TextEditingController _contactPersonController;
  late TextEditingController _contactPhoneController;

  final List<String> _buildingTypes = [
    'Rumah Tinggal',
    'Kantor',
    'Gedung',
    'Gudang',
    'Rumah Makan',
    'Tempat Pendidikan',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(
      text: widget.initialLocation?.address,
    );
    _cityController = TextEditingController(text: widget.initialLocation?.city);
    _selectedBuildingType = widget.initialLocation?.buildingType;
    if (_selectedBuildingType != null &&
        !_buildingTypes.contains(_selectedBuildingType)) {
      _selectedBuildingType = 'Lainnya'; // Fallback if old data is weird
    }
    _floorsController = TextEditingController(
      text: widget.initialLocation?.totalFloors.toString() ?? '1',
    );
    _notesController = TextEditingController(
      text: widget.initialLocation?.notes,
    );
    _contactPersonController = TextEditingController(
      text: widget.initialLocation?.contactPerson,
    );
    _contactPhoneController = TextEditingController(
      text: widget.initialLocation?.contactPhone,
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _floorsController.dispose();
    _notesController.dispose();
    _contactPersonController.dispose();
    _contactPhoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final location = CustomerLocation(
        id: widget.initialLocation?.id ?? const Uuid().v4(),
        customerId:
            widget.initialLocation?.customerId ?? '', // Will be set by parent
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        buildingType: _selectedBuildingType,
        totalFloors: int.tryParse(_floorsController.text) ?? 1,
        notes: _notesController.text.trim(),
        contactPerson: widget.isKontraktor
            ? _contactPersonController.text.trim()
            : null,
        contactPhone: widget.isKontraktor
            ? _contactPhoneController.text.trim()
            : null,
        createdAt: widget.initialLocation?.createdAt ?? DateTime.now(),
      );
      widget.onSave(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Detail Lokasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 2,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Alamat wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'Kota',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedBuildingType,
                    decoration: const InputDecoration(
                      labelText: 'Tipe Bangunan',
                      border: OutlineInputBorder(),
                    ),
                    items: _buildingTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedBuildingType = val;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _floorsController,
              decoration: const InputDecoration(
                labelText: 'Jumlah Lantai',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.layers),
                helperText: 'Default: 1 Lantai',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return null;
                if (int.tryParse(value) == null) return 'Harus angka';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan Tambahan',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
            ),
            if (widget.isKontraktor) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactPersonController,
                decoration: const InputDecoration(
                  labelText: 'Detail Nama Pemilik Rumah / PIC Proyek',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP Pemilik / PIC Proyek',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('SIMPAN LOKASI'),
            ),
          ],
        ),
      ),
    );
  }
}
