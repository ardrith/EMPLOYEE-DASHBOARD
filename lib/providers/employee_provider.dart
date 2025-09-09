import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/database_service.dart';

enum FilterType { all, active, inactive, veteran }

class EmployeeProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Employee> _employees = [];
  List<Employee> _filteredEmployees = [];
  FilterType _currentFilter = FilterType.all;
  String _searchQuery = '';
  bool _isLoading = false;

  List<Employee> get employees => _employees;
  List<Employee> get filteredEmployees => _filteredEmployees;
  FilterType get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  int get totalEmployees => _employees.length;
  int get activeEmployees => _employees.where((e) => e.isActive).length;
  int get inactiveEmployees => _employees.where((e) => !e.isActive).length;
  int get veteranEmployees => _employees.where((e) => e.shouldBeHighlighted).length;

  Future<void> initialize() async {
    await loadEmployees();
  }

  Future<void> loadEmployees() async {
    _setLoading(true);
    try {
      _employees = await _databaseService.getAllEmployees();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading employees: $e');
    } finally {
      _setLoading(false);
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setFilter(FilterType filter) {
    _currentFilter = filter;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredEmployees = _employees.where((employee) {
      final matchesSearch = _searchQuery.isEmpty ||
          employee.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.department.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.position.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.email.toLowerCase().contains(_searchQuery.toLowerCase());

      if (!matchesSearch) return false;

      switch (_currentFilter) {
        case FilterType.active:
          return employee.isActive;
        case FilterType.inactive:
          return !employee.isActive;
        case FilterType.veteran:
          return employee.shouldBeHighlighted;
        case FilterType.all:
        default:
          return true;
      }
    }).toList();

    notifyListeners();
  }

  Future<bool> addEmployee(Employee employee) async {
    _setLoading(true);
    try {
      final id = await _databaseService.insertEmployee(employee);
      if (id > 0) {
        await loadEmployees();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding employee: $e');
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> updateEmployee(Employee employee) async {
    _setLoading(true);
    try {
      final result = await _databaseService.updateEmployee(employee);
      if (result > 0) {
        await loadEmployees();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating employee: $e');
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> deleteEmployee(int id) async {
    _setLoading(true);
    try {
      final result = await _databaseService.deleteEmployee(id);
      if (result > 0) {
        await loadEmployees();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting employee: $e');
    } finally {
      _setLoading(false);
    }
    return false;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  String getFilterDisplayName(FilterType filter) {
    switch (filter) {
      case FilterType.all:
        return 'All';
      case FilterType.active:
        return 'Active';
      case FilterType.inactive:
        return 'Inactive';
      case FilterType.veteran:
        return 'Veteran (5+ years)';
    }
  }
}