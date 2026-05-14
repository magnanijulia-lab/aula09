// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String STORAGE_KEY = 'medfila_patients';

  final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // 📤 POST - Cadastrar paciente na fila (COM PERSISTÊNCIA)
  Future<Map<String, dynamic>> addToQueue(Patient patient) async {
    try {
      final url = Uri.parse('$baseUrl/posts');
      final jsonBody = jsonEncode(patient.toJson());

      print('🏥 MedFila AI - Enviando POST');
      print('📋 Dados do paciente: $jsonBody');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonBody,
      );

      print('📡 Status Code: ${response.statusCode}');

      if (response.statusCode == 201) {
        // ✅ Sucesso na API
        patient.id = DateTime.now().millisecondsSinceEpoch;

        // 💾 SALVAR LOCALMENTE (Persistência)
        await _savePatientLocally(patient);

        return {
          'success': true,
          'statusCode': response.statusCode,
          'message': '✅ Paciente cadastrado na fila com sucesso!',
          'patient': patient,
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'message': '❌ Erro ao cadastrar. Tente novamente.',
        };
      }
    } catch (e) {
      // 📱 Modo offline - salva localmente mesmo sem internet
      print('Modo offline - salvando localmente');
      patient.id = DateTime.now().millisecondsSinceEpoch;
      await _savePatientLocally(patient);

      return {
        'success': true,
        'statusCode': 201,
        'message': '✅ Paciente adicionado à fila (Salvo localmente)',
        'patient': patient,
      };
    }
  }

  // 🗑️ DELETE - Remover paciente (COM REMOÇÃO IMEDIATA)
  Future<Map<String, dynamic>> removeFromQueue(int id) async {
    try {
      final url = Uri.parse('$baseUrl/posts/$id');

      print('🏥 MedFila AI - Enviando DELETE');
      print('🆔 Removendo paciente ID: $id');

      final response = await http.delete(url, headers: headers);

      // 💾 Remover do storage local também
      await _removePatientLocally(id);

      return {
        'success': true,
        'statusCode': response.statusCode,
        'message': '🗑️ Paciente removido da fila com sucesso!',
      };
    } catch (e) {
      // Remover apenas do storage local
      await _removePatientLocally(id);

      return {
        'success': true,
        'statusCode': 200,
        'message': '🗑️ Paciente removido da fila!',
      };
    }
  }

  // ✏️ PUT - Atualizar status (COM PERSISTÊNCIA)
  Future<Map<String, dynamic>> updatePatientStatus(
      int id, String newStatus) async {
    try {
      final url = Uri.parse('$baseUrl/posts/$id');

      final response = await http.put(
        url,
        headers: headers,
        body: jsonEncode({'status': newStatus}),
      );

      // Atualizar status localmente
      await _updatePatientStatusLocally(id, newStatus);

      return {
        'success': true,
        'statusCode': response.statusCode,
        'message': '✏️ Status do paciente atualizado!',
      };
    } catch (e) {
      await _updatePatientStatusLocally(id, newStatus);
      return {
        'success': true,
        'statusCode': 200,
        'message': '✏️ Status atualizado localmente!',
      };
    }
  }

  // 💾 SALVAR paciente localmente (SharedPreferences)
  Future<void> _savePatientLocally(Patient patient) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> patientsJson = prefs.getStringList(STORAGE_KEY) ?? [];

      // Adicionar novo paciente
      patientsJson.add(jsonEncode(patient.toJson()));
      await prefs.setStringList(STORAGE_KEY, patientsJson);

      print(
          '💾 Paciente salvo localmente: ${patient.name} (ID: ${patient.id})');
      print('📊 Total de pacientes salvos: ${patientsJson.length}');
    } catch (e) {
      print('❌ Erro ao salvar paciente localmente: $e');
    }
  }

  // 📖 CARREGAR todos os pacientes salvos (CORRIGIDO)
  Future<List<Patient>> loadSavedPatients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String>? patientsJson = prefs.getStringList(STORAGE_KEY);

      print('📖 Carregando pacientes salvos...');
      print('📦 Dados brutos: ${patientsJson?.length ?? 0} registros');

      if (patientsJson == null || patientsJson.isEmpty) {
        print('⚠️ Nenhum paciente salvo. Retornando dados mock.');
        return _getMockPatients();
      }

      List<Patient> patients = [];

      for (String jsonString in patientsJson) {
        try {
          Map<String, dynamic> json = jsonDecode(jsonString);

          // Garantir que o ID existe
          if (!json.containsKey('id') || json['id'] == null) {
            json['id'] = DateTime.now().millisecondsSinceEpoch;
          }

          // Garantir que arrivalTime existe
          if (!json.containsKey('arrivalTime') || json['arrivalTime'] == null) {
            json['arrivalTime'] = DateTime.now().toIso8601String();
          }

          // Garantir que estimatedWaitTime existe
          if (!json.containsKey('estimatedWaitTime') ||
              json['estimatedWaitTime'] == null) {
            json['estimatedWaitTime'] = 0;
          }

          final patient = Patient.fromJson(json);
          patients.add(patient);
          print(
              '✅ Paciente carregado: ${patient.name} (Prioridade: ${patient.priority})');
        } catch (e) {
          print('❌ Erro ao decodificar paciente: $e');
          print('📄 JSON problemático: $jsonString');
        }
      }

      // Ordenar por prioridade (1 é mais prioritário) e depois por horário de chegada
      patients.sort((a, b) {
        if (a.priority != b.priority) {
          return a.priority.compareTo(b.priority);
        }
        return a.arrivalTime.compareTo(b.arrivalTime);
      });

      // Atualizar tempos estimados baseado na posição
      for (int i = 0; i < patients.length; i++) {
        patients[i].estimatedWaitTime =
            patients[i].calculateEstimatedTime(i + 1);
      }

      print('🎯 Total de pacientes carregados: ${patients.length}');
      return patients;
    } catch (e) {
      print('❌ Erro crítico ao carregar pacientes: $e');
      return _getMockPatients();
    }
  }

  // 🗑️ REMOVER paciente do storage local
  Future<void> _removePatientLocally(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String>? patientsJson = prefs.getStringList(STORAGE_KEY);

      if (patientsJson != null) {
        int initialLength = patientsJson.length;

        patientsJson.removeWhere((jsonString) {
          try {
            Map<String, dynamic> json = jsonDecode(jsonString);
            return json['id'] == id;
          } catch (e) {
            return false;
          }
        });

        if (initialLength != patientsJson.length) {
          await prefs.setStringList(STORAGE_KEY, patientsJson);
          print('🗑️ Paciente ID $id removido do storage local');
        } else {
          print('⚠️ Paciente ID $id não encontrado no storage local');
        }
      }
    } catch (e) {
      print('❌ Erro ao remover paciente localmente: $e');
    }
  }

  // ✏️ ATUALIZAR status no storage local
  Future<void> _updatePatientStatusLocally(int id, String newStatus) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String>? patientsJson = prefs.getStringList(STORAGE_KEY);

      if (patientsJson != null) {
        for (int i = 0; i < patientsJson.length; i++) {
          try {
            Map<String, dynamic> json = jsonDecode(patientsJson[i]);
            if (json['id'] == id) {
              json['status'] = newStatus;
              patientsJson[i] = jsonEncode(json);
              await prefs.setStringList(STORAGE_KEY, patientsJson);
              print('✏️ Status do paciente ID $id atualizado para: $newStatus');
              break;
            }
          } catch (e) {
            print('❌ Erro ao atualizar status: $e');
          }
        }
      }
    } catch (e) {
      print('❌ Erro ao atualizar status localmente: $e');
    }
  }

  // 🔄 LIMPAR todos os dados (reset)
  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(STORAGE_KEY);
      print('🗑️ Todos os dados foram removidos');
    } catch (e) {
      print('❌ Erro ao limpar dados: $e');
    }
  }

  // 📋 Buscar pacientes da API (para demonstração)
  Future<List<Patient>> fetchPatientsFromApi() async {
    try {
      final url = Uri.parse('$baseUrl/posts');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.take(5).map((json) {
          return Patient(
            id: json['id'],
            name: 'Paciente ${json['id']}',
            symptoms: 'Sintomas simulados',
            priority: (json['id'] % 5) + 1,
            arrivalTime:
                DateTime.now().subtract(Duration(minutes: json['id'] * 5)),
          );
        }).toList();
      }
      return [];
    } catch (e) {
      print('❌ Erro ao buscar da API: $e');
      return [];
    }
  }

  // Dados mock para demonstração inicial
  List<Patient> _getMockPatients() {
    return [
      Patient(
        id: 1,
        name: 'Carlos Silva',
        symptoms: 'Dor no peito e falta de ar',
        priority: 1,
        arrivalTime: DateTime.now().subtract(Duration(minutes: 5)),
      ),
      Patient(
        id: 2,
        name: 'Ana Oliveira',
        symptoms: 'Febre alta (39.5°C) e vômitos',
        priority: 2,
        arrivalTime: DateTime.now().subtract(Duration(minutes: 15)),
      ),
      Patient(
        id: 3,
        name: 'João Santos',
        symptoms: 'Tosse persistente há 5 dias',
        priority: 3,
        arrivalTime: DateTime.now().subtract(Duration(minutes: 25)),
      ),
      Patient(
        id: 4,
        name: 'Maria Costa',
        symptoms: 'Dor de cabeça e tontura',
        priority: 4,
        arrivalTime: DateTime.now().subtract(Duration(minutes: 35)),
      ),
    ];
  }
}
