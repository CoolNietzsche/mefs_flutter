import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/partner.dart';

class PartnerDetailScreen extends StatelessWidget {
  final Partner partner;

  const PartnerDetailScreen({
    super.key,
    required this.partner,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Partner Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Implement edit
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            _buildHeaderCard(),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Contact Information
            _buildContactCard(),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Address Information
            if (partner.street != null ||
                partner.city != null ||
                partner.countryName != null)
              _buildAddressCard(),
            
            if (partner.street != null ||
                partner.city != null ||
                partner.countryName != null)
              const SizedBox(height: AppConstants.spacingM),
            
            // Additional Information
            _buildAdditionalInfoCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
              child: Text(
                partner.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
            ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Name
            Text(
              partner.name,
              style: const TextStyle(
                fontSize: AppConstants.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Company Name
            if (partner.companyName != null && partner.companyName!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.spacingXS),
                child: Text(
                  partner.companyName!,
                  style: const TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: AppConstants.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            
            // Function/Job Title
            if (partner.function != null && partner.function!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.spacingXS),
                child: Text(
                  partner.function!,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeRegular,
                    color: AppConstants.textSecondaryColor.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Tags
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              alignment: WrapAlignment.center,
              children: [
                if (partner.isCompany)
                  _buildTag(
                    icon: Icons.business,
                    label: 'Company',
                    color: AppConstants.primaryColor,
                  ),
                if (partner.isCustomer)
                  _buildTag(
                    icon: Icons.shopping_cart,
                    label: 'Customer',
                    color: AppConstants.successColor,
                  ),
                if (partner.isSupplier)
                  _buildTag(
                    icon: Icons.local_shipping,
                    label: 'Supplier',
                    color: AppConstants.infoColor,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: AppConstants.spacingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusCircular),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: AppConstants.fontSizeSmall,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.contact_mail,
                  color: AppConstants.primaryColor,
                ),
                SizedBox(width: AppConstants.spacingS),
                Text(
                  'Contact Information',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            
            const Divider(height: AppConstants.spacingL),
            
            // Email
            if (partner.email != null && partner.email!.isNotEmpty)
              _buildContactItem(
                icon: Icons.email_outlined,
                label: 'Email',
                value: partner.email!,
                onTap: () {
                  // TODO: Open email app
                },
              ),
            
            // Phone
            if (partner.phone != null && partner.phone!.isNotEmpty)
              _buildContactItem(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: partner.phone!,
                onTap: () {
                  // TODO: Open dialer
                },
              ),
            
            // Mobile
            if (partner.mobile != null && partner.mobile!.isNotEmpty)
              _buildContactItem(
                icon: Icons.smartphone_outlined,
                label: 'Mobile',
                value: partner.mobile!,
                onTap: () {
                  // TODO: Open dialer
                },
              ),
            
            // Website
            if (partner.website != null && partner.website!.isNotEmpty)
              _buildContactItem(
                icon: Icons.language_outlined,
                label: 'Website',
                value: partner.website!,
                onTap: () {
                  // TODO: Open browser
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingS),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingS),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
              ),
              child: Icon(
                icon,
                size: 20,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: Column(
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
                    style: const TextStyle(
                      fontSize: AppConstants.fontSizeRegular,
                      fontWeight: FontWeight.w500,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppConstants.textSecondaryColor.withOpacity(0.5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: AppConstants.primaryColor,
                ),
                SizedBox(width: AppConstants.spacingS),
                Text(
                  'Address',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            
            const Divider(height: AppConstants.spacingL),
            
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingS),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                  ),
                  child: const Icon(
                    Icons.home_outlined,
                    size: 20,
                    color: AppConstants.primaryColor,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (partner.street != null && partner.street!.isNotEmpty)
                        Text(
                          partner.street!,
                          style: const TextStyle(
                            fontSize: AppConstants.fontSizeRegular,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      if (partner.street2 != null && partner.street2!.isNotEmpty)
                        Text(
                          partner.street2!,
                          style: const TextStyle(
                            fontSize: AppConstants.fontSizeRegular,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      if (partner.city != null || partner.zip != null)
                        Text(
                          [
                            if (partner.zip != null) partner.zip!,
                            if (partner.city != null) partner.city!,
                          ].join(' '),
                          style: const TextStyle(
                            fontSize: AppConstants.fontSizeRegular,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      if (partner.stateName != null && partner.stateName!.isNotEmpty)
                        Text(
                          partner.stateName!,
                          style: const TextStyle(
                            fontSize: AppConstants.fontSizeRegular,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      if (partner.countryName != null && partner.countryName!.isNotEmpty)
                        Text(
                          partner.countryName!,
                          style: const TextStyle(
                            fontSize: AppConstants.fontSizeRegular,
                            fontWeight: FontWeight.w500,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppConstants.primaryColor,
                ),
                SizedBox(width: AppConstants.spacingS),
                Text(
                  'Additional Information',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            
            const Divider(height: AppConstants.spacingL),
            
            // Partner ID
            _buildInfoRow('Partner ID', '#${partner.id}'),
            
            // Status
            _buildInfoRow(
              'Status',
              partner.active ? 'Active' : 'Inactive',
              valueColor: partner.active ? AppConstants.successColor : AppConstants.errorColor,
            ),
            
            // Type
            _buildInfoRow(
              'Type',
              partner.isCompany ? 'Company' : 'Individual',
            ),
            
            // Created Date
            if (partner.createDate != null)
              _buildInfoRow(
                'Created',
                _formatDate(partner.createDate!),
              ),
            
            // Modified Date
            if (partner.writeDate != null)
              _buildInfoRow(
                'Last Modified',
                _formatDate(partner.writeDate!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppConstants.fontSizeRegular,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: AppConstants.fontSizeRegular,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppConstants.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
