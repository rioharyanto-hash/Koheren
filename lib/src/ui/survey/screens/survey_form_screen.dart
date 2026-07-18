import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/injection.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart'; // NEW
import '../../../domain/crm/repositories/crm_repository.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../widgets/survey_floor_form.dart';

class SurveyFormScreen extends StatefulWidget {
  final Survey? survey;
  const SurveyFormScreen({super.key, this.survey});

  @override
  State<SurveyFormScreen> createState() => _SurveyFormScreenState();
}

class _SurveyFormScreenState extends State<SurveyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _buildingTypeController;
  late TextEditingController _notesController;

  DateTime _surveyDate = DateTime.now();
  List<SurveyFloor> _floors = [];
  bool _isSaving = false;
  bool _isLoadingData = true;

  List<Customer> _customers = [];
  Customer? _selectedCustomer;

  String _surveyType = 'Termite Control';
  String? _selectedLocationId;
  List<CustomerLocation> _customerLocations = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.survey?.prospectName);
    _phoneController = TextEditingController(
      text: widget.survey?.prospectPhone,
    );
    _emailController = TextEditingController(
      text: widget.survey?.prospectEmail,
    );
    _addressController = TextEditingController(text: widget.survey?.address);
    _cityController = TextEditingController(text: widget.survey?.city);
    _buildingTypeController = TextEditingController(
      text: widget.survey?.buildingType,
    );
    _notesController = TextEditingController(text: widget.survey?.notes);
    _surveyDate = widget.survey?.surveyDate ?? DateTime.now();
    _floors = widget.survey?.floors ?? [];

    _surveyType = widget.survey?.surveyType ?? 'Termite Control';

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final crmRepo = sl<CrmRepository>();
    final cRes = await crmRepo.getCustomers();
    await cRes.fold((l) async => null, (r) async {
      if (mounted) {
        setState(() {
          _customers = r;
          if (widget.survey?.customerId != null) {
            _selectedCustomer = r.firstWhere(
              (c) => c.id == widget.survey!.customerId,
              orElse: () => r.first,
            );
          }
        });

        if (_selectedCustomer != null) {
          final locsResult = await crmRepo.getLocationsByCustomerId(
            _selectedCustomer!.id,
          );
          locsResult.fold((l) => null, (locs) {
            if (mounted) {
              setState(() {
                _customerLocations = locs;
                if (locs.isNotEmpty) {
                  if (_selectedLocationId == null ||
                      !locs.any((l) => l.id == _selectedLocationId)) {
                    _selectedLocationId = locs.first.id;
                    _addressController.text = locs.first.address;
                    _cityController.text = locs.first.city ?? '';
                    _buildingTypeController.text =
                        locs.first.buildingType ?? '';
                  } else {
                    final l = locs.firstWhere(
                      (l) => l.id == _selectedLocationId,
                    );
                    _addressController.text = l.address;
                  }
                }
              });
            }
          });
        }
      }
    });

    if (mounted) {
      setState(() => _isLoadingData = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _buildingTypeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _surveyDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _surveyDate) {
      setState(() {
        _surveyDate = picked;
      });
    }
  }

  void _addOrUpdateFloor(SurveyFloor floor) {
    setState(() {
      final index = _floors.indexWhere((f) => f.id == floor.id);
      if (index >= 0) {
        _floors[index] = floor;
      } else {
        _floors.add(floor.copyWith(floorNumber: _floors.length + 1));
      }
    });
  }

  void _removeFloor(String id) {
    setState(() {
      _floors.removeWhere((f) => f.id == id);
    });
  }

  void _showFloorDialog({SurveyFloor? floor}) {
    showDialog(
      context: context,
      builder: (context) => SurveyFloorForm(
        initialFloor: floor,
        surveyId:
            widget.survey?.id ??
            '', // ID might be empty for new surveys, but floors need strictly generated ID or temporary one
        onSave: _addOrUpdateFloor,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Nasabah (Customer) terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final repository = sl<SurveyRepository>();
    final survey = Survey(
      id: widget.survey?.id ?? const Uuid().v4(),
      customerId: _selectedCustomer!.id,
      prospectName: _selectedCustomer!.name,
      prospectPhone: _selectedCustomer!.phone ?? _phoneController.text.trim(),
      prospectEmail: _selectedCustomer!.email ?? _emailController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      buildingType: _buildingTypeController.text.trim(),
      surveyDate: _surveyDate,
      totalFloors: _floors.length,
      notes: _notesController.text.trim(),
      status: widget.survey?.status ?? 'pending',
      surveyType: _surveyType,
      createdAt: widget.survey?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      floors: _floors,
    );

    final result = widget.survey == null
        ? await repository.createSurvey(survey)
        : await repository.updateSurvey(survey);

    if (mounted) {
      result.fold(
        (failure) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyimpan: ${failure.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (_) {
          context.pop(true);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.survey == null ? 'Survey Baru' : 'Edit Survey'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _save,
          ),
        ],
      ),
      body: _isLoadingData || _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProspectInfo(),
                    const SizedBox(height: 24),
                    _buildSurveyDetails(),
                    const SizedBox(height: 24),
                    _buildFloorsSection(),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _isSaving ? null : () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                            foregroundColor: Colors.grey.shade700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Batal'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _isSaving ? null : _save,
                          icon: const Icon(Icons.save_outlined),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          label: const Text('Simpan Survey'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProspectInfo() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Nasabah (Customer)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Customer>(
              initialValue: _selectedCustomer,
              decoration: const InputDecoration(
                labelText: 'Pilih Customer *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              validator: (val) => val == null ? 'Customer wajib dipilih' : null,
              items: _customers.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text('${c.name} - ${c.companyName ?? ''}'),
                );
              }).toList(),
              onChanged: (val) async {
                if (val != null) {
                  setState(() {
                    _selectedCustomer = val;
                    _phoneController.text = val.phone ?? '';
                    _emailController.text = val.email ?? '';
                  });
                  final crmRepo = sl<CrmRepository>();
                  final locationsResult = await crmRepo
                      .getLocationsByCustomerId(val.id);
                  locationsResult.fold((l) => null, (locs) {
                    if (mounted) {
                      setState(() {
                        _customerLocations = locs;
                        if (locs.isNotEmpty) {
                          _selectedLocationId = locs.first.id;
                          _addressController.text = locs.first.address;
                          _cityController.text = locs.first.city ?? '';
                          _buildingTypeController.text =
                              locs.first.buildingType ?? '';
                        } else {
                          _selectedLocationId = null;
                          _addressController.text = '';
                          _cityController.text = '';
                          _buildingTypeController.text = '';
                        }
                      });
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _surveyType,
              decoration: const InputDecoration(
                labelText: 'Jenis Survey *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Pest Control',
                  child: Text('Pest Control'),
                ),
                DropdownMenuItem(
                  value: 'Termite Control',
                  child: Text('Termite Control'),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _surveyType = val);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Telepon',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurveyDetails() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Lokasi & Jadwal',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Survey',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  DateFormat('EEEE, d MMMM yyyy').format(_surveyDate),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_customerLocations.isNotEmpty)
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedLocationId ?? 'dropdown_empty'),
                initialValue: _selectedLocationId,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lokasi *',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                items: _customerLocations.map((loc) {
                  return DropdownMenuItem(
                    value: loc.id,
                    child: Text(loc.address),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedLocationId = val;
                      final loc = _customerLocations.firstWhere(
                        (l) => l.id == val,
                      );
                      _addressController.text = loc.address;
                      _cityController.text = loc.city ?? '';
                      _buildingTypeController.text = loc.buildingType ?? '';
                    });
                  }
                },
              )
            else
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lokasi *',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                  helperText: 'Pilih Nasabah untuk melihat alamat',
                ),
                maxLines: 2,
                readOnly: true,
                validator: (v) => v?.isEmpty == true ? 'Wajib diisi' : null,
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
                  child: TextFormField(
                    controller: _buildingTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Tipe Bangunan',
                      hintText: 'Rumah/Kantor/Gudang',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan Survey',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Data Lantai & Temuan (${_floors.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            OutlinedButton.icon(
              onPressed: () => _showFloorDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Lantai'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_floors.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Belum ada data lantai',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _floors.length,
            itemBuilder: (context, index) {
              final floor = _floors[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text('${index + 1}'),
                  ),
                  title: Text(floor.floorName ?? 'Lantai ${floor.floorNumber}'),
                  subtitle: Text(
                    '${floor.areaSqm ?? '-'} m² • ${floor.pestFindings.length} Temuan',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                          size: 20,
                        ),
                        onPressed: () => _showFloorDialog(floor: floor),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _removeFloor(floor.id),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (floor.pestFindings.isNotEmpty) ...[
                            const Text(
                              'Temuan:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            ...floor.pestFindings.map((e) => Text('• $e')),
                            const SizedBox(height: 8),
                          ],
                          if (floor.recommendations != null &&
                              floor.recommendations!.isNotEmpty)
                            Text('Rekomendasi: ${floor.recommendations}'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
