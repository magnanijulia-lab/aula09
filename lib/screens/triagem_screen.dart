// lib/screens/triagem_screen.dart (VERSÃO CORRIGIDA)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../models/patient.dart';

class TriagemScreen extends StatefulWidget {
  @override
  _TriagemScreenState createState() => _TriagemScreenState();
}

class _TriagemScreenState extends State<TriagemScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _symptomsController = TextEditingController();
  
  int _priority = 3;
  bool _isLoading = false;
  File? _prescriptionImage;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Triagem Inteligente',
          style: GoogleFonts.orbitron(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0a0a2a), Color(0xFF001a3a)],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(20),
            children: [
              Container(
                height: 100,
                child: Center(
                  child: Icon(Icons.psychology_alt, color: Colors.cyan, size: 50)
                      .animate()
                      .shimmer(duration: 1500.ms)
                ),
              ),
              
              Text(
                '🤖 Análise por IA',
                style: GoogleFonts.orbitron(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 10),
              
              Text(
                'A IA irá classificar a prioridade e estimar o tempo de atendimento',
                style: GoogleFonts.roboto(
                  color: Colors.white54,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 30),
              
              _buildTextField(
                controller: _nameController,
                label: 'Nome completo',
                icon: Icons.person,
                hint: 'Digite o nome completo do paciente',
              ),
              
              SizedBox(height: 20),
              
              _buildTextField(
                controller: _symptomsController,
                label: 'Sintomas',
                icon: Icons.favorite,
                hint: 'Descreva os sintomas do paciente',
                maxLines: 3,
              ),
              
              SizedBox(height: 25),
              
              Row(
                children: [
                  Icon(Icons.priority_high, color: Colors.cyan, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'NÍVEL DE PRIORIDADE',
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      color: Colors.cyan,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildPriorityButton(
                      1, '🚨', 'EMERGÊNCIA', Color(0xFFFF0000),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildPriorityButton(
                      2, '⚠️', 'URGENTE', Color(0xFFFF6B00),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildPriorityButton(
                      3, '📋', 'MÉDIO', Color(0xFFFFD700),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildPriorityButton(
                      4, '✅', 'BAIXO', Color(0xFF00FF88),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildPriorityButton(
                      5, '📝', 'ROTINA', Color(0xFF4CAF50),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 25),
              
              Row(
                children: [
                  Icon(Icons.camera_alt, color: Colors.cyan, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'SCANNER DE RECEITA MÉDICA',
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      color: Colors.cyan,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // ✅ SCANNER CORRIGIDO COM TRATAMENTO DE ERRO
              GestureDetector(
                onTap: _takePhoto,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 1),
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white.withOpacity(0.05),
                  ),
                  child: _prescriptionImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_prescriptionImage!, fit: BoxFit.cover),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.7),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Receita capturada',
                                        style: GoogleFonts.roboto(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, color: Colors.cyan, size: 50),
                            SizedBox(height: 12),
                            Text(
                              'Tirar foto da receita médica',
                              style: GoogleFonts.orbitron(
                                color: Colors.cyan,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'A IA analisará a receita automaticamente',
                              style: GoogleFonts.roboto(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              
              SizedBox(height: 30),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _cadastrarPaciente,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  padding: EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2, 
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'PROCESSANDO...',
                            style: GoogleFonts.orbitron(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.medical_services, color: Colors.black, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'CADASTRAR NA FILA',
                            style: GoogleFonts.orbitron(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward, color: Colors.black, size: 20),
                        ],
                      ),
              ),
              
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.roboto(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.roboto(color: Colors.cyan, fontWeight: FontWeight.w500),
        hintText: hint,
        hintStyle: GoogleFonts.roboto(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.cyan, size: 22),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.cyan.withOpacity(0.5), width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.cyan, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Campo obrigatório';
        }
        return null;
      },
    );
  }

  Widget _buildPriorityButton(
    int value, 
    String emoji, 
    String label, 
    Color color,
  ) {
    bool isSelected = _priority == value;
    
    return GestureDetector(
      onTap: () {
        setState(() => _priority = value);
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : color.withOpacity(0.5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 28)),
            SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.orbitron(
                color: isSelected ? color : color.withOpacity(0.7),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ✅ MÉTODO CORRIGIDO PARA TIRAR FOTO
  Future<void> _takePhoto() async {
    try {
      // Mostrar diálogo de opções
      final source = await showDialog<ImageSource>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('Selecionar imagem', style: GoogleFonts.orbitron(color: Colors.white)),
          content: Text('Escolha a origem da imagem', style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, ImageSource.camera),
              child: Row(
                children: [
                  Icon(Icons.camera_alt, color: Colors.cyan),
                  SizedBox(width: 8),
                  Text('Câmera', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ImageSource.gallery),
              child: Row(
                children: [
                  Icon(Icons.photo_library, color: Colors.cyan),
                  SizedBox(width: 8),
                  Text('Galeria', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      );

      if (source == null) return;

      // Tentar tirar foto
      final XFile? photo = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 80,
      );
      
      if (photo != null) {
        setState(() {
          _prescriptionImage = File(photo.path);
        });
        
        // Feedback de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '📸 Receita capturada com sucesso!',
                    style: GoogleFonts.roboto(),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green[800],
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Erro ao capturar imagem: $e');
      
      // Feedback de erro
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Erro ao acessar a câmera. Verifique as permissões.',
                  style: GoogleFonts.roboto(),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red[800],
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _cadastrarPaciente() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final patient = Patient(
      name: _nameController.text,
      symptoms: _symptomsController.text,
      priority: _priority,
      arrivalTime: DateTime.now(),
      prescriptionPhoto: _prescriptionImage?.path,
      estimatedWaitTime: 0,
    );
    
    final result = await _apiService.addToQueue(patient);
    
    setState(() => _isLoading = false);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(result['success'] ? Icons.check_circle : Icons.error, 
                 color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                result['message'],
                style: GoogleFonts.roboto(),
              ),
            ),
          ],
        ),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
    
    if (result['success']) {
      await Future.delayed(Duration(seconds: 1));
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symptomsController.dispose();
    super.dispose();
  }
}