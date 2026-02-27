import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/member/member_bloc.dart';
import 'package:gym_management_app/core/blocs/member/member_event.dart';
import 'package:gym_management_app/core/blocs/member/member_state.dart';
import 'package:gym_management_app/core/blocs/user_management/customer/customer_bloc.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:intl/intl.dart';

class AddMemberScreen extends StatefulWidget {
  final String? memberId;
  final UserModel? user;

  const AddMemberScreen({super.key, this.memberId, this.user});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _startDateController = TextEditingController();
  final _expiryDateController = TextEditingController();

  String _selectedPlan = 'Select a plan';
  DateTime? _dob;
  DateTime _startDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 30));

  final List<String> _plans = [
    'Select a plan',
    'Trial',
    'Premium Annual',
    'Standard Monthly',
    'Basic Monthly',
    'Gold Lifetime',
  ];

  @override
  void initState() {
    super.initState();
    _startDateController.text = DateFormat('MM/dd/yyyy').format(_startDate);
    _expiryDateController.text = DateFormat('MM/dd/yyyy').format(_expiryDate);

    if (widget.user != null) {
      _firstNameController.text = widget.user!.firstName;
      _lastNameController.text = widget.user!.lastName;
      _emailController.text = widget.user!.email;
      _phoneController.text = widget.user!.phone ?? '';
      if (widget.user!.dateOfBirth != null) {
        _dob = DateTime.tryParse(widget.user!.dateOfBirth!);
        if (_dob != null) {
          _dobController.text = DateFormat('MM/dd/yyyy').format(_dob!);
        }
      }
    } else if (widget.memberId != null) {
      context.read<MemberBloc>().add(FetchMemberDetails(widget.memberId!));
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _startDateController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  void _onPlanChanged(String? value) {
    if (value == null) return;
    setState(() {
      _selectedPlan = value;
      if (value != 'Trial' && value != 'Select a plan') {
        // Auto-calculate expiry based on plan
        if (value.contains('Annual')) {
          _expiryDate = _startDate.add(const Duration(days: 365));
        } else if (value.contains('Monthly')) {
          _expiryDate = _startDate.add(const Duration(days: 30));
        } else if (value.contains('Lifetime')) {
          _expiryDate = _startDate.add(const Duration(days: 3650));
        }
        _expiryDateController.text = DateFormat(
          'MM/dd/yyyy',
        ).format(_expiryDate);
      }
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _expiryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              onSurface: AppTheme.primaryDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          _startDateController.text = DateFormat('MM/dd/yyyy').format(picked);
          // If not trial, maybe update expiry too?
          if (_selectedPlan != 'Trial' && _selectedPlan != 'Select a plan') {
            _onPlanChanged(_selectedPlan);
          }
        } else {
          _expiryDate = picked;
          _expiryDateController.text = DateFormat('MM/dd/yyyy').format(picked);
        }
      });
    }
  }

  Future<void> _selectDOB(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              onSurface: AppTheme.primaryDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        _dobController.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocListener<MemberBloc, MemberState>(
        listener: (context, state) {
          if (state is MemberDetailLoaded) {
            final member = state.member;
            _firstNameController.text = member.user?.firstName ?? '';
            _lastNameController.text = member.user?.lastName ?? '';
            _emailController.text = member.user?.email ?? '';
            _phoneController.text = member.user?.phone ?? '';
            // Handle other fields if they exist in member object
          } else if (state is MemberSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.pop(context);
          }
        },
        child: BlocListener<CustomerBloc, CustomerState>(
          listener: (context, state) {
            if (state is CustomerSuccess) {
              _showSnackBar(state.message, Colors.green);
              Navigator.pop(context);
            } else if (state is CustomerError) {
              _showSnackBar(state.message, Colors.red);
            }
          },
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    child: _buildForm(),
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.outlineLight.withOpacity(0.5)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.memberId != null ? 'Edit Member' : 'Add New Member',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.memberId != null
                    ? 'Update profile details'
                    : 'Register a new client to the gym database',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Names
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'First Name',
                  hint: 'John',
                  controller: _firstNameController,
                  icon: Icons.person_outline_rounded,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInputField(
                  label: 'Last Name',
                  hint: 'Doe',
                  controller: _lastNameController,
                  icon: Icons.person_outline_rounded,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Email and Phone
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Email Address',
                  hint: 'john.doe@example.com',
                  controller: _emailController,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  enabled: widget.memberId == null,
                  validator: (v) {
                    if (v!.isEmpty) return 'Required';
                    if (!v.contains('@')) return 'Invalid email';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInputField(
                  label: 'Phone Number',
                  hint: '+1 (555) 000-0000',
                  controller: _phoneController,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Plan and DOB
          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: 'Membership Plan',
                  value: _selectedPlan,
                  items: _plans,
                  icon: Icons.card_membership_rounded,
                  onChanged: _onPlanChanged,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildDateInputField(
                  label: 'Date of Birth (Optional)',
                  hint: 'mm/dd/yyyy',
                  controller: _dobController,
                  icon: Icons.cake_outlined,
                  onTap: () => _selectDOB(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Dates
          Row(
            children: [
              Expanded(
                child: _buildDateInputField(
                  label: 'Start Date',
                  hint: 'mm/dd/yyyy',
                  controller: _startDateController,
                  icon: Icons.calendar_today_rounded,
                  onTap: () => _selectDate(context, true),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildDateInputField(
                  label: 'Expiry Date',
                  hint: 'mm/dd/yyyy',
                  controller: _expiryDateController,
                  icon: Icons.calendar_today_rounded,
                  onTap: () => _selectDate(context, false),
                  readOnly: _selectedPlan != 'Trial',
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          enabled: enabled,
          validator: validator,
          style: const TextStyle(
            fontSize: 15,
            color: AppTheme.primaryDark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: AppTheme.textSecondary),
            filled: true,
            fillColor: enabled
                ? const Color(0xFFF8FAFC)
                : const Color(0xFFF1F5F9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppTheme.outlineLight.withOpacity(0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppTheme.outlineLight.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.expand_more_rounded,
                color: AppTheme.textSecondary,
              ),
              items: items.map((String plan) {
                return DropdownMenuItem<String>(
                  value: plan,
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: AppTheme.textSecondary),
                      const SizedBox(width: 12),
                      Text(plan, style: GoogleFonts.inter(fontSize: 15)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required VoidCallback onTap,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: readOnly ? null : onTap,
          child: IgnorePointer(
            child: TextFormField(
              controller: controller,
              readOnly: true,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon, size: 20, color: AppTheme.textSecondary),
                suffixIcon: const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                filled: true,
                fillColor: readOnly
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.outlineLight.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppTheme.outlineLight.withOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                // side: BorderSide(color: AppTheme.outlineLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: BlocBuilder<MemberBloc, MemberState>(
              builder: (context, state) {
                final isLoading = state is MemberLoading;
                return ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.memberId != null
                                  ? 'Save Changes'
                                  : 'Save Member',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPlan == 'Select a plan') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a membership plan'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final data = {
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'plan': _selectedPlan,
      'dob': _dob?.toIso8601String(),
      'startDate': _startDate.toIso8601String(),
      'expiryDate': _expiryDate.toIso8601String(),
    };

    if (widget.user != null || widget.memberId != null) {
      final id = widget.user?.id ?? widget.memberId!;
      context.read<CustomerBloc>().add(
        UpdateCustomer(userId: id, data: data),
      );
    } else {
      context.read<CustomerBloc>().add(CreateCustomer(data: data));
    }
  }
}
