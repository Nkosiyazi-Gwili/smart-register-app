import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:smart_register/models/company.dart';
import 'package:smart_register/services/company_service.dart';
import 'package:smart_register/services/api_service.dart';

class CompanyProvider with ChangeNotifier {
  Company? _company;
  List<Company> _companies = []; // Added for multiple companies
  bool _isLoading = false;
  String? _error;

  Company? get company => _company;
  List<Company> get companies => _companies; // Getter for companies list
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load company data (for current company)
  Future<void> loadCompany() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 CompanyProvider: Loading company data...');
      final companyService = CompanyService();
      final response = await companyService.getCompany();
      
      if (response['success'] == true && response['company'] != null) {
        _company = Company.fromJson(response['company']);
        print('✅ CompanyProvider: Company data loaded successfully');
        _error = null;
      } else {
        throw Exception(response['message'] ?? 'Failed to load company data');
      }
    } catch (e) {
      _error = 'Failed to load company: ${e.toString()}';
      print('❌ CompanyProvider: Error loading company: $e');
      
      // Fallback to mock data for development
      _company = _getMockCompany();
      print('🔄 CompanyProvider: Using mock company data as fallback');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all companies (for admin/multi-company scenarios)
  Future<void> loadCompanies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 CompanyProvider: Loading all companies...');
      final response = await ApiService().get('/companies'); // Fixed API endpoint
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];
        _companies = data.map((json) => Company.fromJson(json)).toList();
        print('✅ CompanyProvider: Loaded ${_companies.length} companies');
        _error = null;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to load companies');
      }
    } catch (e) {
      _error = 'Failed to load companies: ${e.toString()}';
      print('❌ CompanyProvider: Error loading companies: $e');
      
      // Fallback to mock data for development
      _companies = [_getMockCompany()];
      print('🔄 CompanyProvider: Using mock companies data as fallback');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new company
  Future<bool> createCompany(Company company) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 CompanyProvider: Creating new company...');
      final companyService = CompanyService();
      final response = await companyService.createCompany(company.toJson());
      
      if (response['success'] == true && response['company'] != null) {
        final newCompany = Company.fromJson(response['company']);
        _companies.add(newCompany);
        print('✅ CompanyProvider: Company created successfully');
        _error = null;
        notifyListeners();
        return true;
      } else {
        throw Exception(response['message'] ?? 'Failed to create company');
      }
    } catch (e) {
      _error = 'Failed to create company: ${e.toString()}';
      print('❌ CompanyProvider: Error creating company: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // Update company
  Future<bool> updateCompany(Company updatedCompany) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 CompanyProvider: Updating company...');
      final companyService = CompanyService();
      final response = await companyService.updateCompany(updatedCompany.toJson());
      
      if (response['success'] == true && response['company'] != null) {
        _company = Company.fromJson(response['company']);
        
        // Also update in companies list if it exists there
        final index = _companies.indexWhere((comp) => comp.id == updatedCompany.id);
        if (index != -1) {
          _companies[index] = Company.fromJson(response['company']);
        }
        
        print('✅ CompanyProvider: Company updated successfully');
        _error = null;
        notifyListeners();
        return true;
      } else {
        throw Exception(response['message'] ?? 'Failed to update company');
      }
    } catch (e) {
      _error = 'Failed to update company: ${e.toString()}';
      print('❌ CompanyProvider: Error updating company: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // Delete company
  Future<bool> deleteCompany(String companyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 CompanyProvider: Deleting company...');
      final response = await ApiService().delete('/companies/$companyId');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        _companies.removeWhere((comp) => comp.id == companyId);
        
        // If deleting current company, clear it
        if (_company?.id == companyId) {
          _company = null;
        }
        
        print('✅ CompanyProvider: Company deleted successfully');
        _error = null;
        notifyListeners();
        return true;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to delete company');
      }
    } catch (e) {
      _error = 'Failed to delete company: ${e.toString()}';
      print('❌ CompanyProvider: Error deleting company: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // Get company by ID
  Company? getCompanyById(String id) {
    try {
      return _companies.firstWhere((comp) => comp.id == id);
    } catch (e) {
      return null;
    }
  }

  // Set current company
  void setCurrentCompany(Company company) {
    _company = company;
    notifyListeners();
  }

  // Validate location within company radius
  bool isWithinCompanyRadius(double userLat, double userLng) {
    if (_company == null) return false;
    return _calculateDistance(
      userLat,
      userLng,
      _company!.latitude,
      _company!.longitude,
    ) <= _company!.radius;
  }

  // Validate location within specific company radius
  bool isWithinSpecificCompanyRadius(double userLat, double userLng, Company company) {
    return _calculateDistance(
      userLat,
      userLng,
      company.latitude,
      company.longitude,
    ) <= company.radius;
  }

  // Calculate distance between two coordinates in meters
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000; // meters

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Mock data for development
  Company _getMockCompany() {
    return Company(
      id: '1',
      name: 'Tech Corporation',
      address: '123 Business District, City, State 10001',
      latitude: 40.7128,
      longitude: -74.0060,
      radius: 100.0,
      contactEmail: 'contact@techcorp.com',
      contactPhone: '+1 (555) 123-4567',
      workingHours: const WorkingHours(start: '09:00', end: '17:00'),
      settings: const CompanySettings(
        requireSelfie: true,
        requireLocation: true,
        autoApproveAttendance: false,
      ),
      status: 'active',
      createdAt: DateTime(2023, 1, 1),
      updatedAt: DateTime.now(),
    );
  }

  // Get companies by status
  List<Company> getCompaniesByStatus(String status) {
    return _companies.where((company) => company.status == status).toList();
  }

  // Get active companies
  List<Company> get activeCompanies {
    return _companies.where((company) => company.isActive).toList();
  }

  // Get inactive companies
  List<Company> get inactiveCompanies {
    return _companies.where((company) => company.isInactive).toList();
  }
}