// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../models/patient.dart';
import 'triagem_screen.dart';
import 'painel_hospitalar.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Patient> _queue = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    setState(() => _isLoading = true);
    _queue = await _apiService.loadSavedPatients();
    setState(() => _isLoading = false);
  }

  Future<void> _confirmAndRemovePatient(Patient patient, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: patient.priorityColor, width: 1),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text('Remover Paciente', style: GoogleFonts.orbitron(color: Colors.white)),
            ],
          ),
          content: Text(
            'Tem certeza que deseja remover ${patient.name} da fila?\n\n⏱️ Tempo estimado: ${patient.estimatedWaitTime} min\n📍 Posição: ${index + 1}°\n\nEsta ação não pode ser desfeita.',
            style: GoogleFonts.roboto(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Remover'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      setState(() {
        _queue.removeAt(index);
      });
      
      final result = await _apiService.removeFromQueue(patient.id!);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text(result['message'])),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      
      _recalculateWaitTimes();
    }
  }

  void _recalculateWaitTimes() {
    for (int i = 0; i < _queue.length; i++) {
      _queue[i].estimatedWaitTime = _queue[i].calculateEstimatedTime(i + 1);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0a0a2a),
              Color(0xFF001a3a),
              Color(0xFF00051a),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.add,
                        label: 'Nova Triagem',
                        color: Colors.cyan,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => TriagemScreen()),
                          );
                          if (result == true) {
                            _loadQueue();
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.medical_services,
                        label: 'Painel Hospitalar',
                        color: Colors.blueAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PainelHospitalar(queue: _queue)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildQuickStat('Pacientes', '${_queue.length}', Icons.people),
                    _buildQuickStat('Tempo médio', _getAverageWaitTime(), Icons.timer),
                    _buildQuickStat('Emergência', _getEmergencyCount(), Icons.warning),
                  ],
                ),
              ),
              
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.queue, color: Colors.cyan, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'FILA DE ATENDIMENTO',
                      style: GoogleFonts.orbitron(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.cyan),
                      ),
                      child: Text(
                        '${_queue.length} pacientes',
                        style: GoogleFonts.roboto(
                          color: Colors.cyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: Colors.cyan))
                    : _queue.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: EdgeInsets.all(16),
                            itemCount: _queue.length,
                            itemBuilder: (context, index) {
                              final patient = _queue[index];
                              return _buildPatientCard(patient, index);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStat(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.cyan, size: 16),
            SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.orbitron(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              title,
              style: GoogleFonts.roboto(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  String _getAverageWaitTime() {
    if (_queue.isEmpty) return '0min';
    int total = _queue.fold(0, (sum, p) => sum + p.estimatedWaitTime);
    int avg = total ~/ _queue.length;
    return '${avg}min';
  }

  String _getEmergencyCount() {
    int count = _queue.where((p) => p.priority == 1).length;
    return count.toString();
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.health_and_safety, color: Colors.cyan, size: 40),
              SizedBox(width: 10),
              Text(
                'MedFila AI',
                style: GoogleFonts.orbitron(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.cyan, blurRadius: 10),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '🤖 IA no Atendimento Hospitalar | Dados Salvos Localmente',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: Colors.cyan.withOpacity(0.8),
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.roboto(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale(delay: Duration(milliseconds: 100));
  }

  // ✅ CARTAO CORRIGIDO - Sem Bottom Overflow
  Widget _buildPatientCard(Patient patient, int index) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: Colors.grey[900]?.withOpacity(0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: patient.priorityColor.withOpacity(0.5), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // IMPORTANTE: Impede overflow
        children: [
          Container(
            padding: EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Círculo da prioridade
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: patient.priorityColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: patient.priorityColor, width: 2),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          patient.priorityEmoji,
                          style: TextStyle(fontSize: 18),
                        ),
                        Text(
                          '#${index + 1}',
                          style: GoogleFonts.orbitron(
                            fontSize: 10,
                            color: patient.priorityColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: 12),
                
                // Informações do paciente (EXPANDIDO)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        patient.name,
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        '🤒 ${patient.symptoms}',
                        style: GoogleFonts.roboto(color: Colors.white70, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time, color: Colors.cyan, size: 12),
                          SizedBox(width: 4),
                          Text(
                            '⏱️ ${patient.estimatedWaitTime} min',
                            style: GoogleFonts.roboto(
                              color: Colors.cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.schedule, color: Colors.white54, size: 12),
                          SizedBox(width: 4),
                          Text(
                            '🕐 ${_formatTime(patient.arrivalTime)}',
                            style: GoogleFonts.roboto(color: Colors.white54, fontSize: 10),
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Botão de prioridade e DELETE
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: patient.priorityColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'P${patient.priority}',
                        style: GoogleFonts.roboto(
                          color: patient.priorityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: Colors.red, size: 20),
                      onPressed: () => _confirmAndRemovePatient(patient, index),
                      constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Barra de progresso
          ClipRRect(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15),
            ),
            child: LinearProgressIndicator(
              value: 1.0 - (patient.estimatedWaitTime / 180),
              backgroundColor: Colors.grey[800],
              color: patient.priorityColor,
              minHeight: 3,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.5);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_information, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Nenhum paciente na fila',
            style: GoogleFonts.roboto(color: Colors.grey, fontSize: 18),
          ),
          SizedBox(height: 8),
          Text(
            'Clique em "Nova Triagem" para adicionar',
            style: GoogleFonts.roboto(color: Colors.grey, fontSize: 14),
          ),
          SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => _loadQueue(),
            icon: Icon(Icons.refresh, color: Colors.cyan),
            label: Text('Recarregar dados'),
            style: TextButton.styleFrom(foregroundColor: Colors.cyan),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) {
      return 'há ${diff.inMinutes} min';
    }
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}