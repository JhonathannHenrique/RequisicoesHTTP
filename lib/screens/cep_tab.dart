import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/theme.dart';

class CepTab extends StatefulWidget {
  const CepTab({super.key});

  @override
  State<CepTab> createState() => _CepTabState();
}

class _CepTabState extends State<CepTab> {
  final _apiService = ApiService();
  final _cepController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _logradouroController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeUfController = TextEditingController();
  final _dddController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  String _lastSearchedCep = '';

  @override
  void initState() {
    super.initState();
    _cepController.addListener(_onCepChanged);
  }

  @override
  void dispose() {
    _cepController.dispose();
    _logradouroController.dispose();
    _bairroController.dispose();
    _cidadeUfController.dispose();
    _dddController.dispose();
    super.dispose();
  }

  void _onCepChanged() {
    final text = _cepController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (text.length == 8 && text != _lastSearchedCep) {
      _fetchAddress(text);
    }
  }

  Future<void> _fetchAddress(String cep) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _lastSearchedCep = cep;
      _logradouroController.clear();
      _bairroController.clear();
      _cidadeUfController.clear();
      _dddController.clear();
    });

    try {
      final address = await _apiService.fetchAddress(cep);
      setState(() {
        _logradouroController.text = address.logradouro;
        _bairroController.text = address.bairro;
        _cidadeUfController.text = '${address.localidade} / ${address.uf}';
        _dddController.text = address.ddd;
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Endereço preenchido automaticamente!'),
            ],
          ),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _searchCepManual() {
    if (_formKey.currentState!.validate()) {
      final cep = _cepController.text.replaceAll(RegExp(r'[^0-9]'), '');
      _fetchAddress(cep);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Consulta de Endereço',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Digite o CEP para localizar o endereço completo. O preenchimento ocorre automaticamente após digitar os 8 dígitos.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cepController,
                    keyboardType: TextInputType.number,
                    maxLength: 9,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                    decoration: InputDecoration(
                      labelText: 'CEP',
                      hintText: '00000-000',
                      prefixIcon: const Icon(Icons.map_outlined, color: AppTheme.primaryColor),
                      counterText: '',
                      suffixIcon: _cepController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                setState(() {
                                  _cepController.clear();
                                  _logradouroController.clear();
                                  _bairroController.clear();
                                  _cidadeUfController.clear();
                                  _dddController.clear();
                                  _errorMessage = null;
                                  _lastSearchedCep = '';
                                });
                              },
                            )
                          : null,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, insira o CEP';
                      }
                      final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (digits.length != 8) {
                        return 'O CEP deve conter 8 números';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _searchCepManual,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Column(
                    children: const [
                      CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Buscando endereço na base do ViaCEP...',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondaryColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.errorColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.home_work_outlined, color: AppTheme.accentColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Dados do Endereço',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: Colors.white12),
                    _buildReadOnlyField(
                      label: 'Logradouro (Rua/Avenida)',
                      controller: _logradouroController,
                      icon: Icons.location_on,
                    ),
                    const SizedBox(height: 16),
                    _buildReadOnlyField(
                      label: 'Bairro',
                      controller: _bairroController,
                      icon: Icons.location_city,
                    ),
                    const SizedBox(height: 16),
                    _buildReadOnlyField(
                      label: 'Cidade / Estado',
                      controller: _cidadeUfController,
                      icon: Icons.map,
                    ),
                    const SizedBox(height: 16),
                    _buildReadOnlyField(
                      label: 'Código de Área (DDD)',
                      controller: _dddController,
                      icon: Icons.phone_android,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(
        fontSize: 15,
        color: AppTheme.textPrimaryColor,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.textSecondaryColor, size: 20),
        fillColor: Colors.white.withValues(alpha: 0.02),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }
}
