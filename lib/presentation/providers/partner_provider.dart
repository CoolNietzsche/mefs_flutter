package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../../core/errors/exceptions.dart';
import '../../data/models/partner_model.dart';
import '../../domain/entities/partner.dart';
import '../../services/odoo_service.dart';

/// Provider for managing partner data
class PartnerProvider extends ChangeNotifier {
  final OdooService _odooService;

  PartnerProvider(this._odooService);

  // State variables
  List<Partner> _partners = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentOffset = 0;
  int _totalCount = 0;
  bool _hasMoreData = true;
  String _searchQuery = '';
  Partner? _selectedPartner;

  // Getters
  List<Partner> get partners => _partners;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  int get totalCount => _totalCount;
  bool get hasMoreData => _hasMoreData;
  String get searchQuery => _searchQuery;
  Partner? get selectedPartner => _selectedPartner;

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Set loading more state
  void _setLoadingMore(bool value) {
    _isLoadingMore = value;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Select a partner
  void selectPartner(Partner? partner) {
    _selectedPartner = partner;
    notifyListeners();
  }

  /// Build search domain based on query
  List<dynamic> _buildDomain() {
    final domain = <dynamic>[];

    // Only active partners
    domain.add(['active', '=', true]);

    // Add search filter if query exists
    if (_searchQuery.isNotEmpty) {
      final searchDomain = |
        '|',
        '|',
        ['name', 'ilike', _searchQuery],
        ['email', 'ilike', _searchQuery],
        ['phone', 'ilike', _searchQuery],
      ];
      domain.addAll(searchDomain);
    }

    return domain;
  }

