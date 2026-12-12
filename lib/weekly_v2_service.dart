import 'weekly_api.dart';

class WeeklyV2Service {
  final WeeklyApi api;
  WeeklyV2Service({WeeklyApi? api}) : api = api ?? WeeklyApi();

  Future<Map<String, dynamic>> myGroups({String? after}) =>
      api.submitV2('', '', {'type': 'myGroups', 'after': after});
  Future<Map<String, dynamic>> directory({String? after}) =>
      api.submitV2('', '', {'type': 'directory', 'after': after});
  Future<Map<String, dynamic>> myTasks({String? after}) =>
      api.submitV2('', '', {'type': 'myTasks', 'after': after});
  Future<Map<String, dynamic>> group(String id, {bool admin = false}) =>
      api.submitV2(id, '', {'type': admin ? 'adminRead' : 'read'});
}
