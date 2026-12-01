// lib\lesson_2_2.dart

// Tasks:
// 1. Build Navigation list based on login state (Collection if, else, ..., ...?):
//   - Write a function:
//     List<String> buildMenu({
//       required bool isLoggedIn,
//       bool isAdmin = false,
//       List<String>? pinnedShortcuts,
//     })
//   - Return a single List<String> literal directly (do not use .add() or .addAll()):
//     * Always have 'Home' at the beginning.
//     * Spread pinnedShortcuts right after using ...? (null-safe).
//     * If isAdmin is true, use if (isAdmin) ...[...] to insert 2 items at once:
//       'User Management' and 'System Settings'.
//     * At the end of the list, use: if (isLoggedIn) 'Logout' else 'Login'.
//   - In run(), test with 2 cases:
//     * Guest (isLoggedIn: false, pinnedShortcuts: null)
//     * Admin (isLoggedIn: true, isAdmin: true, pinnedShortcuts: ['Quick Reports', 'Meeting Schedule'])
//
// 2. Build dynamic HTTP Headers with Collection if + ...? on Map:
//   - Write a function:
//     Map<String, String> buildHeaders({String? token, Map<String, String>? extra})
//     that returns a Map literal directly containing 'Accept': 'application/json',
//     only adds 'Authorization': 'Bearer $token' when token != null && token.isNotEmpty,
//     and spreads ...?extra at the end.
//   - Call and test it twice (with token and without token), then print the results.
//
// 3. Collection for + if and .expand() / .any() / .every():
//   - Given the engineering teams data:
//     final teams = [
//       {'name': 'Mobile', 'members': ['An', 'Binh'], 'active': true},
//       {'name': 'Backend', 'members': ['Cuong', 'Dung', 'An'], 'active': true},
//       {'name': 'Legacy', 'members': ['Hung'], 'active': false},
//     ];
//   - Use Collection for combined with if to create a List<String> containing
//     active team names (active == true) formatted as 'Team: <name>'.
//   - Use .expand() + .toSet() to collect a Set<String> of all unique members
//     from active teams (cast (team['members'] as List<String>) if needed).
//   - Use .any() and .every() to check:
//     * "Is there at least 1 inactive team?"
//     * "Are all teams currently active?"

void run() {
  //
  print(buildMenu(isLoggedIn: false, pinnedShortcuts: null));
  print(
    buildMenu(
      isLoggedIn: true,
      isAdmin: true,
      pinnedShortcuts: ['Báo cáo nhanh', 'Lịch họp'],
    ),
  );
  //
  print(buildHeaders(token: 'abcdxyz'));
  print(buildHeaders(extra: {'Accept-Language': '*'}));

  final teams = [
    {
      'name': 'Mobile',
      'members': ['An', 'Bình'],
      'active': true,
    },
    {
      'name': 'Backend',
      'members': ['Cường', 'Dũng', 'An'],
      'active': true,
    },
    {
      'name': 'Legacy',
      'members': ['Hùng'],
      'active': false,
    },
  ];

  //
  final activeTeams = <String>[
    for (final team in teams)
      if (team['active'] == true) 'Team: ${team['name']}',
  ];

  final Set<String> allMembers = teams
      .where((team) => team['active'] == true)
      .expand((team) => (team['members'] as List<String>))
      .toSet();

  final hasOneInactive = teams.any((team) => team['active'] == false);
  final isAllActive = teams.every((team) => team['active'] == true);

  print(activeTeams);
  print(allMembers);
  if (hasOneInactive) print('Có ít nhất 1 team không hoạt động');
  if (isAllActive) print('Tất cả các team đều đang hoạt động');
}

List<String> buildMenu({
  required bool isLoggedIn,
  bool isAdmin = false,
  List<String>? pinnedShortcuts,
}) {
  return [
    'Trang chủ',
    ...?pinnedShortcuts,
    if (isAdmin) ...['Quản trị người dùng', 'Cấu hình hệ thống'],
    if (isLoggedIn) 'Đăng xuất' else 'Đăng nhập',
  ];
}

Map<String, String> buildHeaders({String? token, Map<String, String>? extra}) {
  final String? authHeader = token != null && token.isNotEmpty
      ? 'Bearer $token'
      : null;

  return {
    'Accept': 'application/json',
    // if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    'Authorization': ?authHeader, // Tự bỏ qua key này nếu authHeader == null
    ...?extra,
  };
}
