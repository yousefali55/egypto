import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';

class HomePropertiesRepo {
  HomePropertiesRepo(this._apiService);

  final ApiService _apiService;

  Future<SearchPropertiesPage> searchProperties({
    SearchPropertiesFilters filters = const SearchPropertiesFilters(),
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = filters.toQueryParameters()
        ..['pageNumber'] = pageNumber
        ..['pageSize'] = pageSize;
      return await _apiService.searchProperties(query);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }
}
