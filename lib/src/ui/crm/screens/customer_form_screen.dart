import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/di/injection.dart';
import '../../../domain/auth/entities/user.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../widgets/location_form.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  final Customer? customer;
  const CustomerFormScreen({super.key, this.customer});

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  String _selectedType = 'Pribadi';
  List<String> _pics = [];
  late TextEditingController _companyController;
  late TextEditingController _marketingPicController;

  List<CustomerLocation> _locations = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name);
    _phoneController = TextEditingController(text: widget.customer?.phone);
    _emailController = TextEditingController(text: widget.customer?.email);
    _companyController = TextEditingController(
      text: widget.customer?.companyName,
    );
    _marketingPicController = TextEditingController(
      text: widget.customer?.marketingPic,
    );

    // Auto-populate PIC for new customers
    if (widget.customer == null) {
      final userState = ref.read(authStateProvider);
      if (userState.hasValue && userState.value != null) {
        final user = userState.value!;
        if (user.role == UserRole.admin) {
          _marketingPicController.text = 'Direktur';
        } else {
          _marketingPicController.text = user.name;
        }
      }
    }
    _selectedType = widget.customer?.type ?? 'Pribadi';
    _pics = List.from(widget.customer?.pics ?? []);
    _locations = List<CustomerLocation>.from(widget.customer?.locations ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _marketingPicController.dispose();
    super.dispose();
  }

  void _addOrUpdateLocation(CustomerLocation location) {
    if (!mounted) return;
    setState(() {
      final index = _locations.indexWhere((l) => l.id == location.id);
      if (index >= 0) {
        _locations[index] = location;
      } else {
        _locations.add(location);
      }
    });
  }

  void _showLocationDialog({CustomerLocation? location}) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            child: LocationForm(
              initialLocation: location,
              isKontraktor: _selectedType == 'Kontraktor',
              onSave: (loc) {
                _addOrUpdateLocation(loc);
                if (mounted) {
                  Navigator.pop(dialogContext); // Close dialog specifically
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  void _removeLocation(CustomerLocation location) {
    setState(() {
      _locations.removeWhere((l) => l.id == location.id);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final repository = sl<CrmRepository>();
    final customer = Customer(
      id: widget.customer?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      type: _selectedType,
      companyName: _selectedType == 'Kontraktor'
          ? _companyController.text.trim()
          : null,
      pics: _selectedType == 'Kontraktor' ? _pics : [],
      marketingPic: _marketingPicController.text.trim(), // NEW
      locations: _locations,
      createdAt: widget.customer?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = widget.customer == null
        ? await repository.createCustomer(customer)
        : await repository.updateCustomer(customer);

    if (mounted) {
      result.fold(
        (failure) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyimpan: ${failure.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (_) {
          context.pop(true);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mockup Colors
    const blueBg = Color(0xFFDBEAFE); // blue-100
    const blueText = Color(0xFF2563EB); // blue-600
    const purpleBg = Color(0xFFF3E8FF); // purple-100
    const purpleText = Color(0xFF9333EA); // purple-600
    const orangeBg = Color(0xFFFFEDD5); // orange-100
    const orangeText = Color(0xFFEA580C); // orange-600

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slate-50 like background
      appBar: AppBar(
        title: Text(
          widget.customer == null ? 'Tambah Nasabah' : 'Edit Nasabah',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        centerTitle: false,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Online',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // --- Tipe Nasabah Section ---
                        _FormSection(
                          title: 'Tipe Nasabah',
                          icon: Icons.category,
                          iconColor: Colors.teal.shade700,
                          iconBgColor: Colors.teal.shade50,
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: _selectedType,
                              decoration: const InputDecoration(
                                labelText: 'Tipe',
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Pribadi',
                                  child: Text('Pribadi'),
                                ),
                                DropdownMenuItem(
                                  value: 'Kontraktor',
                                  child: Text('Kontraktor'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedType = val;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // --- Basic Info Section ---
                        _FormSection(
                          title: 'Informasi Dasar',
                          icon: Icons.person,
                          iconColor: blueText,
                          iconBgColor: blueBg,
                          children: [
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth > 600;
                                return Column(
                                  children: [
                                    if (isWide)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _ModernTextField(
                                              label: 'Nama Lengkap',
                                              controller: _nameController,
                                              icon: Icons.badge_outlined,
                                              placeholder:
                                                  'Masukkan nama lengkap nasabah',
                                              isRequired: true,
                                              validator: (value) =>
                                                  (value == null ||
                                                      value.isEmpty)
                                                  ? 'Nama wajib diisi'
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(width: 24),
                                          Expanded(
                                            child: _ModernTextField(
                                              label: 'Nomor Telepon',
                                              controller: _phoneController,
                                              icon: Icons.call_outlined,
                                              placeholder: '0812...',
                                              keyboardType: TextInputType.phone,
                                            ),
                                          ),
                                        ],
                                      )
                                    else ...[
                                      _ModernTextField(
                                        label: 'Nama Lengkap',
                                        controller: _nameController,
                                        icon: Icons.badge_outlined,
                                        placeholder:
                                            'Masukkan nama lengkap nasabah',
                                        isRequired: true,
                                        validator: (value) =>
                                            (value == null || value.isEmpty)
                                            ? 'Nama wajib diisi'
                                            : null,
                                      ),
                                      const SizedBox(height: 16),
                                      _ModernTextField(
                                        label: 'Nomor Telepon',
                                        controller: _phoneController,
                                        icon: Icons.call_outlined,
                                        placeholder: '0812...',
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    _ModernTextField(
                                      label: 'Email',
                                      controller: _emailController,
                                      icon: Icons.email_outlined,
                                      placeholder: 'contoh@email.com',
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // --- Company Section ---
                        _FormSection(
                          title: 'Detail Perusahaan',
                          icon: Icons.business,
                          iconColor: purpleText,
                          iconBgColor: purpleBg,
                          children: [
                            _ModernTextField(
                              label: 'Nama Perusahaan',
                              controller: _companyController,
                              icon: Icons.apartment_outlined,
                              placeholder: 'PT. Nama Perusahaan',
                            ),
                            const SizedBox(height: 16),
                            _ModernTextField(
                              label: 'Posisi / Jabatan',
                              suffixLabel: 'PIC Marketing / Sales',
                              controller: _marketingPicController,
                              icon: Icons.work_outline,
                              placeholder: 'Misal: Direktur',
                              readOnly:
                                  false, // Changed from true to allow edits if needed, or keep logic
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // --- Locations Section ---
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Header
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: orangeBg,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.map_outlined,
                                            color: orangeText,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    _selectedType ==
                                                        'Kontraktor'
                                                    ? 'Daftar Lokasi Proyek '
                                                    : 'Daftar Lokasi ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              TextSpan(
                                                text: '(${_locations.length})',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey.shade500,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => _showLocationDialog(),
                                      icon: const Icon(
                                        Icons.add_location_alt,
                                        size: 18,
                                      ),
                                      label: const Text('Tambah Lokasi'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.blue.shade700,
                                        side: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, thickness: 1),

                              // Content
                              if (_locations.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(48),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.location_off_outlined,
                                            size: 32,
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Belum ada lokasi ditambahkan',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tambahkan lokasi survey atau pengerjaan untuk nasabah ini dengan menekan tombol di kanan atas.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ListView.builder(
                                  padding: const EdgeInsets.all(24),
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _locations.length,
                                  itemBuilder: (context, index) {
                                    final location = _locations[index];
                                    return Card(
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 8,
                                            ),
                                        leading: CircleAvatar(
                                          backgroundColor: blueBg,
                                          child: Icon(
                                            Icons.location_on_outlined,
                                            color: blueText,
                                          ),
                                        ),
                                        title: Text(
                                          location.address,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Text(
                                          [
                                                location.city,
                                                location.buildingType,
                                                if (location
                                                        .contactPerson
                                                        ?.isNotEmpty ??
                                                    false)
                                                  location.contactPerson,
                                                '${location.totalFloors} Lt',
                                              ]
                                              .where(
                                                (e) =>
                                                    e != null &&
                                                    e.toString().isNotEmpty,
                                              )
                                              .join(' • '),
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                color: Colors.blue,
                                              ),
                                              onPressed: () =>
                                                  _showLocationDialog(
                                                    location: location,
                                                  ),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.orange,
                                              ), // Orange delete as per mockup vibe? No mockup has Batal as grey.
                                              // Keep delete Red or customized. Standard is red.
                                              onPressed: () =>
                                                  _removeLocation(location),
                                              color: Colors.red.shade400,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 100), // Space for bottom bar
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // --- Bottom Actions Bar ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                      foregroundColor: Colors.grey.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving ? 'Menyimpan...' : 'Simpan Data Nasabah',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final List<Widget> children;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernTextField extends StatelessWidget {
  final String label;
  final String? suffixLabel;
  final TextEditingController controller;
  final IconData icon;
  final String placeholder;
  final bool isRequired;
  final bool readOnly;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _ModernTextField({
    required this.label,
    required this.controller,
    required this.icon,
    required this.placeholder,
    this.suffixLabel,
    this.isRequired = false,
    this.readOnly = false,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: [
                  if (isRequired)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
            if (suffixLabel != null)
              Text(
                suffixLabel!,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon: Icon(icon, color: Colors.grey.shade400),
            filled: true,
            fillColor: readOnly ? Colors.grey.shade50 : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
