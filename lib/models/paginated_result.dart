class PaginatedResult<T> {
  const new({
    required this.items,
    required this.page,
    required this.limit,
    required this.totalItems,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int totalItems;

  int get totalPages => limit > 0 ? (totalItems / limit).ceil() : 0;

  bool get hasMore => page * limit < totalItems;
}
