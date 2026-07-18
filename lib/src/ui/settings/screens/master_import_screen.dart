import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';

import 'package:uuid/uuid.dart';

import '../../../core/di/injection.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/operations/entities/spk.dart';
import '../../../domain/finance/entities/invoice.dart';

import '../../../domain/crm/repositories/crm_repository.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../../../domain/operations/repositories/spk_repository.dart';
import '../../../domain/finance/repositories/finance_repository.dart';

class MasterImportScreen extends ConsumerStatefulWidget {
  const MasterImportScreen({super.key});

  @override
  ConsumerState<MasterImportScreen> createState() => _MasterImportScreenState();
}

class _MasterImportScreenState extends ConsumerState<MasterImportScreen> {
  bool _isProcessing = false;
  double _progress = 0;
  String _currentStatus = '';
  final List<String> _logs = [];

  final _crmRepo = sl<CrmRepository>();
  final _surveyRepo = sl<SurveyRepository>();
  final _marketingRepo = sl<MarketingRepository>();
  final _spkRepo = sl<SpkRepository>();
  final _financeRepo = sl<FinanceRepository>();

  void _addLog(String log) {
    setState(() {
      _logs.insert(
        0,
        '${DateTime.now().toIso8601String().substring(11, 19)} - $log',
      );
    });
  }

