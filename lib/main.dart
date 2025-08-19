import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: WeatherApp(),
    );
  }
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  final TextEditingController _cidadeController = TextEditingController();
  String _temperatura = '';
  String _condicao = '';
  String _cidade = '';
  String _erro = '';
  bool _carregando = false;

  void buscarClima() async {
    final cidade = _cidadeController.text.trim();
    
    if (cidade.isEmpty) {
      setState(() {
        _erro = 'Por favor, digite o nome de uma cidade';
        _temperatura = '';
        _condicao = '';
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = '';
      _temperatura = '';
      _condicao = '';
    });

    // SUA CHAVE API AQUI - substitua pela sua chave real
    const apiKey = 'b33c614ba51c4c0985e220328252102';
    final url = Uri.parse(
      'https://api.weatherapi.com/v1/current.json?key=$apiKey&q=$cidade&lang=pt',
    );

    try {
      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);
        final temp = dados['current']['temp_c'];
        final condicao = dados['current']['condition']['text'];
        final nomeCidade = dados['location']['name'];
        
        setState(() {
          _temperatura = '$temp°C';
          _condicao = condicao;
          _cidade = nomeCidade;
          _erro = '';
        });
        
        debugPrint('Cidade: $nomeCidade Temperatura: $temp°C, Condição: $condicao');
      } else {
        setState(() {
          _erro = 'Cidade não encontrada. Verifique o nome e tente novamente.';
          _temperatura = '';
          _condicao = '';
        });
        
        if(kDebugMode){
          print('Erro na requisição: ${resposta.statusCode}');
        }
      }
    } catch (e) {
      setState(() {
        _erro = 'Erro de conexão. Verifique sua internet.';
        _temperatura = '';
        _condicao = '';
      });
      
      if(kDebugMode){
        print('Erro: $e');
      }
    } finally {
      setState(() {
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultar Clima'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _cidadeController,
              decoration: InputDecoration(
                labelText: 'Digite o nome da cidade',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (_) => buscarClima(),
            ),
            
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: _carregando ? null : buscarClima,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _carregando 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Buscar Clima', style: TextStyle(fontSize: 18)),
            ),
            
            const SizedBox(height: 30),
            
            if (_carregando)
              const CircularProgressIndicator(),
              
            if (_erro.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _erro,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            
            if (_temperatura.isNotEmpty && _condicao.isNotEmpty)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        _cidade,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _temperatura,
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _condicao,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 10),
                      Icon(
                        _condicao.toLowerCase().contains('sol') 
                            ? Icons.wb_sunny
                            : _condicao.toLowerCase().contains('chuva')
                                ? Icons.umbrella
                                : Icons.cloud,
                        size: 50,
                        color: Colors.blue,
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

  @override
  void dispose() {
    _cidadeController.dispose();
    super.dispose();
  }
}