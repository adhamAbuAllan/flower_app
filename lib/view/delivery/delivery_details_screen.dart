import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../helper/app_colors.dart';
import '../../controllers/providers/order_notifier.dart';
import '../../api/product_model.dart';
import 'package:intl/intl.dart';
import 'order_confirmation_screen.dart';
import '../../controllers/providers/delivery_details_notifier.dart';

class DeliveryDetailsScreen extends ConsumerStatefulWidget {
  final Product product;
  final String giftMessage;

  const DeliveryDetailsScreen({
    super.key,
    required this.product,
    required this.giftMessage,
  });

  @override
  ConsumerState<DeliveryDetailsScreen> createState() =>
      _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends ConsumerState<DeliveryDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  String _deliveryTimeLabel = 'في أقرب وقت ممكن';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final savedState = ref.read(deliveryDetailsProvider);
    _nameController.text = savedState.name;
    _phoneController.text = savedState.phone;
    _cityController.text = savedState.city;
    _addressController.text = savedState.address;
    _deliveryTimeLabel = savedState.deliveryTimeLabel;
    _selectedDate = savedState.selectedDate;

    _nameController.addListener(_onInputChanged);
    _phoneController.addListener(_onInputChanged);
    _cityController.addListener(_onInputChanged);
    _addressController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    final notifier = ref.read(deliveryDetailsProvider.notifier);
    notifier.updateName(_nameController.text);
    notifier.updatePhone(_phoneController.text);
    notifier.updateCity(_cityController.text);
    notifier.updateAddress(_addressController.text);
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _deliveryTimeLabel = 'جدولة لوقت لاحق';
        final notifier = ref.read(deliveryDetailsProvider.notifier);
        notifier.updateSelectedDate(picked);
        notifier.updateDeliveryTimeLabel('جدولة لوقت لاحق');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final isNewUser = orderState.userId == null;

    // Handle success/error states
    ref.listen(orderProvider, (previous, next) {
      if (next.isSuccess) {
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(const SnackBar(content: Text('تم تقديم الطلب بنجاح!')));

        Navigator.popUntil(context, (route) => route.isFirst);
      } else if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: ${next.error}')));
      }
    });

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: const Padding(
            padding: EdgeInsets.all(8.0),
            child: BackButton(color: AppColors.primaryText),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تفاصيل التوصيل',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'أين يجب أن نوصل؟',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 32),

                // City Field
                _buildFieldTitle('المدينة'),
                _buildTextField(
                  controller: _cityController,
                  hintText: 'أدخل اسم المدينة',
                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),

                // Address Field
                _buildFieldTitle('العنوان'),
                _buildTextField(
                  controller: _addressController,
                  hintText: 'عنوان الشارع، رقم المبنى',
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // Phone Field
                ///  if (isNewUser) ...[
                _buildFieldTitle('رقم الهاتف'),
                _buildTextField(
                  controller: _phoneController,
                  hintText: '+970 5X XXX XXXX',
                  keyboardType: TextInputType.phone,
                ),
                //    ],
                const SizedBox(height: 24),

                // Name Field (Conditional)
                if (isNewUser) ...[
                  _buildFieldTitle('الاسم'),
                  _buildTextField(
                    controller: _nameController,
                    hintText: 'أدخل اسمك',
                  ),
                  const SizedBox(height: 24),
                ],

                // Delivery Time selection
                _buildFieldTitle('وقت التوصيل'),
                _buildTimeOption(
                  title: 'في أقرب وقت ممكن',
                  isSelected: _deliveryTimeLabel == 'في أقرب وقت ممكن',
                  onTap: () => setState(() {
                    _deliveryTimeLabel = 'في أقرب وقت ممكن';
                    _selectedDate = null;
                    final notifier = ref.read(deliveryDetailsProvider.notifier);
                    notifier.updateDeliveryTimeLabel('في أقرب وقت ممكن');
                    notifier.updateSelectedDate(null);
                  }),
                ),
                const SizedBox(height: 12),
                _buildTimeOption(
                  title: _selectedDate == null
                      ? 'جدولة لوقت لاحق'
                      : 'توصيل في ${DateFormat('yyyy-MM-dd').format(_selectedDate!)}',
                  isSelected: _deliveryTimeLabel == 'جدولة لوقت لاحق',
                  onTap: () => _selectDate(context),
                ),

                const SizedBox(height: 48),

                // Continue Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        (orderState.isLoading || !_isFormValid(isNewUser))
                        ? null
                        : _handleOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid(isNewUser)
                          ? AppColors.primary
                          : AppColors.border,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: orderState.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'متابعة',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isFormValid(bool isNewUser) {
    final bool textFieldsValid =
        _cityController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty &&
        _phoneController.text.trim().isNotEmpty &&
        (!isNewUser || _nameController.text.trim().isNotEmpty);

    return textFieldsValid;
  }

  Widget _buildFieldTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryText,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    Widget? prefixIcon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'هذا الحقل مطلوب';
        }
        return null;
      },
    );
  }

  Widget _buildTimeOption({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.access_time_outlined,
              color: isSelected ? AppColors.primary : AppColors.secondaryText,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: isSelected
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleOrder() {
    if (_formKey.currentState!.validate()) {
      if (_deliveryTimeLabel == 'جدولة لوقت لاحق' && _selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى اختيار تاريخ التوصيل')),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderConfirmationScreen(
            product: widget.product,
            giftMessage: widget.giftMessage,
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            city: _cityController.text.trim(),
            address: _addressController.text.trim(),
            deliveryTime: _deliveryTimeLabel == 'في أقرب وقت ممكن'
                ? 'في أقرب وقت ممكن'
                : DateFormat('yyyy-MM-dd').format(_selectedDate!),
          ),
        ),
      );
    }
  }
}