  Future<void> _downloadTemplate() async {
    try {
      final header = [
        'Nama Nasabah',
        'Tipe Nasabah',
        'Telepon',
        'Email',
        'Nama Perusahaan',
        'PIC Marketing',
        'Alamat Proyek',
        'Kota',
        'Tipe Bangunan',
        'Jumlah Lantai',
        'Luas Per Lantai (m2)',
        'Judul Proyek',
        'Ruang Lingkup',
        'Bahan Kimia',
        'Garansi (Tahun)',
        'Termin Pembayaran',
        'Nilai Pekerjaan (Rp)',
        'Diskon (%)',
        'Status Penawaran',
        'Nomor SPK',
        'Tanggal Mulai Pekerjaan (YYYY-MM-DD)',
        'Tanggal Selesai Pekerjaan (YYYY-MM-DD)',
        'Status SPK',
        'Nomor Invoice',
        'Status Pembayaran',
        'Tanggal Jatuh Tempo (YYYY-MM-DD)',
      ];

      final csvData = const ListToCsvConverter().convert([
        header,
        [
          'Budi Santoso',
          'Pribadi',
          '08123456789',
          'budi@example.com',
          '',
          'Andi',
          'Jl. Contoh No 1',
          'Jakarta',
          'Rumah',
          '2',
          '50, 40',
          'Anti Rayap Pra-Konstruksi',
          'Seluruh area pondasi',
          'Premise 200 SL',
          '3',
          'DP 50%',
          '5000000',
          '10',
          'accepted',
          'SPK-001/2026',
          '2026-06-01',
          '2026-06-02',
          'completed',
          'INV-001/2026',
          'paid',
          '2026-06-15',
        ],
      ]);

      String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Pilih Folder untuk Simpan Template',
      );

      if (selectedDirectory != null) {
        final file = File('$selectedDirectory/Template_Master_Import.csv');
        await file.writeAsString(csvData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Template berhasil disimpan di $selectedDirectory'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan template: $e')));
      }
    }
  }

  Future<void> _processImport() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null) return;

      setState(() {
        _isProcessing = true;
        _progress = 0;
        _logs.clear();
        _currentStatus = 'Membaca file CSV...';
      });

      final file = File(result.files.single.path!);
      final csvString = await file.readAsString();
      final List<List<dynamic>> rows = const CsvToListConverter().convert(
        csvString,
      );

      if (rows.length <= 1) {
        throw Exception('File CSV kosong atau hanya berisi header');
      }

      // Pre-fetch existing customers to prevent duplicate names
      _addLog('Mengambil data nasabah yang sudah ada...');
      final existingCustomersRes = await _crmRepo.getCustomers();
      List<Customer> existingCustomers = [];
      existingCustomersRes.fold(
        (l) => _addLog('Gagal mengambil nasabah awal: ${l.message}'),
        (r) => existingCustomers = r,
      );

      final int totalRows = rows.length - 1; // skip header
      int successCount = 0;
      int errorCount = 0;

      for (int i = 1; i <= totalRows; i++) {
        final row = rows[i];
        try {
          setState(() {
            _progress = i / totalRows;
            _currentStatus = 'Memproses baris $i dari $totalRows...';
          });

          // Pad row if it has missing columns at the end
          while (row.length < 26) {
            row.add('');
          }

          // Safely parse a cell
          String strAt(int index) => row[index]?.toString().trim() ?? '';
          double doubleAt(int index) =>
              double.tryParse(
                strAt(index).replaceAll(RegExp(r'[^0-9.]'), ''),
              ) ??
              0.0;
          int intAt(int index) =>
              int.tryParse(strAt(index).replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          DateTime? dateAt(int index) {
            final str = strAt(index);
            if (str.isEmpty) return null;
            try {
              return DateTime.parse(str);
            } catch (e) {
              return null;
            }
          }

          // 1. Customer
          final customerName = strAt(0);
          if (customerName.isEmpty) continue; // Skip invalid rows gracefully

          _addLog('Menganalisa Nasabah: $customerName');

          Customer? currentCustomer;
          try {
            currentCustomer = existingCustomers.firstWhere(
              (c) => c.name.toLowerCase() == customerName.toLowerCase(),
            );
          } catch (e) {
            currentCustomer = null;
          }

          if (currentCustomer == null) {
            final newCust = Customer(
              id: const Uuid().v4(),
              name: customerName,
              type: strAt(1).isNotEmpty ? strAt(1) : 'Pribadi',
              phone: strAt(2).isNotEmpty ? strAt(2) : null,
              email: strAt(3).isNotEmpty ? strAt(3) : null,
              companyName: strAt(4).isNotEmpty ? strAt(4) : null,
              marketingPic: strAt(5).isNotEmpty ? strAt(5) : null,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
            final res = await _crmRepo.createCustomer(newCust);
            res.fold(
              (l) => throw Exception('Gagal simpan Nasabah: ${l.message}'),
              (r) {
                currentCustomer = r;
                existingCustomers.add(r);
                _addLog('Nasabah baru dibuat: $customerName');
              },
            );
          }

          if (currentCustomer == null) throw Exception('Customer is null');

          // 2. Location
          final address = strAt(6);
          CustomerLocation? currentLocation;
          if (address.isNotEmpty) {
            final newLoc = CustomerLocation(
              id: const Uuid().v4(),
              customerId: currentCustomer!.id,
              address: address,
              city: strAt(7).isNotEmpty ? strAt(7) : null,
              buildingType: strAt(8).isNotEmpty ? strAt(8) : null,
              totalFloors: intAt(9) > 0 ? intAt(9) : 1,
              createdAt: DateTime.now(),
            );
            final locRes = await _crmRepo.addLocation(newLoc);
            locRes.fold(
              (l) => throw Exception('Gagal simpan Lokasi: ${l.message}'),
              (r) {
                currentLocation = r;
                _addLog('Lokasi ditambahkan: $address');
              },
            );
          }

          // 3. Survey & Floors
          String? surveyId;
          if (currentLocation != null && intAt(9) > 0) {
            surveyId = const Uuid().v4();
            final survey = Survey(
              id: surveyId,
              customerId: currentCustomer!.id,
              prospectName: currentCustomer!.name,
              address: currentLocation!.address,
              city: currentLocation!.city,
              buildingType: currentLocation!.buildingType,
              totalFloors: currentLocation!.totalFloors,
              surveyDate: DateTime.now(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );

            // Wait, does createSurvey exist? Let's check...
            // If not we just create the objects... Yes, SurveyRepo has createSurvey.
            final survRes = await _surveyRepo.createSurvey(survey);
            survRes.fold((l) => surveyId = null, (r) => null);

            if (surveyId != null) {
              final areasStr = strAt(10);
              final areas = areasStr
                  .split(',')
                  .map((e) => double.tryParse(e.trim()) ?? 0.0)
                  .toList();
              for (int f = 1; f <= currentLocation!.totalFloors; f++) {
                final floorArea = (f - 1 < areas.length) ? areas[f - 1] : 0.0;
                final sf = SurveyFloor(
                  id: const Uuid().v4(),
                  surveyId: surveyId!,
                  floorNumber: f,
                  floorName: 'Lantai $f',
                  areaSqm: floorArea > 0 ? floorArea : null,
                  createdAt: DateTime.now(),
                );
                await _surveyRepo.addFloor(sf);
              }
              _addLog('Survey & Lantai ditambahkan');
            }
          }

          // 4. Quotation
          final projSubject = strAt(11);
          Quotation? currentQuotation;
          if (projSubject.isNotEmpty && currentLocation != null) {
            final q = Quotation(
              id: const Uuid().v4(),
              quotationNumber:
                  'Q-${DateTime.now().millisecondsSinceEpoch}', // Temporary auto-number
              customerId: currentCustomer!.id,
              surveyId: surveyId,
              locationId: currentLocation!.id,
              subject: projSubject,
              scopeOfWork: strAt(12).isNotEmpty ? strAt(12) : null,
              termiticide: strAt(13).isNotEmpty ? strAt(13) : 'Default',
              warrantyYears: intAt(14) > 0 ? intAt(14) : 3,
              paymentTerm: strAt(15).isNotEmpty ? strAt(15) : null,
              totalAmount: doubleAt(16),
              discountPercent: doubleAt(17),
              status: strAt(18).isNotEmpty ? strAt(18) : 'accepted',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );

            final qRes = await _marketingRepo.createQuotation(q);
            qRes.fold(
              (l) => throw Exception('Gagal simpan Penawaran: ${l.message}'),
              (r) {
                currentQuotation = r;
                _addLog('Penawaran ditambahkan: $projSubject');
              },
            );
          }

          // 5. SPK
          final spkNumber = strAt(19);
          if (spkNumber.isNotEmpty && currentQuotation != null) {
            final spk = Spk(
              id: const Uuid().v4(),
              spkNumber: spkNumber,
              quotationId: currentQuotation!.id,
              customerId: currentCustomer!.id,
              surveyId: surveyId ?? '',
              scheduleDate: dateAt(20) ?? DateTime.now(),
              status: strAt(22).isNotEmpty ? strAt(22) : 'completed',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
            final sRes = await _spkRepo.createSpk(spk);
            sRes.fold(
              (l) => _addLog('SPK Gagal: ${l.message}'),
              (r) => _addLog('SPK ditambahkan: $spkNumber'),
            );
          }

          // 6. Invoice
          final invNumber = strAt(23);
          if (invNumber.isNotEmpty && currentQuotation != null) {
            final inv = Invoice(
              id: const Uuid().v4(),
              invoiceNumber: invNumber,
              quotationId: currentQuotation!.id,
              locationId: currentLocation!.id,
              dueDate: dateAt(25),
              grandTotal: currentQuotation!.totalAmount, // Map to grandTotal
              status: strAt(24).isNotEmpty ? strAt(24) : 'paid',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
            final iRes = await _financeRepo.createInvoice(inv);
            iRes.fold(
              (l) => _addLog('Invoice Gagal: ${l.message}'),
              (r) => _addLog('Invoice ditambahkan: $invNumber'),
            );
          }

          successCount++;
        } catch (e) {
          errorCount++;
          _addLog('Error di Baris $i: $e');
        }
      }

      setState(() {
        _isProcessing = false;
        _currentStatus = 'Selesai: $successCount sukses, $errorCount gagal.';
        _progress = 1.0;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _currentStatus = 'Terjadi kesalahan sistem: $e';
      });
      _addLog('Kesalahan Fatal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Master Import Data')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 48,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Impor Data Keseluruhan (Nasabah, Proyek, Tagihan)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Unduh template CSV terlebih dahulu, isi dengan data transaksi lama Anda, lalu unggah file tersebut. Sistem akan otomatis mendistribusikan data ke seluruh tabel yang berelasi.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _isProcessing ? null : _downloadTemplate,
                          icon: const Icon(Icons.download),
                          label: const Text('Unduh Template CSV'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _isProcessing ? null : _processImport,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Pilih File & Impor'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_isProcessing || _progress > 0) ...[
              Text(
                _currentStatus,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 16),
            ],
            const Text(
              'Log Proses:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        _logs[index],
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontFamily: 'Courier',
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
