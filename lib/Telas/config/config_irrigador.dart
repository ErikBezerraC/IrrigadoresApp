import 'package:flutter/material.dart';
import 'package:irrigadorapp/domain/irrigador.dart';

class ConfigIrrigador extends StatefulWidget {
  final Irrigador? irrigadorExistente;

  const ConfigIrrigador({super.key, this.irrigadorExistente});

  @override
  State<ConfigIrrigador> createState() => _ConfigIrrigadorState();
}

class _ConfigIrrigadorState extends State<ConfigIrrigador> {
  final _nomeController = TextEditingController();
  String _tipo = "horario"; // "horario" ou "umidade"
  final List<TimeOfDay> _horarios = [];
  double _umidadeLimite = 30;

  @override
  void initState() {
    super.initState();
    if (widget.irrigadorExistente != null) {
      final i = widget.irrigadorExistente!;
      _nomeController.text = i.nome;
      _tipo = i.tipoFuncionamento;
      _horarios.addAll(i.horarios);
      _umidadeLimite = i.umidadeLimite;
    }
  }

  Future<void> _adicionarHorario() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t != null) {
      setState(() => _horarios.add(t));
    }
  }

  void _confirmar() {
    if (_nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Informe um nome para o irrigador")),
      );
      return;
    }
    if (_tipo == "horario" && _horarios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Defina pelo menos um horário")),
      );
      return;
    }

    final resultado = {
      "nome": _nomeController.text.trim(),
      "tipo": _tipo,
      "horarios": _horarios,
      "umidadeLimite": _umidadeLimite,
    };

    Navigator.pop(context, resultado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff87a277),
      appBar: AppBar(
        backgroundColor: const Color(0xff87a277),
        title: const Text("Configurar Irrigador", style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: TextField(
              controller: _nomeController,
              style: const TextStyle(
                color: Colors.white, // Cor do texto digitado
                fontSize: 16,
                  fontWeight: FontWeight.bold
              ),
              decoration: const InputDecoration(
                labelText: "Nome do irrigador",
                labelStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold
                ),

                // Borda normal
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(
                    color: Colors.white,
                    width: 2.5,
                  ),
                ),

                // Borda quando o campo está selecionado
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(
                    color: Colors.white,
                    width: 3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              children: [
                RadioListTile<String>(
                  activeColor: Colors.white60,
                  title: Text("Por horário",style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold
                  ),),
                  value: "horario",
                  groupValue: _tipo,
                  onChanged: (v) => setState(() => _tipo = v!),
                ),
                RadioListTile<String>(
                  activeColor: Colors.white60,
                  title: const Text("Por umidade",style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold
                  ),),
                  value: "umidade",
                  groupValue: _tipo,
                  onChanged: (v) => setState(() => _tipo = v!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_tipo == "horario")
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Horários de irrigação", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17,color: Colors.white)),
                  const SizedBox(height: 8),
                  ..._horarios.map((h) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.access_time, color: Colors.white70,),
                        title: Text("${h.hour.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')}",style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17,color: Colors.white
                        ),),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => setState(() => _horarios.remove(h)),
                        ),
                      )),
                  TextButton.icon(
                    onPressed: _adicionarHorario,
                    icon: const Icon(Icons.add, color: Colors.white, size: 18,),
                    label: const Text("Adicionar horário",style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17,color: Colors.white
                    ),),
                  ),
                ],
              ),
            ),
          if (_tipo == "umidade")
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Umidade mínima: ${_umidadeLimite.toStringAsFixed(0)}%", style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 17,color: Colors.white
                  ),),
                  Slider(
                    value: _umidadeLimite,

                    min: 0,
                    max: 100,
                    divisions: 100,
                    label: "${_umidadeLimite.toStringAsFixed(0)}%",

                    activeColor: Color(0xff6c9358),
                    inactiveColor: Colors.white,
                    thumbColor: Color(0xff6c9358),

                    onChanged: (v) => setState(() => _umidadeLimite = v),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Ícone", style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18,color: Colors.white
                ),),
                const SizedBox(height: 10,),
                SizedBox(
                  height: 55,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      containerIcon(Icons.local_florist),
                      SizedBox(width: 10),
                      containerIcon(Icons.eco),
                      SizedBox(width: 10),
                      containerIcon(Icons.grass),
                      SizedBox(width: 10),
                      containerIcon(Icons.park),
                      SizedBox(width: 10),
                      containerIcon(Icons.forest),
                      SizedBox(width: 10),
                      containerIcon(Icons.yard),
                      SizedBox(width: 10),
                      containerIcon(Icons.spa),
                      SizedBox(width: 10),
                      containerIcon(Icons.filter_vintage),
                      SizedBox(width: 10),
                      containerIcon(Icons.water_drop),
                      SizedBox(width: 10),
                      containerIcon(Icons.water),
                      SizedBox(width: 10),
                      containerIcon(Icons.energy_savings_leaf),
                      SizedBox(width: 10),
                      containerIcon(Icons.nature),
                      SizedBox(width: 10),
                      containerIcon(Icons.nature_people),
                      SizedBox(width: 10),
                      containerIcon(Icons.compost),
                      SizedBox(width: 10),
                      containerIcon(Icons.agriculture),
                      SizedBox(width: 10),
                      containerIcon(Icons.wb_sunny),
                    ],
                  ),
                ),
              ],
            )
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _confirmar,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff6c9358),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text("Confirmar", style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffa5c994),
          borderRadius: BorderRadius.circular(15),
        ),
        child: child,
      );
}

Widget containerIcon(IconData icons) {
  return Container(
    decoration: BoxDecoration(
      border: Border.all(
        color: Colors.white,
        width: 3,
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: IconButton(
      onPressed: () {

      },
      icon: Icon(
        icons,
        color: Colors.white,
        size: 35,
      ),
    ),
  );
}