  /// Fetch partners from Odoo
  Future<void> fetchPartners({
    bool refresh = false,
    int limit = AppConstants.defaultPageSize,
  }) async {
    if (_isLoading) return;

    if (refresh) {
      _currentOffset = 0;
      _partners = [];
      _hasMoreData = true;
    }

    _setLoading(true);
    _setError(null);

    try {
      // Get total count first
      _totalCount = await _odooService.count(
        model: ApiEndpoints.modelResPartner,
        domain: _buildDomain(),
      );

      // Fetch partners
      final results = await _odooService.searchRead(
        model: ApiEndpoints.modelResPartner,
        domain: _buildDomain(),
        fields: [
          'id',
          'name',
          'email',
          'phone',
          'mobile',
          'website',
          'street',
          'street2',
          'city',
          'zip',
          'state_id',
          'country_id',
          'parent_id',
          'function',
          'is_company',
          'customer_rank',
          'supplier_rank',
          'active',
          'create_date',
          'write_date',
        ],
        offset: _currentOffset,
        limit: limit,
        order: 'name ASC',
      );

      // Parse results
      final newPartners = results
          .map((data) => PartnerModel.fromJson(data as Map<String, dynamic>))
          .toList();

      if (refresh) {
        _partners = newPartners;
      } else {
        _partners.addAll(newPartners);
      }

      // Update pagination state
      _currentOffset += newPartners.length;
      _hasMoreData = _currentOffset < _totalCount;

      debugPrint('PartnerProvider: Fetched ${newPartners.length} partners, total: ${_partners.length}');

      _setLoading(false);
    } on SessionExpiredException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } on NetworkException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } on ServerException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
    }
  }

  /// Load more partners (pagination)
  Future<void> loadMorePartners({
    int limit = AppConstants.defaultPageSize,
  }) async {
    if (_isLoading || _isLoadingMore || !_hasMoreData) return;

    _setLoadingMore(true);

    try {
      final results = await _odooService.searchRead(
        model: ApiEndpoints.modelResPartner,
        domain: _buildDomain(),
        fields: [
          'id',
          'name',
          'email',
          'phone',
          'mobile',
          'website',
          'street',
          'street2',
          'city',
          'zip',
          'state_id',
          'country_id',
          'parent_id',
          'function',
          'is_company',
          'customer_rank',
          'supplier_rank',
          'active',
          'create_date',
          'write_date',
        ],
        offset: _currentOffset,
        limit: limit,
        order: 'name ASC',
      );

      final newPartners = results
          .map((data) => PartnerModel.fromJson(data as Map<String, dynamic>))
          .toList();

      _partners.addAll(newPartners);
      _currentOffset += newPartners.length;
      _hasMoreData = _currentOffset < _totalCount;

      debugPrint('PartnerProvider: Loaded ${newPartners.length} more partners');

      _setLoadingMore(false);
    } catch (e) {
      debugPrint('PartnerProvider: Load more error: $e');
      _setLoadingMore(false);
    }
  }

  /// Search partners with query
  Future<void> searchPartners(String query) async {
    _searchQuery = query;
    await fetchPartners(refresh: true);
  }

  /// Clear search
  Future<void> clearSearch() async {
    _searchQuery = '';
    await fetchPartners(refresh: true);
  }

  /// Get partner by ID
  Future<Partner?> getPartnerById(int id) async {
    try {
      // Check if already loaded
      final existingPartner = _partners.where((p) => p.id == id).firstOrNull;
      if (existingPartner != null) {
        return existingPartner;
      }

      // Fetch from server
      final results = await _odooService.read(
        model: ApiEndpoints.modelResPartner,
        ids: [id],
        fields: [
          'id',
          'name',
          'email',
          'phone',
          'mobile',
          'website',
          'street',
          'street2',
          'city',
          'zip',
          'state_id',
          'country_id',
          'parent_id',
          'function',
          'is_company',
          'customer_rank',
          'supplier_rank',
          'active',
          'create_date',
          'write_date',
        ],
      );

      if (results.isNotEmpty) {
        return PartnerModel.fromJson(results.first as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      debugPrint('PartnerProvider: Get partner by ID error: $e');
      return null;
    }
  }

  /// Refresh partner data
  Future<void> refreshPartner(int id) async {
    try {
      final updatedPartner = await getPartnerById(id);
      if (updatedPartner != null) {
        final index = _partners.indexWhere((p) => p.id == id);
        if (index >= 0) {
          _partners[index] = updatedPartner;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('PartnerProvider: Refresh partner error: $e');
    }
  }

  /// Create new partner
  Future<Partner?> createPartner({
    required String name,
    String? email,
    String? phone,
    String? mobile,
    String? street,
    String? city,
    String? zip,
    bool isCompany = false,
  }) async {
    _setLoading(true);

    try {
      final values = {
        'name': name,
        'email': email,
        'phone': phone,
        'mobile': mobile,
        'street': street,
        'city': city,
        'zip': zip,
        'is_company': isCompany,
      };

      // Remove null values
      values.removeWhere((key, value) => value == null);

      final result = await _odooService.callKw(
        model: ApiEndpoints.modelResPartner,
        method: 'create',
        args: [values],
      );

      if (result is int) {
        // Fetch the created partner
        final newPartner = await getPartnerById(result);
        if (newPartner != null) {
          _partners.insert(0, newPartner);
          _totalCount++;
          notifyListeners();
        }
        _setLoading(false);
        return newPartner;
      }

      _setLoading(false);
      return null;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return null;
    }
  }

  /// Update partner
  Future<bool> updatePartner(
    int id, {
    String? name,
    String? email,
    String? phone,
    String? mobile,
    String? street,
    String? city,
    String? zip,
  }) async {
    _setLoading(true);

    try {
      final values = <String, dynamic>{};
      if (name != null) values['name'] = name;
      if (email != null) values['email'] = email;
      if (phone != null) values['phone'] = phone;
      if (mobile != null) values['mobile'] = mobile;
      if (street != null) values['street'] = street;
      if (city != null) values['city'] = city;
      if (zip != null) values['zip'] = zip;

      if (values.isEmpty) {
        _setLoading(false);
        return true;
      }

      await _odooService.callKw(
        model: ApiEndpoints.modelResPartner,
        method: 'write',
        args: [
          [id],
          values,
        ],
      );

      // Refresh the partner data
      await refreshPartner(id);

      _setLoading(false);
      return true;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return false;
    }
  }

  /// Delete partner
  Future<bool> deletePartner(int id) async {
    _setLoading(true);

    try {
      await _odooService.callKw(
        model: ApiEndpoints.modelResPartner,
        method: 'unlink',
        args: [[id]],
      );

      // Remove from local list
      _partners.removeWhere((p) => p.id == id);
      _totalCount--;

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      _setError(exception.message);
      _setLoading(false);
      return false;
    }
  }

  /// Clear all data
  void clearData() {
    _partners = [];
    _currentOffset = 0;
    _totalCount = 0;
    _hasMoreData = true;
    _searchQuery = '';
    _selectedPartner = null;
    _errorMessage = null;
    notifyListeners();
  }
}
