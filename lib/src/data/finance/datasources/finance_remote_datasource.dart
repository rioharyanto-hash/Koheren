import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/invoice_dto.dart';

abstract class FinanceRemoteDataSource {
  Future<List<InvoiceDto>> getInvoices();
  Future<InvoiceDto> getInvoiceById(String id);
  Future<InvoiceDto> createInvoice(InvoiceDto invoice);
  Future<InvoiceDto> updateInvoice(InvoiceDto invoice);
  Future<void> deleteInvoice(String id);
}

class FinanceRemoteDataSourceImpl implements FinanceRemoteDataSource {
  final SupabaseClient client;
  static const String table = 'finance_transactions';

  FinanceRemoteDataSourceImpl({required this.client});

  @override
  Future<List<InvoiceDto>> getInvoices() async {
    final response = await client
        .from(table)
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => InvoiceDto.fromJson(json)).toList();
  }

  @override
  Future<InvoiceDto> getInvoiceById(String id) async {
    final response = await client.from(table).select().eq('id', id).single();
    return InvoiceDto.fromJson(response);
  }

  @override
  Future<InvoiceDto> createInvoice(InvoiceDto invoice) async {
    final response = await client
        .from(table)
        .insert(invoice.toJson())
        .select()
        .single();
    return InvoiceDto.fromJson(response);
  }

  @override
  Future<InvoiceDto> updateInvoice(InvoiceDto invoice) async {
    final response = await client
        .from(table)
        .update(invoice.toJson())
        .eq('id', invoice.id)
        .select()
        .single();
    return InvoiceDto.fromJson(response);
  }

  @override
  Future<void> deleteInvoice(String id) async {
    await client.from(table).delete().eq('id', id);
  }
}
