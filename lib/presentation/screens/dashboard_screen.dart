import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../../domain/entities/partner.dart';
import '../providers/auth_provider.dart';
import '../providers/partner_provider.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/partner_card.dart';
import 'login_screen.dart';
import 'partner_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    // Fetch partners when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartnerProvider>().fetchPartners();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when near bottom
      context.read<PartnerProvider>().loadMorePartners();
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  void _onPartnerTap(Partner partner) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PartnerDetailScreen(partner: partner),
      ),
    );
  }

  Future<void> _onRefresh() async {
    await context.read<PartnerProvider>().fetchPartners(refresh: true);
  }

  void _onSearch(String query) {
    context.read<PartnerProvider>().searchPartners(query);
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<PartnerProvider>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refresh',
          ),
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer2<AuthProvider, PartnerProvider>(
        builder: (context, authProvider, partnerProvider, child) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading || partnerProvider.isLoading,
            message: 'Loading...',
            child: Column(
              children: [
                // User Info Header
                _buildUserHeader(authProvider),
                
                // Search Bar
                _buildSearchBar(),
                
                // Stats Row
                _buildStatsRow(partnerProvider),
                
                // Partners List
                Expanded(
                  child: _buildPartnersList(partnerProvider),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement add partner
          ErrorHandler.showInfoSnackBar(
            context,
            'Add partner feature coming soon!',
          );
        },
        backgroundColor: AppConstants.accentColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUserHeader(AuthProvider authProvider) {
    final user = authProvider.currentUser;
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // User Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                user?.name.isNotEmpty == true
                    ? user!.name.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(width: AppConstants.spacingM),
            
            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeSmall,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  Text(
                    user?.name ?? 'User',
                    style: const TextStyle(
                      fontSize: AppConstants.fontSizeMedium,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: 'Search partners...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                )
              : null,
          filled: true,
          fillColor: AppConstants.backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingM,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(PartnerProvider partnerProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: AppConstants.spacingS,
      ),
      color: Colors.white,
      child: Row(
        children: [
          _buildStatItem(
            icon: Icons.people_outline,
            label: 'Total',
            value: partnerProvider.totalCount.toString(),
            color: AppConstants.primaryColor,
          ),
          const SizedBox(width: AppConstants.spacingM),
          _buildStatItem(
            icon: Icons.visibility_outline,
            label: 'Showing',
            value: partnerProvider.partners.length.toString(),
            color: AppConstants.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: AppConstants.spacingS),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeSmall,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnersList(PartnerProvider partnerProvider) {
    if (partnerProvider.partners.isEmpty && !partnerProvider.isLoading) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppConstants.primaryColor,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(AppConstants.spacingM),
        itemCount: partnerProvider.partners.length +
            (partnerProvider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= partnerProvider.partners.length) {
            // Loading indicator at bottom
            return const Padding(
              padding: EdgeInsets.all(AppConstants.spacingM),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final partner = partnerProvider.partners[index];
          return PartnerCard(
            partner: partner,
            onTap: () => _onPartnerTap(partner),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: AppConstants.textSecondaryColor.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            'No partners found',
            style: TextStyle(
              fontSize: AppConstants.fontSizeLarge,
              fontWeight: FontWeight.w600,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            _searchController.text.isNotEmpty
                ? 'Try adjusting your search'
                : 'Pull down to refresh',
            style: TextStyle(
              fontSize: AppConstants.fontSizeRegular,
              color: AppConstants.textSecondaryColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          ElevatedButton.icon(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}
