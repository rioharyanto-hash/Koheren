import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/survey/entities/survey_floor.dart';

class SurveyFloorForm extends StatefulWidget {
  final SurveyFloor? initialFloor;
  final String surveyId;
  final Function(SurveyFloor) onSave;

  const SurveyFloorForm({
    super.key,
    this.initialFloor,
    required this.surveyId,
    required this.onSave,
  });

  @override
  State<SurveyFloorForm> createState() => _SurveyFloorFormState();
}

class _SurveyFloorFormState extends State<SurveyFloorForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _areaController;
  late TextEditingController _roomsController;
  late TextEditingController _findingsController;
  late TextEditingController _recommendationsController;

  String _infestationLevel = 'Low';
  final List<String> _levels = ['Low', 'Medium', 'High', 'Critical'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text:
          widget.initialFloor?.floorName ??
          'Lantai ${widget.initialFloor?.floorNumber ?? 1}',
    );
    _areaController = TextEditingController(
      text: widget.initialFloor?.areaSqm?.toString() ?? '',
    );
    _roomsController = TextEditingController(
      text: widget.initialFloor?.roomCount?.toString() ?? '',
    );
    _findingsController = TextEditingController(
      text: widget.initialFloor?.pestFindings.join('\n') ?? '',
    );
    _recommendationsController = TextEditingController(
      text: widget.initialFloor?.recommendations ?? '',
    );
    _infestationLevel = widget.initialFloor?.infestationLevel ?? 'Low';
    if (!_levels.contains(_infestationLevel)) _infestationLevel = 'Low';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _roomsController.dispose();
    _findingsController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final findings = _findingsController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final floor = SurveyFloor(
        id: widget.initialFloor?.id ?? const Uuid().v4(),
        surveyId: widget.surveyId,
        floorNumber:
            widget.initialFloor?.floorNumber ??
            1, // Logic handled by parent usually, but simplifying
        floorName: _nameController.text.trim(),
        areaSqm: double.tryParse(_areaController.text),
        roomCount: int.tryParse(_roomsController.text),
        pestFindings: findings,
        infestationLevel: _infestationLevel,
        recommendations: _recommendationsController.text.trim(),
        createdAt: widget.initialFloor?.createdAt ?? DateTime.now(),
      );
      widget.onSave(floor);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.initialFloor == null
                        ? 'Tambah Lantai'
                        : 'Edit Lantai',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lantai *',
                            helperText: 'Contoh: Lantai Dasar, Lantai 2',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v?.isEmpty == true ? 'Wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _infestationLevel,
                          decoration: const InputDecoration(
                            labelText: 'Tingkat Serangan',
                            border: OutlineInputBorder(),
                          ),
                          items: _levels
                              .map(
                                (l) =>
                                    DropdownMenuItem(value: l, child: Text(l)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _infestationLevel = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _areaController,
                          decoration: const InputDecoration(
                            labelText: 'Luas (m²)',
                            border: OutlineInputBorder(),
                            suffixText: 'm²',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _roomsController,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Ruangan',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _findingsController,
                    decoration: const InputDecoration(
                      labelText: 'Temuan Hama (Satu per baris)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _recommendationsController,
                    decoration: const InputDecoration(
                      labelText: 'Rekomendasi Teknis',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _save,
                        child: const Text('Simpan'),
                      ),
                    ],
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
