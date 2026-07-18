import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/injection.dart';
import '../../../core/services/pdf_service.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/survey/entities/survey.dart';
import '../pdf/quotation_pdf_builder.dart';
import '../../auth/providers/auth_provider.dart';

class QuotationListScreen extends ConsumerStatefulWidget {
  const QuotationListScreen({super.key});

  @override
  ConsumerState<QuotationListScreen> createState() =>
      _QuotationListScreenState();
}

class _QuotationListScreenState extends ConsumerState<QuotationListScreen> {
  final _repository = sl<MarketingRepository>();
  final _crmRepository = sl<CrmRepository>();
  List<Quotation> _quotations = [];
  List<Quotation> _filteredQuotations = [];
  Map<String, Customer> _customersMap = {};
  Map<String, CustomerLocation> _locationsMap = {};
  Map<String, Survey> _surveysMap = {};
  bool _isLoading = true;
  String? _errorMessage;
  String? _expandedQuotationId;
  final TextEditingController _searchController = TextEditingController();

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadQuotations();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredQuotations = _quotations.where((quote) {
        final custName =
            _customersMap[quote.customerId]?.name.toLowerCase() ?? '';
        return quote.quotationNumber.toLowerCase().contains(query) ||
            custName.contains(query);
      }).toList();
    });
  }

  Future<void> _loadQuotations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _repository.getQuotations();
    final customerResult = await _crmRepository.getCustomers();
    final surveyResult = await sl<SurveyRepository>().getSurveys();

    if (mounted) {
      if (result.isLeft()) {
        setState(() {
          _errorMessage = result.fold((l) => l.message, (r) => null);
          _isLoading = false;
        });
        return;
      }

      final quotations = result.getOrElse(() => []);
      final customers = customerResult.getOrElse(() => []);
      final surveys = surveyResult.getOrElse(() => []);
      final custMap = {for (var c in customers) c.id: c};
      final locMap = {
        for (var c in customers)
          for (var l in c.locations) l.id: l,
      };
      final survMap = {for (var s in surveys) s.id: s};

      setState(() {
        _quotations = quotations;
        _filteredQuotations = quotations;
        _customersMap = custMap;
        _locationsMap = locMap;
        _surveysMap = survMap;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteQuotation(Quotation quotation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus data penawaran ${quotation.quotationNumber}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (mounted) setState(() => _isLoading = true);
    final result = await _repository.deleteQuotation(quotation.id);
    if (mounted) {
      result.fold(
        (failure) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus: ${failure.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data penawaran berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          _loadQuotations();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(authStateProvider).asData?.value;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: Colors.transparent, // Inherits from MainLayout
      appBar: AppBar(
        title: const Text('Penawaran (Quotation)'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: _loadQuotations,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(isDark),
          Expanded(child: _buildBody(isDark, isAdmin)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await context.push('/marketing/new');
          if (result == true) _loadQuotations();
        },
        label: const Text(
          'Buat Penawaran',
          style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
        icon: const Icon(Icons.add_chart_rounded),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari nomor penawaran...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
          filled: true,
          fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isDark, bool isAdmin) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFEF4444),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Color(0xFFEF4444)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadQuotations,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_quotations.isEmpty) {
      return _buildEmptyState(
        isDark: isDark,
        icon: Icons.request_quote_outlined,
        title: 'Belum Ada Penawaran',
        message: 'Data penawaran masih kosong. Silakan buat penawaran baru.',
      );
    }

    if (_filteredQuotations.isEmpty) {
      return _buildEmptyState(
        isDark: isDark,
        icon: Icons.search_off_rounded,
        title: 'Penawaran Tidak Ditemukan',
        message:
            'Pencarian "${_searchController.text}" tidak memberikan hasil.',
      );
    }

    return ListView.separated(
      itemCount: _filteredQuotations.length,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final quotation = _filteredQuotations[index];
        final customer = _customersMap[quotation.customerId];
        final location = _locationsMap[quotation.locationId];
        final survey = quotation.surveyId != null
            ? _surveysMap[quotation.surveyId]
            : null;

        return _buildQuotationCard(
          quotation,
          customer,
          location,
          survey,
          index,
          isDark,
          isAdmin,
        );
      },
    );
  }

  Widget _buildQuotationCard(
    Quotation quotation,
    Customer? customer,
    CustomerLocation? location,
    Survey? survey,
    int index,
    bool isDark,
    bool isAdmin,
  ) {
    final status = quotation.status.toLowerCase();

    Color statusColor = const Color(0xFF64748B);
    IconData statusIcon = Icons.help_outline_rounded;

    if (status == 'draft' || status == 'pending') {
      statusColor = const Color(0xFFF59E0B);
      statusIcon = Icons.hourglass_top_rounded;
    } else if (status == 'accepted') {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle_rounded;
    } else if (status == 'rejected') {
      statusColor = const Color(0xFFEF4444);
      statusIcon = Icons.cancel_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: const Color(0xFF94A3B8).withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() {
              if (_expandedQuotationId == quotation.id) {
                _expandedQuotationId = null;
              } else {
                _expandedQuotationId = quotation.id;
              }
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(statusIcon, color: statusColor, size: 24),
                    ),
                    const SizedBox(width: 16),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${customer?.name ?? 'Unknown Customer'}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.receipt_long_rounded,
                                size: 14,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                quotation.quotationNumber,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                ).format(quotation.createdAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(width: 12),
                              _buildStatusChip(quotation.status, statusColor),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Popup Menu
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      onSelected: (value) async {
                        if (value == 'print') {
                          _printQuotation(quotation);
                        } else if (value == 'edit') {
                          final result = await context.push(
                            '/marketing/edit',
                            extra: quotation,
                          );
                          if (result == true) _loadQuotations();
                        } else if (value == 'delete') {
                          _deleteQuotation(quotation);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'print',
                          child: Row(
                            children: [
                              Icon(
                                Icons.print_outlined,
                                size: 20,
                                color: isDark
                                    ? const Color(0xFFCBD5E1)
                                    : const Color(0xFF475569),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Cetak PDF',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFF8FAFC)
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: isDark
                                    ? const Color(0xFFCBD5E1)
                                    : const Color(0xFF475569),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Edit Penawaran',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFF8FAFC)
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isAdmin)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Hapus Penawaran',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_expandedQuotationId == quotation.id)
                _buildExpandedDetails(
                  quotation,
                  customer,
                  location,
                  survey,
                  isDark,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedDetails(
    Quotation quotation,
    Customer? customer,
    CustomerLocation? location,
    Survey? survey,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0F172A).withValues(alpha: 0.5)
            : const Color(0xFFF8FAFC),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDetailRow('Perihal', quotation.subject ?? '-', isDark),
          const SizedBox(height: 8),
          _buildDetailRow('Alamat Lokasi', location?.address ?? '-', isDark),
          const SizedBox(height: 8),
          _buildDetailRow(
            'Total Biaya',
            _currencyFormat.format(quotation.totalAmount),
            isDark,
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Diskon', '${quotation.discountPercent}%', isDark),
          const SizedBox(height: 8),
          _buildDetailRow(
            'Grand Total',
            _currencyFormat.format(quotation.grandTotal),
            isDark,
          ),
          const SizedBox(height: 16),
          Text(
            'Informasi Tambahan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Termite', quotation.termiticide, isDark),
          const SizedBox(height: 8),
          _buildDetailRow(
            'Garansi',
            '${quotation.warrantyYears} Tahun',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Termin', quotation.paymentTerm ?? '-', isDark),
          if (survey != null && survey.floors.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Luas Bangunan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                double totalArea = 0;
                for (var floor in survey.floors) {
                  totalArea += floor.areaSqm ?? 0;
                }
                return _buildDetailRow(
                  'Total Luas',
                  '${totalArea.toStringAsFixed(2)} m²',
                  isDark,
                );
              },
            ),
            for (var floor in survey.floors)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _buildDetailRow(
                  ' - Lantai ${floor.floorNumber}',
                  '${(floor.areaSqm ?? 0).toStringAsFixed(2)} m²',
                  isDark,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required bool isDark,
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 48,
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _printQuotation(Quotation quotation) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mempersiapkan dokumen...'),
          duration: Duration(seconds: 1),
        ),
      );

      // Fetch related data
      final crmRepo = sl<CrmRepository>();
      final surveyRepo = sl<SurveyRepository>();

      // 1. Customer
      final customerResult = await crmRepo.getCustomerById(
        quotation.customerId!,
      );
      final customer = customerResult.getOrElse(
        () => throw Exception('Customer not found'),
      );

      // 2. Location
      final locationsResult = await crmRepo.getLocationsByCustomerId(
        quotation.customerId!,
      );
      final locations = locationsResult.getOrElse(() => []);
      final location = locations.firstWhere(
        (l) => l.id == quotation.locationId,
        orElse: () => locations.isNotEmpty
            ? locations.first
            : CustomerLocation(
                id: '0',
                customerId: '0',
                address: 'Unknown Address',
                city: '-',
                createdAt: DateTime.now(),
              ),
      );

      // 3. Survey
      Survey survey;
      if (quotation.surveyId != null) {
        final surveyResult = await surveyRepo.getSurveyById(
          quotation.surveyId!,
        );
        survey = surveyResult.getOrElse(
          () => throw Exception('Survey not found'),
        );
      } else {
        survey = Survey(
          id: '0',
          prospectName: customer.name,
          surveyDate: DateTime.now(),
          floors: const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          address: 'Unknown',
        );
      }

      // 4. Sales/User
      final sales = null;

      // Generate PDF
      final pdfBuilder = QuotationPdfBuilder();
      final bytes = await pdfBuilder.build(
        quotation: quotation,
        customer: customer,
        location: location,
        survey: survey,
        sales: sales,
      );

      if (!mounted) return;

      // Print/Share
      final pdfService = PdfService();
      await pdfService.printDocument(
        title: 'Penawaran_${quotation.quotationNumber}',
        build: (format) async => bytes,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
