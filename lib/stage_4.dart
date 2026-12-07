// lib\stage_4.dart

// Tasks:
//
// Stage 4 Capstone: 3-Layer Flutter-style Architecture (Model/Parser -> Repository -> Controller -> Renderer)
//
// 1. Core Types (typedef, enum, Result, UiState):
//   - typedef PageInfo = ({int page, int totalPages});
//   - typedef ApiError = ({ApiErrorType type, String detail});
//   - Enhanced enum ApiErrorType: 4 values with `final String title;` and `final bool canRetry;` (const constructor):
//     * network (canRetry: true)
//     * unauthorized (canRetry: false)
//     * notFound (canRetry: false)
//     * invalidPayload (canRetry: true)
//   - Reuse `sealed class Result<T, E>` with `Ok<T, E>` and `Err<T, E>`.
//   - Generic `sealed class UiState<T extends Object>` (non-nullable T bound) with 4 `final class` subclasses in the same file:
//     * `UiIdle<T extends Object>`: nothing loaded yet.
//     * `UiLoading<T extends Object>`: holds `final T? previousData;` (simulates pull-to-refresh).
//     * `UiSuccess<T extends Object>`: holds `final T data;` and `final PageInfo pagination;`.
//     * `UiFailure<T extends Object>`: holds `final ApiErrorType errorType;` and `final String message;`.
//
// 2. Article Model & JSON Validation with if-case:
//   - Class `Article` with 3 final fields: `id` (int), `title` (String), `views` (int) and a const constructor.
//   - `static Result<Article, ApiError> fromJson(Map<String, Object?> json)`:
//     * Use `if (json case { ... } when ...)` to check `id` is int (> 0), `title` is String (.trim().isNotEmpty),
//       and `views` is int (>= 0).
//     * Valid -> return `Ok(Article(...))`;
//       Invalid -> return `Err((type: .invalidPayload, detail: 'Invalid article format: $json'))`.
//
// 3. Simulated Repository Layer (ArticleRepository):
//   - `typedef ArticlePage = ({List<Article> items, PageInfo pagination});`
//   - `class ArticleRepository` with:
//     `Result<ArticlePage, ApiError> fetchArticles({required int page, required String? authToken, bool isOffline = false, bool corruptData = false})`
//   - Handle error scenarios sequentially using Dot Shorthands:
//     1) If `isOffline` -> return `Err` with `.network`.
//     2) If `authToken == null || authToken.trim().isEmpty` -> return `Err` with `.unauthorized`.
//     3) If `page < 1 || page > 2` -> return `Err` with `.notFound`.
//     4) Build sample JSON list (page 1 has 2 articles, page 2 has 1 article; if `corruptData == true`,
//        inject 1 invalid item like `{'id': -1, 'title': ''}`). Loop through JSON, call `Article.fromJson(raw)`:
//        if any `Err(:final error)` occurs, return `Err(error)` early;
//        otherwise return `Ok((items: articles, pagination: (page: page, totalPages: 2)))`.
//
// 4. State Controller (ArticleController) & Renderer (renderScreen):
//   - `ArticleController`:
//     * Holds `final ArticleRepository _repo;` and private `UiState<List<Article>> _state = const UiIdle();`
//       (with public `state` getter).
//     * Internal `void _emit(UiState<List<Article>> nextState)`: updates `_state = nextState` and immediately
//       prints `renderScreen(_state)` to console (simulating BLoC `emit()` triggering UI rebuilds).
//     * `void loadPage({required int page, required String? authToken, bool isOffline = false, bool corruptData = false})`:
//       1) If current `_state` is `UiSuccess(:final data)`, keep it as `previousData`; otherwise `null`.
//       2) Call `_emit(UiLoading(previousData: previousData))`.
//       3) Call `_repo.fetchArticles(...)`, switch on `Result` to `_emit(UiSuccess(...))` or `_emit(UiFailure(...))`.
//     * `void reset()` calls `_emit(const UiIdle())`.
//   - `String renderScreen(UiState<List<Article>> state)` (Exhaustive switch expression, NO `_` fallback):
//     * `UiIdle()` -> empty screen message.
//     * `UiLoading(previousData: null)` -> `'[Loading] Loading data for the first time...'`.
//     * `UiLoading(previousData: final List<Article> cached)` -> `'[Refreshing] Refreshing... (Showing ${cached.length} cached articles)'`.
//     * `UiSuccess(data: [], :final pagination)` -> empty page message.
//     * `UiSuccess(:final data, pagination: (:final page, :final totalPages)) when page == totalPages` -> print articles + `'(Reached last page $page/$totalPages)'`.
//     * `UiSuccess(:final data, pagination: (:final page, :final totalPages))` -> print articles + `'(Page $page/$totalPages - More pages available)'`.
//     * `UiFailure(errorType: .unauthorized, :final message)` -> `'[Re-login required] $message'`.
//     * `UiFailure(:final errorType, :final message) when errorType.canRetry` -> `'[${errorType.title}] $message -> [Button: Retry]'`.
//     * `UiFailure(:final errorType, :final message)` -> `'[${errorType.title}] $message'`.
//
// 5. Verification Scenario in run():
//   Instantiate `ArticleController(ArticleRepository())` and run 6 steps sequentially to observe state transitions:
//   1. Print initial state (`UiIdle`).
//   2. Call `loadPage(page: 1, authToken: 'valid_token')` -> Loading (initial) -> Success (Page 1/2).
//   3. Call `loadPage(page: 2, authToken: 'valid_token')` -> Refreshing (2 cached items) -> Success (Last page 2/2).
//   4. Call `loadPage(page: 1, authToken: 'valid_token', isOffline: true)` -> network error with Retry button.
//   5. Call `loadPage(page: 1, authToken: null)` -> `.unauthorized` error requiring re-login.
//   6. Call `loadPage(page: 1, authToken: 'valid_token', corruptData: true)` -> `.invalidPayload` error caught by `if-case`.

