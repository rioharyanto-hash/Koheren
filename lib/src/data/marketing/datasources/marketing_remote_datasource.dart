/// Marketing Remote Data Source - Supabase Implementation
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quotation_dto.dart';

abstract class MarketingRemoteDataSource {
  Future<List<QuotationDto>> getQuotations();
  Future<QuotationDto> getQuotationById(String id);
  Future<QuotationDto> createQuotation(QuotationDto quotation);
  Future<QuotationDto> updateQuotation(QuotationDto quotation);
  Future<void> deleteQuotation(String id);
  Future<int> getLatestQuotationSequence(String type, int month, int year);
}

class MarketingRemoteDataSourceImpl implements MarketingRemoteDataSource {
  final SupabaseClient client;
  static const String quotationsTable = 'quotations';

  MarketingRemoteDataSourceImpl({required this.client});

  @override
  Future<List<QuotationDto>> getQuotations() async {
    final response = await client
        .from(quotationsTable)
        .select()
        .order('created_at', ascending: false);
    return (response as List)
        .map((json) => QuotationDto.fromJson(json))
        .toList();
  }

  @override
  Future<QuotationDto> getQuotationById(String id) async {
    final response = await client
        .from(quotationsTable)
        .select()
        .eq('id', id)
        .single();
    return QuotationDto.fromJson(response);
  }

  @override
  Future<QuotationDto> createQuotation(QuotationDto quotation) async {
    final response = await client
        .from(quotationsTable)
        .insert(quotation.toJson())
        .select()
        .single();
    return QuotationDto.fromJson(response);
  }

  @override
  Future<QuotationDto> updateQuotation(QuotationDto quotation) async {
    final response = await client
        .from(quotationsTable)
        .update(quotation.toJson())
        .eq('id', quotation.id)
        .select()
        .single();
    return QuotationDto.fromJson(response);
  }

  @override
  Future<void> deleteQuotation(String id) async {
    await client.from(quotationsTable).delete().eq('id', id);
  }

  @override
  Future<int> getLatestQuotationSequence(
    String type,
    int month,
    int year,
  ) async {
    final monthStr = month.toString().padLeft(2, '0');
    final suffix = '/$type/$monthStr/$year';

    final response = await client
        .from(quotationsTable)
        .select('quotation_number')
        .like('quotation_number', '%$suffix')
        .order('created_at', ascending: false);

    final list = response as List;
    if (list.isEmpty) return 0;

    int maxSeq = 0;
    for (var item in list) {
      final qn = item['quotation_number'] as String?;
      if (qn != null) {
        final parts = qn.split('/');
        if (parts.isNotEmpty) {
          final seq = int.tryParse(parts[0]) ?? 0;
          if (seq > maxSeq) maxSeq = seq;
        }
      }
    }
    return maxSeq;
  }
}
