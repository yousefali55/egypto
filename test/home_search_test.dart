import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/home/data/repository/home_properties_repo.dart';
import 'package:egypto/features/home/presentation/cubit/home_properties_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'failed searches retain filters for retry and reset to no parameters',
    () async {
      final repository = _HomePropertiesRepo();
      final cubit = HomePropertiesCubit(repository);
      final filters = SearchPropertiesFilters(
        city: 'Port Said',
        guests: 4,
        checkIn: DateTime(2026, 11, 10),
        checkOut: DateTime(2026, 11, 15),
      );
      repository.error = StateError('Temporary failure');

      await cubit.search(filters);

      expect(cubit.state, isA<HomePropertiesFailure>());
      expect(cubit.currentFilters, filters);
      expect(repository.requests, [(filters, 1, 20)]);

      repository.error = null;
      await cubit.load();
      expect(repository.requests.last, (filters, 1, 20));
      expect(cubit.state, isA<HomePropertiesLoaded>());

      await cubit.search(const SearchPropertiesFilters());
      expect(repository.requests.last.$1.toQueryParameters(), isEmpty);
      expect(cubit.currentFilters.toQueryParameters(), isEmpty);

      await cubit.close();
    },
  );

  test('empty API results stay empty in the loaded state', () async {
    final repository = _HomePropertiesRepo();
    final cubit = HomePropertiesCubit(repository);

    await cubit.load();

    final state = cubit.state as HomePropertiesLoaded;
    expect(state.page.items, isEmpty);

    await cubit.close();
  });

  test('search pagination appends later pages and retries failures', () async {
    final filters = const SearchPropertiesFilters(city: 'Cairo');
    final repository = _HomePropertiesRepo()
      ..pages = {
        1: _page(
          items: [_property('property-1')],
          pageNumber: 1,
          hasNextPage: true,
        ),
        2: _page(
          items: [_property('property-1'), _property('property-2')],
          pageNumber: 2,
          hasNextPage: false,
        ),
      }
      ..failNextPage = true;
    final cubit = HomePropertiesCubit(repository);

    await cubit.search(filters);
    await cubit.loadNextPage();

    var state = cubit.state as HomePropertiesLoaded;
    expect(state.page.items, hasLength(1));
    expect(state.loadMoreFailed, isTrue);

    repository.failNextPage = false;
    await cubit.loadNextPage();

    state = cubit.state as HomePropertiesLoaded;
    expect(repository.requests, [
      (filters, 1, 20),
      (filters, 2, 20),
      (filters, 2, 20),
    ]);
    expect(state.page.items.map((property) => property.id), [
      'property-1',
      'property-2',
    ]);
    expect(state.page.pageNumber, 2);
    expect(state.page.hasNextPage, isFalse);
    expect(state.loadMoreFailed, isFalse);

    await cubit.close();
  });
}

class _HomePropertiesRepo extends HomePropertiesRepo {
  _HomePropertiesRepo() : super(ApiService(Dio()));

  final List<(SearchPropertiesFilters, int, int)> requests = [];
  Object? error;
  bool failNextPage = false;
  Map<int, SearchPropertiesPage> pages = {};

  @override
  Future<SearchPropertiesPage> searchProperties({
    SearchPropertiesFilters filters = const SearchPropertiesFilters(),
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    requests.add((filters, pageNumber, pageSize));
    final failure = error;
    if (failure != null) throw failure;
    if (pageNumber == 2 && failNextPage) {
      throw StateError('Temporary page failure');
    }
    return pages[pageNumber] ??
        _page(items: const [], pageNumber: pageNumber, hasNextPage: false);
  }
}

SearchPropertiesPage _page({
  required List<SearchProperty> items,
  required int pageNumber,
  required bool hasNextPage,
}) => SearchPropertiesPage(
  items: items,
  pageNumber: pageNumber,
  totalPages: hasNextPage ? pageNumber + 1 : pageNumber,
  totalCount: items.length,
  hasPreviousPage: pageNumber > 1,
  hasNextPage: hasNextPage,
);

SearchProperty _property(String id) => SearchProperty(
  id: id,
  title: id,
  nightlyPrice: 0,
  city: 'Cairo',
  coverImageUrl: null,
);
