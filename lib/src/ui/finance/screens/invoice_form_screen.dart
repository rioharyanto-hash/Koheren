import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection.dart';
import '../../../domain/finance/entities/invoice.dart';
import '../../../domain/finance/repositories/finance_repository.dart';

class InvoiceFormScreen extends StatefulWidget {
  final Invoice? invoice;
  const InvoiceFormScreen({super.key, this.invoice});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numberController;
  late TextEditingController _amountController;
  late TextEditingController _taxController;
  DateTime? _dueDate;
  String _status = 'unpaid';

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text:
          widget.invoice?.invoiceNumber ??
          'INV-${DateTime.now().millisecondsSinceEpoch}',
    );
    _amountController = TextEditingController(
      text: widget.invoice?.totalAmount.toString() ?? '0',
    );
    _taxController = TextEditingController(
      text: widget.invoice?.taxAmount.toString() ?? '0',
    );
    _dueDate =
        widget.invoice?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _status = widget.invoice?.status ?? 'unpaid';
  }

  @override
  void dispose() {
    _numberController.dispose();
    _amountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final total = double.tryParse(_amountController.text) ?? 0;
    final tax = double.tryParse(_taxController.text) ?? 0;

    final repository = sl<FinanceRepository>();
    final invoice = Invoice(
      id: widget.invoice?.id ?? const Uuid().v4(),
      quotationId: widget.invoice?.quotationId,
      locationId:
          widget.invoice?.locationId ??
          'default-loc', // Should ideally come from selection
      invoiceNumber: _numberController.text.trim(),
      totalAmount: total,
      taxAmount: tax,
      grandTotal: total + tax,
      status: _status,
      dueDate: _dueDate,
      paidAt: _status == 'paid'
          ? (widget.invoice?.paidAt ?? DateTime.now())
          : null,
      createdAt: widget.invoice?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = widget.invoice == null
        ? await repository.createInvoice(invoice)
        : await repository.updateInvoice(invoice);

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
          Navigator.pop(context, true);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.invoice == null ? 'Buat Invoice Baru' : 'Edit Invoice',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _numberController,
                decoration: const InputDecoration(
                  labelText: 'Nomor Invoice *',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Nomor wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Total Tagihan *',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Total wajib diisi'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _taxController,
                      decoration: const InputDecoration(
                        labelText: 'Pajak (PPN)',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Batas Waktu Pembayaran (Due Date)'),
                subtitle: Text(
                  _dueDate == null
                      ? 'Belum dipilih'
                      : DateFormat('dd MMMM yyyy').format(_dueDate!),
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _selectDate,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status Pembayaran',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'unpaid',
                    child: Text('Belum Dibayar'),
                  ),
                  DropdownMenuItem(value: 'paid', child: Text('Lunas')),
                  DropdownMenuItem(
                    value: 'cancelled',
                    child: Text('Dibatalkan'),
                  ),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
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
                    label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Invoice'),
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
