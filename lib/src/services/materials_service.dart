import 'package:firebase_auth/firebase_auth.dart';

import '../config/api_config.dart';
import '../models.dart';
import 'network_service.dart';

class MaterialsService {
  MaterialsService._internal();
  static final MaterialsService _instance = MaterialsService._internal();
  factory MaterialsService() => _instance;

  final NetworkService _network = NetworkService();

  Future<List<StudyMaterial>> fetchMaterials({
    String? subject,
    String? className,
    String? search,
  }) async {
    final params = <String, String>{};
    if (subject != null && subject != 'All') params['subject'] = subject;
    if (className != null && className != 'All') params['class'] = className;
    if (search != null && search.isNotEmpty) params['q'] = search;

    final data = await _network.getJson(
      ApiConfig.materials,
      queryParams: params.isNotEmpty ? params : null,
    );

    dynamic rawList;
    for (final key in ['items', 'materials', 'data', 'results']) {
      if (data.containsKey(key) && data[key] is List) {
        rawList = data[key];
        break;
      }
    }
    rawList ??= data;

    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(StudyMaterial.fromJson)
          .toList();
    }
    return const <StudyMaterial>[];
  }
}

class GroupsService {
  GroupsService._internal();
  static final GroupsService _instance = GroupsService._internal();
  factory GroupsService() => _instance;

  final NetworkService _network = NetworkService();

  Future<List<StudyGroup>> fetchGroups() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
    final data = await _network.getJson(
      ApiConfig.groups,
      headers: token != null ? {'Authorization': 'Bearer $token'} : null,
    );

    final rawList = data['groups'] ?? data['data'] ?? data;
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(StudyGroup.fromJson)
          .toList();
    }
    return const <StudyGroup>[];
  }

  Future<void> joinGroup(String groupId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Please login first.');
    final token = await user.getIdToken(true);
    await _network.postJson(
      '${ApiConfig.groups}/$groupId/join',
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}

class TestService {
  TestService._internal();
  static final TestService _instance = TestService._internal();
  factory TestService() => _instance;

  final NetworkService _network = NetworkService();

  Future<List<TestPaper>> fetchTestPapers() async {
    final data = await _network.getJson(ApiConfig.testPapers);
    final rawList = data['tests'] ?? data['papers'] ?? data['data'] ?? [];
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(TestPaper.fromJson)
          .toList();
    }
    return const <TestPaper>[];
  }

  Future<List<McqQuestion>> fetchMcqQuestions({String? subject}) async {
    final params = <String, String>{};
    if (subject != null && subject != 'All') params['subject'] = subject;

    final data = await _network.getJson(
      ApiConfig.mcq,
      queryParams: params.isNotEmpty ? params : null,
    );
    final rawList = data['questions'] ?? data['data'] ?? [];
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(McqQuestion.fromJson)
          .toList();
    }
    return const <McqQuestion>[];
  }
}
