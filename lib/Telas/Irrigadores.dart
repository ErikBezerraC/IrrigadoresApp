import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:irrigadorapp/Telas/config/config_irrigador.dart';
import 'package:irrigadorapp/Provider/irrigadores_provider.dart';
import 'package:irrigadorapp/domain/irrigador.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';


class Irrigadores extends StatefulWidget {
  const Irrigadores({super.key});

  @override
  State<Irrigadores> createState() => _IrrigadoresState();
}

class _IrrigadoresState extends State<Irrigadores> {

  Future<void> _abrirConfig({Irrigador? existente}) async {
    final resultado = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ConfigIrrigador(irrigadorExistente: existente),
      ),
    );
    if (resultado == null) return;


    final provider = context.read<IrrigadoresProvider>();


    if (existente == null) {
      provider.adicionarIrrigador(
        nome: resultado["nome"],
        tipoFuncionamento: resultado["tipo"],
        horarios: List<TimeOfDay>.from(resultado["horarios"]),
        umidadeLimite: (resultado["umidadeLimite"] as num).toDouble(),
        icon: resultado["icon"],
      );
    } else {
      existente.nome = resultado["nome"];
      existente.tipoFuncionamento = resultado["tipo"];
      existente.horarios = List<TimeOfDay>.from(resultado["horarios"]);
      existente.umidadeLimite = (resultado["umidadeLimite"] as num).toDouble();
      existente.icon = resultado["icon"];
      provider.atualizarIrrigador(existente);
    }
  }


  String _formatarUltima(DateTime? d) {
    if (d == null) return "Nunca irrigado";
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} "
        "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IrrigadoresProvider>();
    final irrigadores = provider.irrigadores;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff87a277),
        title: Center(
          child: Container(
            width: 350,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xffa5c994),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Center(
              child: Text(
                "IrrigaLegal",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      backgroundColor: const Color(0xff87a277),
      body: irrigadores.isEmpty
          ? const Center(
        child: Text(
          "Nenhum irrigador configurado.\nToque em + para adicionar.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 18,fontWeight: FontWeight.bold),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: irrigadores.length,
        itemBuilder: (_, i) => _cardIrrigador(irrigadores[i], provider.umidadeGlobal),
      ),
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: FloatingActionButton(
          onPressed: () => _abrirConfig(),
          backgroundColor: Colors.white,
          child: const Icon(Icons.add, color: Color(0xff6c9358), size: 32),
        ),
      ),
    );
  }


  Widget _cardIrrigador(Irrigador irr, double umidade) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  irr.nome,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color:  Color(0xff66885f),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color:  Color(0xff66885f)),
                onPressed: () => _abrirConfig(existente: irr),
              ),
              IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xff66885f)),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Excluir irrigador?"),
                        content: Text("Deseja excluir ${irr.nome}?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancelar"),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<IrrigadoresProvider>().removerIrrigador(irr.id);
                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Excluir",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ÍCONE À ESQUERDA
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Color(0xff66885f),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        obterIcone(irr.icon),
                        size: 48,
                        color: const Color(0xff66885f),
                      ),
                    ),
                  ),
                ),
              ),


              const SizedBox(width: 40,),


              // INFORMAÇÕES À DIREITA
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Última irrigação:",
                      style: TextStyle(
                        color: Color(0xff66885f),
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      _formatarUltima(irr.ultimaIrrigacao),
                      style: const TextStyle(
                        color: Color(0xff66885f),
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _anelUmidade(umidade),
                        const SizedBox(width: 12),
                        const Text(
                          "Umidade",
                          style: TextStyle(
                            color: Color(0xff66885f),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _anelUmidade(double umidade) {
    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: CircularProgressIndicator(
              value: umidade / 100,
              strokeWidth: 8,
              backgroundColor:  Color(0xff66885f),
              valueColor: AlwaysStoppedAnimation<Color>(
                umidade > 60
                    ? Colors.blue
                    : umidade > 30
                    ? Colors.orange
                    : Colors.red,
              ),
            ),
          ),
          Text(
            "${umidade.toStringAsFixed(0)}%",
            style: const TextStyle(
              color:  Color(0xff66885f),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  IconData obterIcone(String icon) {
    if (icon == "local_florist") {
      return Icons.local_florist;
    } else if (icon == "eco") {
      return Icons.eco;
    } else if (icon == "grass") {
      return Icons.grass;
    } else if (icon == "park") {
      return Icons.park;
    } else if (icon == "forest") {
      return Icons.forest;
    } else if (icon == "yard") {
      return Icons.yard;
    } else if (icon == "spa") {
      return Icons.spa;
    } else if (icon == "filter_vintage") {
      return Icons.filter_vintage;
    } else if (icon == "flowerLotus") {
      return PhosphorIconsRegular.flowerLotus;
    } else if (icon == "flower") {
      return PhosphorIconsRegular.flower;
    } else if (icon == "cactus") {
      return PhosphorIconsRegular.cactus;
    } else if (icon == "pottedPlant") {
      return PhosphorIconsRegular.pottedPlant;
    } else if (icon == "plant") {
      return PhosphorIconsRegular.plant;
    }

    return Icons.local_florist;
  }
}
