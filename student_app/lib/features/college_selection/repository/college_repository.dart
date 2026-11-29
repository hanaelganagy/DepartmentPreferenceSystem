import 'package:student_app/core/networking/apiservice.dart';

import '../models/college_model.dart';

class CollegeRepository {
  final ApiService apiService;

  CollegeRepository(this.apiService);

  Future<List<CollegeModel>> getColleges() async {
    final data = await apiService.get('Colleges');

    return (data as List).map((json) => CollegeModel.fromJson(json)).toList();
  }
}
