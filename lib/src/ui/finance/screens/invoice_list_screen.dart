import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection.dart';
import '../../../core/services/pdf_service.dart';
import '../../../domain/finance/entities/invoice.dart';
import '../../../domain/finance/repositories/finance_repository.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../pdf/receipt_pdf_builder.dart';
import '../../auth/providers/auth_provider.dart';
import 'invoice_form_screen.dart';

class InvoiceListScreen extends ConsumerStatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  ConsumerState<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends ConsumerState<InvoiceListScreen> {
  final _repository = sl<FinanceRepository>();
  List<Invoice> _invoices = [];
  bool _isLoading = true;
  String? _errorMessage;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _repository.getInvoices();

    if (mounted) {
      result.fold(
        (failure) => setState(() {
          _errorMessage = failure.message;
          _isLoading = false;
        }),
        (invoices) => setState(() {
          _invoices = invoices;
          _isLoading = false;
        }),
      );
    }
  }

  Future<void> _deleteInvoice(Invoice invoice) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus invoice ${invoice.invoiceNumber}?',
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
    final result = await _repository.deleteInvoice(invoice.id);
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
              content: Text('Data invoice berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          _loadInvoices();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).asData?.value;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Penagihan (Invoice)'),
        actions: [
          IconButton(onPressed: _loadInvoices, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _buildBody(isAdmin),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const InvoiceFormScreen()),
          );
          if (result == true) _loadInvoices();
        },
        label: const Text('Buat Invoice'),
        icon: const Icon(Icons.receipt_long),
      ),
    );
  }

  Widget _buildBody(bool isAdmin) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: $_errorMessage',
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadInvoices,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_invoices.isEmpty) {
      return const Center(child: Text('Belum ada data penagihan.'));
    }

    return ListView.builder(
      itemCount: _invoices.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final invoice = _invoices[index];
        final bool isPaid = invoice.status.toLowerCase() == 'paid';
        final bool isOverdue =
            !isPaid &&
            invoice.dueDate != null &&
            invoice.dueDate!.isBefore(DateTime.now());

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isPaid
                  ? Colors.green.withValues(alpha: 0.1)
                  : (isOverdue
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.blue.withValues(alpha: 0.1)),
              child: Icon(
                isPaid
                    ? Icons.check_circle
                    : (isOverdue ? Icons.error : Icons.receipt_long),
                color: isPaid
                    ? Colors.green
                    : (isOverdue ? Colors.red : Colors.blue),
              ),
            ),
            title: Text(
              '${index + 1}. ${invoice.invoiceNumber}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currencyFormat.format(invoice.grandTotal),
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (invoice.dueDate != null)
                  Text(
                    'Jatuh Tempo: ${DateFormat('dd MMM yyyy').format(invoice.dueDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.red : Colors.grey,
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? Colors.green
                        : (isOverdue ? Colors.red : Colors.orange),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    invoice.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) async {
                    if (value == 'print') {
                      _printReceipt(invoice);
                    } else if (value == 'edit') {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              InvoiceFormScreen(invoice: invoice),
                        ),
                      );
                      if (result == true) _loadInvoices();
                    } else if (value == 'delete') {
                      _deleteInvoice(invoice);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'print',
                      child: Row(
                        children: [
                          Icon(Icons.print_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Cetak Kwitansi'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Edit Invoice'),
                        ],
                      ),
                    ),
                    if (isAdmin)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: Colors.red,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Hapus Invoice',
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
        );
      },
    );
  }

  Future<void> _printReceipt(Invoice invoice) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );

      // 1. Fetch Quotation to get CustomerId
      // If invoice doesn't have quotationId, we can't find customer easily unless invoice has customerId (IT DOES NOT)
      // So assuming quotationId exists.
      if (invoice.quotationId == null) {
        throw Exception('Invoice failed to link with Quotation (Missing ID)');
      }

      final marketingRepo = sl<MarketingRepository>();
      final crmRepo = sl<CrmRepository>();

      final quotationResult = await marketingRepo.getQuotationById(
        invoice.quotationId!,
      );
      final quotation = quotationResult.getOrElse(
        () => throw Exception('Quotation not found'),
      );

      // 2. Fetch Customer
      if (quotation.customerId == null) {
        throw Exception('Quotation does not have a linked Customer');
      }

      final customerResult = await crmRepo.getCustomerById(
        quotation.customerId!,
      );
      final customer = customerResult.getOrElse(
        () => throw Exception('Customer not found'),
      );

      // 3. Generate PDF
      final pdfBuilder = ReceiptPdfBuilder();
      final bytes = await pdfBuilder.build(
        invoice: invoice,
        customer: customer,
      );

      if (mounted) Navigator.pop(context); // Dismiss loading

      // 4. Print
      final pdfService = PdfService();
      await pdfService.printDocument(
        title: 'Kwitansi_${invoice.invoiceNumber}',
        build: (format) async => bytes,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
