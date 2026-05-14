// lib/screens/painel_hospitalar.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/patient.dart';

class PainelHospitalar extends StatelessWidget {
  final List<Patient> queue;

  const PainelHospitalar({Key? key, required this.queue}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '🏥 PAINEL HOSPITALAR',
          style: GoogleFonts.orbitron(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0a0a2a), Color(0xFF001a3a)],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildStatCard('Total', '${queue.length}', Icons.people),
                  _buildStatCard(
                      'Atendidos',
                      '${queue.where((p) => p.status == 'Atendido').length}',
                      Icons.check_circle),
                  _buildStatCard(
                      'Aguardando',
                      '${queue.where((p) => p.status == 'Aguardando').length}',
                      Icons.timer),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.bolt, color: Colors.cyan, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'FILA EM TEMPO REAL',
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      color: Colors.cyan,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: queue.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.medical_services,
                              size: 80, color: Colors.grey),
                          Text('Aguardando pacientes...',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: queue.length,
                      itemBuilder: (context, index) {
                        final patient = queue[index];
                        return _buildQueueCard(patient, index + 1);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.cyan.withOpacity(0.2),
              Colors.cyan.withOpacity(0.05)
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.cyan.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.cyan, size: 24),
            SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(title, style: GoogleFonts.roboto(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  // ✅ CORRIGIDO: Usando patient.priorityColor diretamente
  Widget _buildQueueCard(Patient patient, int position) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: patient.priorityColor.withOpacity(0.5)),
      ),
      child: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    // ✅ CORRIGIDO: Usando withOpacity diretamente
                    color: patient.priorityColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          patient.priorityEmoji,
                          style: TextStyle(fontSize: 24),
                        ),
                        Text(
                          '$position°',
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            color: patient.priorityColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        patient.symptoms,
                        style: GoogleFonts.roboto(
                            color: Colors.white70, fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time, color: Colors.cyan, size: 14),
                          SizedBox(width: 4),
                          Text(
                            '⏱️ Tempo estimado: ${patient.estimatedWaitTime} min',
                            style: GoogleFonts.roboto(
                              color: Colors.cyan,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    // ✅ CORRIGIDO: Usando withOpacity diretamente
                    color: patient.priorityColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: patient.priorityColor),
                  ),
                  child: Text(
                    'P${patient.priority}',
                    style: GoogleFonts.orbitron(
                      color: patient.priorityColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(
              value: 1.0 - (patient.estimatedWaitTime / 180),
              backgroundColor: Colors.grey[800],
              color: patient.priorityColor,
            ),
          ],
        ),
      ),
    );
  }
}
