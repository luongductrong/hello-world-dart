// lib\stage_2.dart

// Stage 2 Capstone: Menu Tree Generator & Workspace Stats
//
// Tasks:
// 1. Sample input data (declared inside run()):
//   final modules = [
//     {
//       'title': 'Dashboard',
//       'minRole': 'guest',
//       'enabled': true,
//       'unreadCount': 2,
//       'subItems': ['Overview', 'Notifications'],
//     },
//     {
//       'title': 'Project Management',
//       'minRole': 'member',
//       'enabled': true,
//       'unreadCount': 5,
//       'subItems': ['Task List', 'Kanban Board', 'Notifications'],
//     },
//     {
//       'title': 'Financial Reports',
//       'minRole': 'admin',
//       'enabled': true,
//       'unreadCount': 1,
//       'subItems': ['Revenue', 'Operating Costs'],
//     },
//     {
//       'title': 'Legacy Archive',
//       'minRole': 'member',
//       'enabled': false,
//       'unreadCount': 9,
//       'subItems': ['2024 Data'],
//     },
//   ];
//
// 2. Functions to implement:
//   a) Role check:
//      bool canAccess(String userRole, String minRole)
//      - Define hierarchy: const roleLevels = ['guest', 'member', 'admin'];
//      - Return true if userRole's index >= minRole's index (and both are != -1).
//
//   b) Declarative Sidebar builder:
//      List<String> buildSidebarTree({
//        required String username,
//        required String role,
//        required bool isVerified,
//        required List<Map<String, Object>> modules,
//        List<String>? pinnedShortcuts,
//        String? statusBadge,
//      })
//      - Return a single List<String> literal directly (no .add() or temp lists) in order:
//        * Greeting: '=== $username (${role.toUpperCase()}) ==='
//        * Status badge if statusBadge != null (use null-aware ? or collection if).
//        * If !isVerified, insert '[!] Email not verified'.
//        * If pinnedShortcuts != null && pinnedShortcuts.isNotEmpty, spread items
//          prefixed with '[Pinned] ' using collection for.
//        * Use collection for + if over modules: for each module where enabled == true
//          and canAccess(role, minRole), insert '+ ${mod['title']}' and all indented
//          subItems ('   -> $sub') using the spread operator ...[...].
//        * Last item: if (role == 'guest') '[Login / Register]' else '[Logout]'.
//
//   c) Workspace summary:
//      Map<String, Object> summarizeWorkspace(List<Map<String, Object>> modules)
//      - Use Iterable chaining to return a Map with 5 keys:
//        * 'activeCount': number of modules with enabled == true (.where(...).length).
//        * 'uniqueSubRoutes': Set<String> of unique subItems from active modules
//          (.where(...).expand(...).toSet()).
//        * 'totalActiveUnread': sum of unreadCount for active modules
//          (.where(...).fold<int>(0, ...)).
//        * 'hasDisabledModule': bool indicating if any module is disabled (.any(...)).
//        * 'allActiveHaveSubItems': bool indicating if every active module has at least
//          1 subItem (.where(...).every(...)).
//
// 3. Verification in run():
//   - Print the menu tree (using .join('\n')) for 2 cases:
//     * User 1: username: 'Guest', role: 'guest', isVerified: false, pinnedShortcuts: null, statusBadge: null
//     * User 2: username: 'Minh Anh', role: 'admin', isVerified: true, pinnedShortcuts: ['Quick Create Task', 'Weekly Schedule'], statusBadge: 'Pro Member'
//   - Print the result of summarizeWorkspace(modules).

const roleLevels = ['guest', 'member', 'admin'];

typedef ModuleData = Map<String, Object>;

void run() {
  final modules = [
    {
      'title': 'Bảng điều khiển',
      'minRole': 'guest',
      'enabled': true,
      'unreadCount': 2,
      'subItems': ['Tổng quan', 'Thông báo'],
    },
    {
      'title': 'Quản lý dự án',
      'minRole': 'member',
      'enabled': true,
      'unreadCount': 5,
      'subItems': ['Danh sách Task', 'Bảng Kanban', 'Thông báo'],
    },
    {
      'title': 'Báo cáo tài chính',
      'minRole': 'admin',
      'enabled': true,
      'unreadCount': 1,
      'subItems': ['Doanh thu', 'Chi phí vận hành'],
    },
    {
      'title': 'Kho lưu trữ cũ',
      'minRole': 'member',
      'enabled': false,
      'unreadCount': 9,
      'subItems': ['Dữ liệu 2024'],
    },
  ];

  //
  print('');
  print(
    buildSidebarTree(
      username: 'Khách',
      role: 'guest',
      isVerified: false,
      pinnedShortcuts: null,
      statusBadge: null,
      modules: modules,
    ).join('\n'),
  );
  print('');
  print(
    buildSidebarTree(
      username: 'Minh Anh',
      role: 'admin',
      isVerified: true,
      pinnedShortcuts: ['Tạo nhanh Task', 'Lịch tuần'],
      statusBadge: 'Pro Member',
      modules: modules,
    ).join('\n'),
  );
  //
  print('');
  print(summarizeWorkspace(modules));
}

bool canAccess(String userRole, String minRole) {
  final userRoleIndex = roleLevels.indexOf(userRole);
  final minRoleIndex = roleLevels.indexOf(minRole);

  return userRoleIndex != -1 &&
      minRoleIndex != -1 &&
      userRoleIndex >= minRoleIndex;
}

List<String> buildSidebarTree({
  required String username,
  required String role,
  required bool isVerified,
  required List<ModuleData> modules,
  List<String>? pinnedShortcuts,
  String? statusBadge,
}) {
  return [
    '=== $username (${role.toUpperCase()}) ===',
    if (statusBadge != null) 'Status: $statusBadge',
    if (!isVerified) '[!] Tài khoản chưa xác thực email',
    if (pinnedShortcuts != null)
      for (final shortcut in pinnedShortcuts) '[Ghim] $shortcut',
    for (final mod in modules)
      if (mod['enabled'] == true &&
          canAccess(role, mod['minRole'] as String)) ...[
        '+ ${mod['title']}',
        for (final sub in mod['subItems'] as List<String>) '   -> $sub',
      ],
    if (role == 'guest') '[Đăng nhập / Đăng ký]' else '[Đăng xuất]',
  ];
}

Map<String, Object> summarizeWorkspace(List<ModuleData> modules) {
  final enabledModules = modules
      .where((mod) => mod['enabled'] == true)
      .toList(); // toList ở đây, tránh chạy lại

  return {
    'activeCount': enabledModules.length,
    'uniqueSubRoutes': enabledModules
        .expand((mod) => mod['subItems'] as List<String>)
        .toSet(),
    'totalActiveUnread': enabledModules.fold<int>(
      0,
      (total, mod) => total + (mod['unreadCount'] as int),
    ),
    'hasDisabledModule': modules.any((mod) => mod['enabled'] == false),
    'allActiveHaveSubItems': enabledModules.every(
      (mod) => (mod['subItems'] as List<String>).isNotEmpty,
    ),
  };
}
