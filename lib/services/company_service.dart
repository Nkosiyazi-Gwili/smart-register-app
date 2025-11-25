import 'dart:convert';
import 'package:smart_register/services/api_service.dart';

class CompanyService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getCompany() async {
    try {
      final response = await _apiService.get('/company');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception('Failed to load company: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error loading company: $e');
    }
  }

  Future<Map<String, dynamic>> updateCompany(Map<String, dynamic> companyData) async {
    try {
      final response = await _apiService.put('/company', companyData);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception('Failed to update company: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error updating company: $e');
    }
  }

  Future<Map<String, dynamic>> createCompany(Map<String, dynamic> companyData) async {
    try {
      final response = await _apiService.post('/company', companyData);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 201) {
        return responseData;
      } else {
        throw Exception('Failed to create company: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error creating company: $e');
    }
  }
}