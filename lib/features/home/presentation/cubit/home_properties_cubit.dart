import 'package:bloc/bloc.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/home/data/repository/home_properties_repo.dart';

sealed class HomePropertiesState {}

final class HomePropertiesLoading extends HomePropertiesState {}

final class HomePropertiesFailure extends HomePropertiesState {
  HomePropertiesFailure(this.message);

  final String message;
}

final class HomePropertiesLoaded extends HomePropertiesState {
  HomePropertiesLoaded(
    this.page, {
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final SearchPropertiesPage page;
  final bool isLoadingMore;
  final bool loadMoreFailed;
}

class HomePropertiesCubit extends Cubit<HomePropertiesState> {
  HomePropertiesCubit(this._repository) : super(HomePropertiesLoading());

  final HomePropertiesRepo _repository;
  SearchPropertiesFilters _currentFilters = const SearchPropertiesFilters();
  SearchPropertiesFilters? _activeFilters;
  int _requestId = 0;
  bool _loadingFirstPage = false;
  bool _loadingMore = false;

  SearchPropertiesFilters get currentFilters => _currentFilters;

  Future<void> load() => _fetch(_currentFilters);

  Future<void> search(SearchPropertiesFilters filters) {
    _currentFilters = filters;
    return _fetch(filters);
  }

  Future<void> loadNextPage() async {
    final currentState = state;
    if (currentState is! HomePropertiesLoaded ||
        !currentState.page.hasNextPage ||
        _loadingFirstPage ||
        _loadingMore) {
      return;
    }

    final requestId = ++_requestId;
    final filters = _currentFilters;
    _activeFilters = filters;
    _loadingMore = true;
    emit(HomePropertiesLoaded(currentState.page, isLoadingMore: true));
    try {
      final nextPage = await _repository.searchProperties(
        filters: filters,
        pageNumber: currentState.page.pageNumber + 1,
        pageSize: 20,
      );
      if (!isClosed && requestId == _requestId) {
        final latestState = state;
        if (latestState is HomePropertiesLoaded) {
          final existingIds = currentState.page.items
              .map((property) => property.id)
              .where((id) => id.isNotEmpty)
              .toSet();
          final newItems = nextPage.items.where(
            (property) => property.id.isEmpty || existingIds.add(property.id),
          );
          emit(
            HomePropertiesLoaded(
              SearchPropertiesPage(
                items: [...currentState.page.items, ...newItems],
                pageNumber: nextPage.pageNumber,
                totalPages: nextPage.totalPages,
                totalCount: nextPage.totalCount,
                hasPreviousPage: nextPage.hasPreviousPage,
                hasNextPage: nextPage.hasNextPage,
              ),
            ),
          );
        }
      }
    } on Object {
      if (!isClosed && requestId == _requestId) {
        emit(HomePropertiesLoaded(currentState.page, loadMoreFailed: true));
      }
    } finally {
      if (requestId == _requestId) _loadingMore = false;
    }
  }

  Future<void> _fetch(SearchPropertiesFilters filters) async {
    if (_loadingFirstPage && filters == _activeFilters) return;
    final requestId = ++_requestId;
    _loadingFirstPage = true;
    _loadingMore = false;
    _activeFilters = filters;
    emit(HomePropertiesLoading());
    try {
      final page = await _repository.searchProperties(filters: filters);
      if (!isClosed && requestId == _requestId) {
        emit(HomePropertiesLoaded(page));
      }
    } on AppException catch (exception) {
      if (!isClosed && requestId == _requestId) {
        emit(HomePropertiesFailure(exception.message));
      }
    } catch (_) {
      if (!isClosed && requestId == _requestId) {
        emit(HomePropertiesFailure('Unable to load properties.'));
      }
    } finally {
      if (requestId == _requestId) _loadingFirstPage = false;
    }
  }
}
