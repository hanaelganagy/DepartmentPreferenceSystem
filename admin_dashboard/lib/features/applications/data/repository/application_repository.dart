import 'package:admin_dashboard/core/networking/api_service.dart';
import 'package:admin_dashboard/features/applications/data/models/application_model.dart';

class ApplicationRepository {
  final ApiService _apiService;

  ApplicationRepository(this._apiService);

  Future<List<ApplicationModel>> getApplications() async {
    final response = await _apiService.get('admin/applications');

    final applications = response as List;

    return applications
        .map(
          (application) => ApplicationModel.fromJson(
            application as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}