import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/injection.dart';
import '../../../domain/operations/entities/spk.dart';
import '../../../domain/operations/repositories/spk_repository.dart';
import '../../../core/services/pdf_service.dart';
import '../pdf/spk_pdf_builder.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../../../domain/auth/entities/user.dart';

class SpkFormScreen extends StatefulWidget {
  final Spk? spk;
  const SpkFormScreen({super.key, this.spk});

  @override
  State<SpkFormScreen> createState() => _SpkFormScreenState();
}

class _SpkFormScreenState extends State<SpkFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedQuotationId;
  String? _selectedCustomerId;
  String? _selectedSurveyId;
  String? _selectedTechnicianId;

  late TextEditingController _notesController;

  DateTime _scheduleDate = DateTime.now();
  String _status = 'pending';
  String? _paymentMethod;
  bool _isSaving = false;
  bool _isLoading = true;

  List<Quotation> _quotations = [];
  List<Customer> _customers = [];
  List<Survey> _surveys = [];

  // Mock Technicians
  final List<User> _technicians = [
    User(
      id: 'tech-1',
      name: 'Budi (Teknisi)',
      email: 'budi@test.com',
      role: UserRole.technician,
      createdAt: DateTime.now(),
    ),
    User(
      id: 'tech-2',
      name: 'Agus (Supervisor)',
      email: 'agus@test.com',
      role: UserRole.technician,
      createdAt: DateTime.now(),
    ),
  ];

  final List<String> _statuses = [
    'pending',
    'scheduled',
    'in_progress',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _selectedQuotationId = widget.spk?.quotationId;
    if (_selectedQuotationId?.isEmpty ?? false) _selectedQuotationId = null;

    _selectedCustomerId = widget.spk?.customerId;
    if (_selectedCustomerId?.isEmpty ?? false) _selectedCustomerId = null;

    _selectedSurveyId = widget.spk?.surveyId;
    if (_selectedSurveyId?.isEmpty ?? false) _selectedSurveyId = null;

    _selectedTechnicianId = widget.spk?.technicianId;
    if (_selectedTechnicianId?.isEmpty ?? false) _selectedTechnicianId = null;

    _notesController = TextEditingController(text: widget.spk?.notes ?? '');
    _scheduleDate = widget.spk?.scheduleDate ?? DateTime.now();
    _status = widget.spk?.status ?? 'pending';
    _paymentMethod = widget.spk?.paymentMethod;

    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final marketingRepo = sl<MarketingRepository>();
      final crmRepo = sl<CrmRepository>();
      final surveyRepo = sl<SurveyRepository>();

      final quotationRes = await marketingRepo.getQuotations();
      final customerRes = await crmRepo.getCustomers();
      final surveyRes = await surveyRepo.getSurveys();

      if (mounted) {
        setState(() {
          _quotations = quotationRes.fold((l) => [], (r) => r);
          _customers = customerRes.fold((l) => [], (r) => r);
          _surveys = surveyRes.fold((l) => [], (r) => r);

          if (_selectedQuotationId != null &&
              !_quotations.any((q) => q.id == _selectedQuotationId)) {
            _selectedQuotationId = null;
          }
          if (_selectedCustomerId != null &&
              !_customers.any((c) => c.id == _selectedCustomerId)) {
            _selectedCustomerId = null;
          }
          if (_selectedSurveyId != null &&
              !_surveys.any((s) => s.id == _selectedSurveyId)) {
            _selectedSurveyId = null;
          }
          if (_selectedTechnicianId != null &&
              !_technicians.any((t) => t.id == _selectedTechnicianId)) {
            _selectedTechnicianId = null;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onQuotationChanged(String? quotationId) {
    setState(() {
      _selectedQuotationId = quotationId;
      if (quotationId != null) {
        final quotation = _quotations.firstWhere((q) => q.id == quotationId);

        if (quotation.customerId != null && quotation.customerId!.isNotEmpty) {
          if (_customers.any((c) => c.id == quotation.customerId)) {
            _selectedCustomerId = quotation.customerId;
          }
        }

        if (quotation.surveyId != null && quotation.surveyId!.isNotEmpty) {
          if (_surveys.any((s) => s.id == quotation.surveyId)) {
            _selectedSurveyId = quotation.surveyId;
          }
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduleDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _scheduleDate) {
      setState(() {
        _scheduleDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final repository = sl<SpkRepository>();
    final spk = Spk(
      id: widget.spk?.id ?? const Uuid().v4(),
      spkNumber:
          widget.spk?.spkNumber ??
          'SPK-${DateTime.now().millisecondsSinceEpoch}',
      quotationId: _selectedQuotationId!,
      customerId: _selectedCustomerId!,
      surveyId: _selectedSurveyId!,
      technicianId: _selectedTechnicianId,
      scheduleDate: _scheduleDate,
      status: _status,
      notes: _notesController.text.trim(),
      paymentMethod: _paymentMethod,
      createdAt: widget.spk?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = widget.spk == null
        ? await repository.createSpk(spk)
        : await repository.updateSpk(spk);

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

  Future<void> _print() async {
    if (_selectedQuotationId == null ||
        _selectedCustomerId == null ||
        _selectedSurveyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Referensi Dokumen (Quotation) terlebih dahulu.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      final customer = _customers.firstWhere(
        (c) => c.id == _selectedCustomerId,
        orElse: () => Customer(
          id: _selectedCustomerId!,
          name: 'Unknown',
          phone: '',
          locations: const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      final spk = Spk(
        id: widget.spk?.id ?? 'temp',
        spkNumber: widget.spk?.spkNumber ?? 'SPK-TEMP',
        quotationId: _selectedQuotationId!,
        customerId: _selectedCustomerId!,
        surveyId: _selectedSurveyId!,
        technicianId: _selectedTechnicianId,
        scheduleDate: _scheduleDate,
        status: _status,
        notes: _notesController.text.trim(),
        paymentMethod: _paymentMethod,
        createdAt: widget.spk?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final survey = _surveys.firstWhere(
        (s) => s.id == _selectedSurveyId,
        orElse: () => Survey(
          id: _selectedSurveyId!,
          prospectName: customer.name,
          surveyDate: DateTime.now(),
          floors: const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          address: 'Unknown',
        ),
      );

      final technician = _selectedTechnicianId != null
          ? _technicians.firstWhere((t) => t.id == _selectedTechnicianId)
          : null;

      final quotation = _quotations.firstWhere(
        (q) => q.id == _selectedQuotationId,
      );

      final pdfBuilder = SpkPdfBuilder();
      final bytes = await pdfBuilder.build(
        spk: spk,
        customer: customer,
        survey: survey,
        quotation: quotation,
        technician: technician,
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      final pdfService = PdfService();
      await pdfService.printDocument(
        title: 'SPK_${spk.spkNumber}',
        build: (format) async => bytes,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.spk == null ? 'Buat SPK Baru' : 'Edit SPK'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _isLoading ? null : _print,
            tooltip: 'Cetak SPK',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving || _isLoading ? null : _save,
            tooltip: 'Simpan SPK',
          ),
        ],
      ),
      body: _isLoading || _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Referensi Dokumen',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedQuotationId,
                              decoration: const InputDecoration(
                                labelText: 'Nomor Quotation / ID *',
                                border: OutlineInputBorder(),
                              ),
                              items: _quotations
                                  .map(
                                    (q) => DropdownMenuItem(
                                      value: q.id,
                                      child: Text(q.quotationNumber),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _onQuotationChanged,
                              validator: (v) =>
                                  v == null ? 'Wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCustomerId,
                              decoration: const InputDecoration(
                                labelText: 'Nasabah (Otomatis) *',
                                border: OutlineInputBorder(),
                                filled: true,
                              ),
                              items: _customers
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(c.name),
                                    ),
                                  )
                                  .toList(),
                              // Read-only via logic, but we can't fully disable DropdownButtonFormField without nulling items,
                              // so we just disable onChanged
                              onChanged: null,
                              validator: (v) =>
                                  v == null ? 'Wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedSurveyId,
                              decoration: const InputDecoration(
                                labelText: 'Survey (Otomatis) *',
                                border: OutlineInputBorder(),
                                filled: true,
                              ),
                              items: _surveys
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s.id,
                                      child: Text(
                                        '${s.prospectName} - ${DateFormat('dd MMM yyyy').format(s.surveyDate)}',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: null, // Read-only
                              validator: (v) =>
                                  v == null ? 'Wajib diisi' : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pelaksanaan',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: () => _selectDate(context),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Jadwal Pekerjaan',
                                  prefixIcon: Icon(Icons.calendar_today),
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(
                                  DateFormat(
                                    'EEEE, d MMMM yyyy',
                                  ).format(_scheduleDate),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedTechnicianId,
                              decoration: const InputDecoration(
                                labelText: 'ID Teknisi / Supervisor',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              items: _technicians
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t.id,
                                      child: Text(t.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedTechnicianId = v),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _status,
                              decoration: const InputDecoration(
                                labelText: 'Status Pekerjaan',
                                border: OutlineInputBorder(),
                              ),
                              items: _statuses
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _status = v!),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _paymentMethod,
                              decoration: const InputDecoration(
                                labelText: 'Metode Pembayaran',
                                prefixIcon: Icon(Icons.payment),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Tunai',
                                  child: Text('Tunai'),
                                ),
                                DropdownMenuItem(
                                  value: 'Transfer',
                                  child: Text('Transfer'),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _paymentMethod = v),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _notesController,
                              decoration: const InputDecoration(
                                labelText: 'Catatan / Instruksi Khusus',
                                prefixIcon: Icon(Icons.note),
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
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
                          label: const Text('Simpan SPK'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