void run() {
  final controller = ArticleController(ArticleRepository());
  print('');
  print(renderScreen(controller.state));
  print('');
  controller.loadPage(page: 1, authToken: 'valid_token');
  print('');
  controller.loadPage(page: 2, authToken: 'valid_token');
  print('');
  controller.loadPage(page: 1, authToken: 'valid_token', isOffline: true);
  print('');
  controller.loadPage(page: 1, authToken: null);
  print('');
  controller.loadPage(page: 1, authToken: 'valid_token', corruptData: true);
}

typedef PageInfo = ({int page, int totalPages});
typedef ApiError = ({ApiErrorType type, String detail});

enum ApiErrorType {
  network('Lỗi kết nối mạng', canRetry: true),
  unauthorized('Không có quyền truy cập', canRetry: false),
  notFound('Không tìm thấy dữ liệu', canRetry: false),
  invalidPayload('Dữ liệu không hợp lệ', canRetry: true);

  final String title;
  final bool canRetry;

  const ApiErrorType(this.title, {required this.canRetry});
}

sealed class Result<T, E> {
  const Result();

  T getOrElse(T Function(E error) onError) => switch (this) {
    Ok(:final value) => value,
    Err(:final error) => onError(error),
  };

  Result<R, E> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final error) => Err(error),
  };
}

final class Ok<T, E> extends Result<T, E> {
  final T value;

  const Ok(this.value);
}

final class Err<T, E> extends Result<T, E> {
  final E error;

  const Err(this.error);
}

sealed class UiState<T extends Object> {
  const UiState();
}

final class UiIdle<T extends Object> extends UiState<T> {
  const UiIdle();
}

final class UiLoading<T extends Object> extends UiState<T> {
  final T? previousData;

  const UiLoading({required this.previousData});
}

final class UiSuccess<T extends Object> extends UiState<T> {
  final T data;
  final PageInfo pagination;

  const UiSuccess({required this.data, required this.pagination});
}

final class UiFailure<T extends Object> extends UiState<T> {
  final ApiErrorType errorType;
  final String message;

  const UiFailure({required this.errorType, required this.message});
}

// Model

class Article {
  final int id;
  final String title;
  final int views;

  const Article({required this.id, required this.title, required this.views});

  static Result<Article, ApiError> fromJson(Map<String, Object?> json) {
    if (json case {'id': int id, 'title': String title, 'views': int views}
        when id > 0 && title.trim().isNotEmpty && views >= 0) {
      return Ok(Article(id: id, title: title, views: views));
    } else {
      return Err((
        type: .invalidPayload,
        detail: 'Dữ liệu bài viết sai định dạng: $json',
      ));
    }
  }

