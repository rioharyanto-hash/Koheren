import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/pdf_service.dart';
import '../pdf/quotation_pdf_builder.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/settings/providers/settings_provider.dart';
import 'package:flutter/services.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return newValue.copyWith(text: '');

    int value = int.parse(digitsOnly);
    final formatter = NumberFormat.decimalPattern('id');
    String newText = formatter.format(value);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class QuotationFormScreen extends ConsumerStatefulWidget {
  final Quotation? quotation;
  const QuotationFormScreen({super.key, this.quotation});

  @override
  ConsumerState<QuotationFormScreen> createState() =>
      _QuotationFormScreenState();
}

class _QuotationFormScreenState extends ConsumerState<QuotationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numberController;
  late TextEditingController _amountController;
  late TextEditingController _discountController;
  late TextEditingController _notesController;
  late TextEditingController _scopeController;
  late TextEditingController _materialsController;
  late TextEditingController _warrantyController;
  late TextEditingController _paymentTermController;
  late TextEditingController _floorsController;

  String _status = 'draft';
  DateTime _quotationDate = DateTime.now();
  String _subject = 'Surat Penawaran Termite Control';
  bool _includeTax = false;

  bool _isSaving = false;
  bool _isPrinting = false;
  bool _isLoadingData = true;

  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  CustomerLocation? _selectedLocation;
  Survey? _selectedSurvey;

  String _getFloorNameSingle(int floorIndex) {
    final names = [
      "",
      "Satu",
      "Dua",
      "Tiga",
      "Empat",
      "Lima",
      "Enam",
      "Tujuh",
      "Delapan",
      "Sembilan",
      "Sepuluh",
      "Sebelas",
      "Dua Belas",
      "Tiga Belas",
      "Empat Belas",
      "Lima Belas",
    ];
    if (floorIndex < names.length) {
      return names[floorIndex];
    } else {
      return floorIndex.toString();
    }
  }

  String _generateScopeOfWork(int floors) {
    if (_subject.contains('Termite')) {
      if (floors <= 1) {
        return '''Lantai Satu
- Penyuntikan dengan larutan termitisida seluruh kaki dinding pondasi bangunan dengan diameter lubang bor 0,6 cm / 0,8 cm jarak interval 40 cm - 60 cm.
- Penyuntikan dengan larutan termisida seluruh kusen pintu/jendela kayu.
- Penyemprotan dengan larutan termitisida seluruh komponen kayu-kayu bangunan ( kusen pintu / jendela, kitchen set, lemari, dll ).''';
      }

      final buffer = StringBuffer();
      buffer.writeln(
        '''a. Lantai Satu
   - Penyuntikan dengan larutan termitisida seluruh kaki dinding pondasi bangunan dengan diameter lubang bor 0,6 cm / 0,8 cm jarak interval 40 cm - 60 cm.
   - Penyuntikan dengan larutan termisida seluruh kusen pintu/jendela kayu.
   - Penyemprotan dengan larutan termitisida seluruh komponen kayu-kayu bangunan ( kusen pintu / jendela, kitchen set, lemari, dll ).''',
      );

      final letters = 'abcdefghijklmnopqrstuvwxyz';

      for (int i = 2; i <= floors; i++) {
        final letter = (i - 1) < letters.length ? letters[i - 1] : '-';
        final floorName = _getFloorNameSingle(i);
        buffer.writeln();
        if (i == floors) {
          buffer.write(
            '''$letter. Lantai $floorName
   - Penyuntikan dengan larutan termisida seluruh kusen pintu/jendela kayu.
   - Penyemprotan dengan larutan termitisida seluruh komponen kayu-kayu bangunan ( kusen pintu / jendela, lemari, dag, dll ).''',
          );
        } else {
          buffer.writeln(
            '''$letter. Lantai $floorName
   - Penyuntikan dengan larutan termisida seluruh kusen pintu/jendela kayu.
   - Penyemprotan dengan larutan termitisida seluruh komponen kayu-kayu bangunan ( kusen pintu / jendela, lemari, dag, dll ).''',
          );
        }
      }

      return buffer.toString();
    } else {
      return _defaultPestScope;
    }
  }

  final String _defaultPestScope =
      '''- Penyemprotan insektisida secara menyeluruh pada area yang teridentifikasi hama.
- Pemasangan umpan (baiting) pada titik-titik rawan.
- Pengasapan (fogging) jika diperlukan pada area luar bangunan.''';

  final String _defaultMaterials = '''Termitisida : PREMISE 200 SL buatan ENVU
Bahan Aktif : Imidakloprid 200 g/L.
Konsentrasi : 2,5 cc / liter air.''';

  @override
  void initState() {
    super.initState();
    _quotationDate = widget.quotation?.quotationDate ?? DateTime.now();
    _subject = widget.quotation?.subject ?? 'Surat Penawaran Termite Control';
    _includeTax = widget.quotation?.includeTax ?? false;

    _numberController = TextEditingController(
      text: widget.quotation?.quotationNumber ?? '',
    );

    final initialAmount = widget.quotation?.totalAmount ?? 0;
    _amountController = TextEditingController(
      text: initialAmount > 0
          ? NumberFormat.decimalPattern('id').format(initialAmount.toInt())
          : '0',
    );
    _discountController = TextEditingController(
      text: widget.quotation?.discountPercent.toString() ?? '10.0',
    );
    _notesController = TextEditingController(text: widget.quotation?.notes);
    _status = widget.quotation?.status ?? 'draft';

    _scopeController = TextEditingController(
      text: widget.quotation?.scopeOfWork ?? _generateScopeOfWork(1),
    );
    _materialsController = TextEditingController(
      text: widget.quotation?.materials ?? _defaultMaterials,
    );
    _warrantyController = TextEditingController(
      text: (widget.quotation?.warrantyYears ?? 3).toString(),
    );
    _paymentTermController = TextEditingController(
      text: widget.quotation?.paymentTerm ?? 'DP 50% - Pelunasan 50%',
    );
    _floorsController = TextEditingController(text: '1');

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final crmRepo = sl<CrmRepository>();
    final cRes = await crmRepo.getCustomers();
    await cRes.fold((l) async => null, (r) async {
      if (mounted) {
        setState(() {
          _customers = r;
          if (widget.quotation?.customerId != null) {
            _selectedCustomer = r.firstWhere(
              (c) => c.id == widget.quotation!.customerId,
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
                _selectedCustomer = _selectedCustomer!.copyWith(
                  locations: locs,
                );
                final index = _customers.indexWhere(
                  (c) => c.id == _selectedCustomer!.id,
                );
                if (index >= 0) {
                  _customers[index] = _selectedCustomer!;
                }
                if (widget.quotation?.locationId != null) {
                  _selectedLocation = locs.firstWhere(
                    (l) => l.id == widget.quotation!.locationId,
                    orElse: () => locs.first,
                  );
                } else if (locs.isNotEmpty) {
                  _selectedLocation = locs.first;
                }
              });
            }
          });

          // Fetch Survey if exists for this customer
          if (widget.quotation?.surveyId != null) {
            final surveyResult = await sl<SurveyRepository>().getSurveyById(
              widget.quotation!.surveyId!,
            );
            surveyResult.fold((l) => null, (s) {
              if (mounted) {
                setState(() => _selectedSurvey = s);
              }
            });
          }
        }
      }
    });

    if (widget.quotation == null) {
      await _generateSequence();
    }

    if (mounted) {
      setState(() => _isLoadingData = false);
    }
  }

  Future<void> _generateSequence() async {
    if (widget.quotation != null) return;
    final repo = sl<MarketingRepository>();
    final type = _subject == 'Surat Penawaran Pest Control' ? 'PC' : 'TC';
    final result = await repo.generateNextQuotationNumber(type, _quotationDate);
    result.fold((l) => null, (r) {
      if (mounted) {
        setState(() {
          _numberController.text = r;
        });
      }
    });
  }

  @override
  void dispose() {
    _numberController.dispose();
    _amountController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    _scopeController.dispose();
    _materialsController.dispose();
    _warrantyController.dispose();
    _paymentTermController.dispose();
    _floorsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _quotationDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _quotationDate) {
      setState(() {
        _quotationDate = picked;
      });
      if (widget.quotation == null) {
        await _generateSequence();
      }
    }
  }

  void _onSubjectChanged(String? val) {
    if (val != null) {
      setState(() {
        _subject = val;
        if (widget.quotation == null) {
          final currentFloors = int.tryParse(_floorsController.text) ?? 1;
          _scopeController.text = _generateScopeOfWork(currentFloors);
        }
      });
      if (widget.quotation == null) {
        _generateSequence();
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Customer terlebih dahulu')),
      );
      return;
    }
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Lokasi Proyek terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final user = ref.read(authStateProvider).asData?.value;
    final currentSalesId = user?.id;
    final repository = sl<MarketingRepository>();

    double totalAmount =
        double.tryParse(
          _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    double discountPercent = double.tryParse(_discountController.text) ?? 0;
    double subTotal = totalAmount - (totalAmount * (discountPercent / 100));
    double taxAmount = _includeTax ? subTotal * 0.11 : 0;
    double grandTotal = subTotal + taxAmount;

    final quotation = Quotation(
      id: widget.quotation?.id ?? const Uuid().v4(),
      customerId: _selectedCustomer!.id,
      surveyId: _selectedSurvey?.id ?? widget.quotation?.surveyId,
      locationId: _selectedLocation!.id,
      salesId:
          widget.quotation?.salesId ??
          ((currentSalesId != null && currentSalesId.length == 36)
              ? currentSalesId
              : null),
      quotationNumber: _numberController.text.trim(),
      totalAmount: totalAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      status: _status,
      notes: _notesController.text.trim(),
      termiticide: _materialsController.text
          .trim(), // Storing raw materials text
      warrantyYears: int.tryParse(_warrantyController.text) ?? 3,
      paymentTerm: _paymentTermController.text.trim(),
      quotationDate: _quotationDate,
      subject: _subject,
      scopeOfWork: _scopeController.text.trim(),
      materials: _materialsController.text.trim(),
      includeTax: _includeTax,
      discountPercent: discountPercent,
      createdAt: widget.quotation?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = widget.quotation == null
        ? await repository.createQuotation(quotation)
        : await repository.updateQuotation(quotation);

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
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Customer terlebih dahulu')),
      );
      return;
    }

    double totalAmount =
        double.tryParse(
          _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    double discountPercent = double.tryParse(_discountController.text) ?? 0;
    double subTotal = totalAmount - (totalAmount * (discountPercent / 100));
    double taxAmount = _includeTax ? subTotal * 0.11 : 0;
    double grandTotal = subTotal + taxAmount;

    final user = ref.read(authStateProvider).asData?.value;
    final currentSalesId = user?.id;

    final quotation = Quotation(
      id: widget.quotation?.id ?? 'temp',
      customerId: _selectedCustomer!.id,
      surveyId: _selectedSurvey?.id ?? widget.quotation?.surveyId,
      locationId: _selectedCustomer!.locations.isNotEmpty
          ? _selectedCustomer!.locations.first.id
          : 'default-location',
      salesId:
          widget.quotation?.salesId ??
          ((currentSalesId != null && currentSalesId.length == 36)
              ? currentSalesId
              : null),
      quotationNumber: _numberController.text.trim(),
      totalAmount: totalAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      status: _status,
      notes: _notesController.text.trim(),
      termiticide: _materialsController.text.trim(),
      warrantyYears: int.tryParse(_warrantyController.text) ?? 3,
      paymentTerm: _paymentTermController.text.trim(),
      quotationDate: _quotationDate,
      subject: _subject,
      scopeOfWork: _scopeController.text.trim(),
      materials: _materialsController.text.trim(),
      includeTax: _includeTax,
      discountPercent: discountPercent,
      createdAt: widget.quotation?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() => _isPrinting = true);

    try {
      final customer = _selectedCustomer!;
      final location = customer.locations.isNotEmpty
          ? customer.locations.firstWhere(
              (l) => l.id == quotation.locationId,
              orElse: () => customer.locations.first,
            )
          : CustomerLocation(
              id: '0',
              customerId: '0',
              address: 'Belum ada alamat',
              city: '-',
              createdAt: DateTime.now(),
            );

      final survey =
          _selectedSurvey ??
          Survey(
            id: '0',
            prospectName: customer.name,
            surveyDate: DateTime.now(),
            floors: const [],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            address: location.address,
          );

      final pdfBuilder = QuotationPdfBuilder();
      final bytes = await pdfBuilder.build(
        quotation: quotation,
        customer: customer,
        location: location,
        survey: survey,
        sales: null,
      );

      final pdfService = PdfService();
      await pdfService.printDocument(
        title: 'Penawaran_${quotation.quotationNumber}',
        build: (format) async => bytes,
      );
      if (mounted) setState(() => _isPrinting = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPrinting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pre-load base price so it is available synchronously when customer is selected
    ref.watch(basePriceProvider);

    if (_isLoadingData) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.quotation == null ? 'Buat Penawaran Baru' : 'Edit Penawaran',
        ),
        actions: [
          _isPrinting
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.print),
                  onPressed: _print,
                  tooltip: 'Cetak Penawaran',
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionHeader('INFORMASI SURAT'),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _numberController,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Penawaran *',
                        prefixIcon: Icon(Icons.numbers),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Nomor wajib diisi'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Surat',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          DateFormat('dd MMMM yyyy').format(_quotationDate),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _subject,
                decoration: const InputDecoration(
                  labelText: 'Perihal Surat *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Surat Penawaran Termite Control',
                    child: Text('Surat Penawaran Termite Control'),
                  ),
                  DropdownMenuItem(
                    value: 'Surat Penawaran Pest Control',
                    child: Text('Surat Penawaran Pest Control'),
                  ),
                ],
                onChanged: _onSubjectChanged,
              ),

              _buildSectionHeader('I. DATA CUSTOMER & PROYEK'),
              DropdownButtonFormField<Customer>(
                initialValue: _selectedCustomer,
                decoration: const InputDecoration(
                  labelText: 'Pilih Customer *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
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
                      _selectedLocation = null;
                    });

                    // Fetch locations
                    final locationsResult = await sl<CrmRepository>()
                        .getLocationsByCustomerId(val.id);
                    locationsResult.fold((l) => null, (locs) {
                      if (mounted) {
                        setState(() {
                          _selectedCustomer = val.copyWith(locations: locs);
                          final index = _customers.indexWhere(
                            (c) => c.id == val.id,
                          );
                          if (index >= 0) {
                            _customers[index] = _selectedCustomer!;
                          }
                          if (locs.isNotEmpty) {
                            _selectedLocation = locs.first;
                          }
                        });
                      }
                    });

                    // Fetch latest survey
                    final surveyResult = await sl<SurveyRepository>()
                        .getSurveysByCustomerId(val.id);
                    surveyResult.fold((l) => null, (surveys) {
                      if (mounted && surveys.isNotEmpty) {
                        setState(() {
                          _selectedSurvey = surveys.first;
                          final actualFloorsCount =
                              surveys.first.floors.isNotEmpty
                              ? surveys.first.floors.length
                              : surveys.first.totalFloors;

                          _floorsController.text = actualFloorsCount.toString();
                          if (widget.quotation == null) {
                            _scopeController.text = _generateScopeOfWork(
                              actualFloorsCount,
                            );

                            // Calculate Base Price x Total Area
                            double totalArea = 0;
                            for (var floor in _selectedSurvey!.floors) {
                              totalArea += floor.areaSqm ?? 0;
                            }
                            if (totalArea > 0) {
                              final basePrice =
                                  ref.read(basePriceProvider).valueOrNull ??
                                  0.0;
                              if (basePrice > 0) {
                                final calculatedValue = totalArea * basePrice;
                                final formatter = NumberFormat.decimalPattern(
                                  'id',
                                );
                                _amountController.text = formatter.format(
                                  calculatedValue,
                                );
                              }
                            }
                          }
                        });
                      } else {
                        setState(() {
                          _selectedSurvey = null;
                        });
                      }
                    });
                  }
                },
              ),
              if (_selectedCustomer != null &&
                  _selectedCustomer!.locations.isNotEmpty) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<CustomerLocation>(
                  initialValue: _selectedLocation,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Lokasi Proyek *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  isExpanded: true,
                  items: _selectedCustomer!.locations.map((loc) {
                    return DropdownMenuItem(
                      value: loc,
                      child: Text(
                        '${loc.address}, ${loc.city ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedLocation = val;
                      });
                    }
                  },
                ),
              ] else if (_selectedCustomer != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Customer ini belum memiliki data lokasi/proyek. Silakan tambahkan di menu Nasabah.',
                  style: TextStyle(color: Colors.red),
                ),
              ],

              _buildSectionHeader('II. LINGKUP PEKERJAAN (SCOPE OF WORK)'),
              TextFormField(
                controller: _floorsController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Lantai Bangunan (Untuk generate template)',
                  border: OutlineInputBorder(),
                  suffixText: 'Lantai',
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) {
                  if (widget.quotation == null ||
                      _scopeController.text.isNotEmpty) {
                    final floors = int.tryParse(val) ?? 1;
                    setState(() {
                      _scopeController.text = _generateScopeOfWork(floors);
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _scopeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Ketikkan lingkup pekerjaan...',
                ),
                maxLines: 8,
              ),

              _buildSectionHeader('III. BAHAN (MATERIALS)'),
              TextFormField(
                controller: _materialsController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Ketikkan spesifikasi bahan...',
                ),
                maxLines: 4,
              ),

              _buildSectionHeader('IV. LUAS BANGUNAN & V. BIAYA'),
              const Text(
                'Catatan: Luas area akan otomatis ditarik dari data Survey (jika telah ada).',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (context) {
                  double calculatedTotalArea = 0;
                  if (_selectedSurvey != null) {
                    for (var floor in _selectedSurvey!.floors) {
                      calculatedTotalArea += floor.areaSqm ?? 0;
                    }
                  }

                  return Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Total Luas Area',
                            suffixText: 'm²',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Color(0xFFF5F5F5),
                          ),
                          child: Text(
                            calculatedTotalArea > 0
                                ? calculatedTotalArea.toStringAsFixed(2)
                                : '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Nilai Pekerjaan (Rp) *',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [CurrencyInputFormatter()],
                          validator: (value) => (value == null || value.isEmpty)
                              ? 'Nilai wajib diisi'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: TextFormField(
                          controller: _discountController,
                          decoration: const InputDecoration(
                            labelText: 'Diskon (%)',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  );
                },
              ),

              _buildSectionHeader('VI. GARANSI & VII. KETENTUAN'),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _warrantyController,
                      decoration: const InputDecoration(
                        labelText: 'Lama Garansi (Tahun)',
                        border: OutlineInputBorder(),
                        suffixText: 'Tahun',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status Internal Penawaran',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'draft',
                          child: Text('Draft / Konsep'),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Menunggu Jawaban'),
                        ),
                        DropdownMenuItem(
                          value: 'accepted',
                          child: Text('Diterima'),
                        ),
                        DropdownMenuItem(
                          value: 'rejected',
                          child: Text('Ditolak'),
                        ),
                      ],
                      onChanged: (val) => setState(() => _status = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentTermController,
                decoration: const InputDecoration(
                  labelText: 'Termin Pembayaran *',
                  hintText: 'Contoh: DP 50% - Pelunasan 50%',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Termin Pembayaran wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Tambahkan PPN 11%'),
                subtitle: const Text(
                  'Total biaya akan otomatis ditambahkan PPN pada cetakan PDF.',
                ),
                value: _includeTax,
                onChanged: (val) => setState(() => _includeTax = val),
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
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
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
                    label: Text(
                      _isSaving ? 'Menyimpan...' : 'Simpan Penawaran',
                    ),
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