  @override
  String toString() {
    return 'ID: $id - Title: $title - Views: $views';
  }
}

// Repository

typedef ArticlePage = ({List<Article> items, PageInfo pagination});

class ArticleRepository {
  Result<ArticlePage, ApiError> fetchArticles({
    required int page,
    required String? authToken,
    bool isOffline = false,
    bool corruptData = false,
  }) {
    if (isOffline) {
      return Err((type: .network, detail: 'Kết nối thất bại'));
    } else if (authToken == null || authToken.trim().isEmpty) {
      return Err((type: .unauthorized, detail: 'Chưa đăng nhập'));
    } else {
      final pagesData = <int, List<Map<String, Object>>>{
        1: [
          {'id': 1, 'title': 'Getting Started with Dart', 'views': 120},
          {'id': 2, 'title': 'Understanding Flutter Widgets', 'views': 85},
        ],
        2: [
          {'id': 3, 'title': 'State Management in Flutter', 'views': 200},
        ],
      };
      // Tra trực tiếp trang cần lấy - vừa thay luôn cho check `page < 1 || page > 2`, vừa bỏ được `!`
      final rawList = pagesData[page];
      if (rawList == null) {
        return const Err((type: .notFound, detail: 'Không tìm thấy trang'));
      }

      if (corruptData) {
        rawList.add({'id': -1, 'title': ''});
      }

      final articles = <Article>[];
      for (final item in rawList) {
        switch (Article.fromJson(item)) {
          case Ok(:final value):
            articles.add(value);
          case Err(:final error):
            return Err(error);
        }
      }

      return Ok((
        items: articles,
        pagination: (page: page, totalPages: pagesData.length),
      ));
    }
  }
}

// Controller

class ArticleController {
  final ArticleRepository _repo;
  UiState<List<Article>> _state = const UiIdle();

  ArticleController(this._repo);

  UiState<List<Article>> get state => _state;

  void _emit(UiState<List<Article>> nextState) {
    _state = nextState;
    print(renderScreen(_state));
  }

  void loadPage({
    required int page,
    required String? authToken,
    bool isOffline = false,
    bool corruptData = false,
  }) {
    final previousData = switch (_state) {
      UiSuccess(:final data) => data,
      _ => null,
    };

    _emit(UiLoading(previousData: previousData));

    switch (_repo.fetchArticles(
      page: page,
      authToken: authToken,
      isOffline: isOffline,
      corruptData: corruptData,
    )) {
      case Ok(:final value):
        _emit(UiSuccess(data: value.items, pagination: value.pagination));
      case Err(:final error):
        _emit(UiFailure(errorType: error.type, message: error.detail));
    }
  }

  void reset() {
    _emit(const UiIdle());
  }
}

String _articleListString(List<Article> items, String? addon) {
  final buffer = StringBuffer();
  for (final item in items) {
    buffer.write('\n$item');
  }
  if (addon != null) {
    buffer.write('\n$addon');
  }
  return buffer.toString();
}

String renderScreen(UiState<List<Article>> state) {
  return switch (state) {
    UiIdle() => '[Idle] Màn hình trống',

    UiLoading(previousData: null) => '[Loading] Đang tải dữ liệu lần đầu...',
    UiLoading(previousData: final List<Article> cached) =>
      '[Refreshing] Đang làm mới... (Hiển thị tạm ${cached.length} bài viết cũ)',

    UiSuccess(data: []) => '[Success] Trang trống',
    UiSuccess(:final data, pagination: (:final page, :final totalPages))
        when page == totalPages =>
      _articleListString(data, '(Đã tới trang cuối $page/$totalPages)'),
    UiSuccess(:final data, pagination: (:final page, :final totalPages)) =>
      _articleListString(
        data,
        '(Trang $page/$totalPages - Còn trang tiếp theo)',
      ),

    UiFailure(errorType: .unauthorized, :final message) =>
      '[Yêu cầu đăng nhập lại] $message',
    UiFailure(:final errorType, :final message) when errorType.canRetry =>
      '[${errorType.title}] $message -> [Nút: Thử lại]',
    UiFailure(:final errorType, :final message) =>
      '[${errorType.title}] $message',
  };
}
