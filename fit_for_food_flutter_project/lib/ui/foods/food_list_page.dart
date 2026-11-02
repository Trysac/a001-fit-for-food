import 'dart:async';
import 'package:fit_for_food_flutter_project/models/food_item.dart';
import 'package:fit_for_food_flutter_project/models/food_consumption.dart';
import 'package:fit_for_food_flutter_project/ui/foods/search_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:http/http.dart' as http;
// SERVICIO: Hacer peticiones HTTP
import 'dart:convert';
import 'package:fit_for_food_flutter_project/data/backend_config.dart';

class ListadoAlimentos extends StatefulWidget {
  const ListadoAlimentos({super.key});

  @override
  ListadoAlimentosState createState() => ListadoAlimentosState();
}

class ListadoAlimentosState extends State<ListadoAlimentos> {
/*  
  -----------------SERVICES - CARGAR ALIMENTOS----------------------
   NOTA: Luego se optimizará para trabajarlo separado

   GET: LISTAR ALIMENTOS
*/
  final String _baseUrl = BackendConfig.databaseHost;
  final List<Alimentos> _listAlimentos = [];

  Future<List<Alimentos>> _listarAlimentos() async {
    Uri uri = Uri.https(_baseUrl, 'alimentos.json');
    final response = await http.get(uri);
    final Map<String, dynamic> alimentosMap = json.decode(response.body);
    //Imprimir Json
    debugPrint('PAGE/LISTADO ALIMENTO: cargar alimentos');
    alimentosMap.forEach((key, value) {
      final temp = Alimentos.fromMap(value);
      temp.id = key;
      _listAlimentos.add(temp);
    });
    return _listAlimentos;
  }

/*
  INICIO SERVICES_REGISTRAR ALIMENTO --------------------------------------------------------------
   NOTA: Luego se optimizará el código para trabajarlo separado
   POST: REGISTRAR CONSUMO
*/
  // Funciones para leer del flutter secure Storage
  final _storage = FlutterSecureStorage();
  Future<String> readToken() async {
    return await _storage.read(key: 'token') ?? '';
  }

  Future<String> readId() async {
    return await _storage.read(key: 'idusuario') ?? '';
  }

  Future _registrarConsumo(ConsumoAlimentos consumo) async {
    String idusuario = await readId();

    final String baseUrl = BackendConfig.databaseHost;
    final url = Uri.https(baseUrl, 'usuarios/$idusuario/consumo.json',
        {'auth': await _storage.read(key: 'token') ?? ''});

    final response = await http.post(url, body: consumo.toJson());
    final decodedData = json.decode(response.body);
    debugPrint('PAGE/LISTADO ALIMENTO: registrar consumo de alimento');
    debugPrint(decodedData);
    consumo.id = decodedData['name'];
    return consumo.id!;
  }
//FIN SERVICES_REGISTRAR ALIMENTO -----------------------------------------------------------

  //USADOS PARA EL LISTADO DE ALIMENTOS
  late List<Alimentos> _alimentos = [];
  String query = '';
  final List<Alimentos> _dataAlimentos = [];

  // INIT STATE
  @override
  void initState() {
    super.initState();
    _listarAlimentos().then((value) {
      setState(() {
        _dataAlimentos.addAll(value);
        debugPrint('PAGE/LISTADO ALIMENTO: dataAlimento');
        debugPrint('$_dataAlimentos');
        _alimentos = _dataAlimentos;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          buildSearch(),
          Expanded(
            child: ListView.builder(
              itemCount: _alimentos.length,
              itemBuilder: (context, index) {
                final alimento = _alimentos[index];

                return buildFood(alimento);
              },
            ),
          ),
        ],
      ),
    );
  }

  // BUSCADOR_GENERAL-------------------------------------------------------------------------
  Widget buildSearch() => SearchWidget(
        text: query,
        hintText: 'Buscar',
        onChanged: searchFood,
      );
  // BUSCADOR_COMIDA -------------------------------------------------------------------------
  void searchFood(String query) {
    final alimentos = _dataAlimentos.where((alimento) {
      final nombreAlimento = alimento.nombre.toLowerCase();
      //final caloriasAlimento = alimento.calorias.toLowerCase();
      final tipoAlimento = alimento.tipo.toLowerCase();
      final palabraBuscar = query.toLowerCase();
      debugPrint('buscando');
      return nombreAlimento.contains(palabraBuscar) ||
          tipoAlimento.contains(palabraBuscar);
    }).toList();

    setState(() {
      this.query = query;
      _alimentos = alimentos;
    });
  }

// LISTADO DE ALIMENTOS.-----------------------------------------------------------------------
  Widget buildFood(Alimentos dataAlimento) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 7),
      child: ListTile(
        leading: Image.network(
          dataAlimento.imagen,
          fit: BoxFit.cover,
          width: 50,
          height: 50,
        ),
        title: Text(dataAlimento.nombre),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('${dataAlimento.tipo} - ${(dataAlimento.medida)} '),
              if (dataAlimento.tipo == 'Bebida')
                Text('mililitros')
              else
                Text('gramos')
            ]),
            Text('${dataAlimento.calorias} calorías'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            /*Text(
                "0",
                style: TextStyle(color: Colors.grey),
              )*/
            Icon(Icons.add),
          ],
        ),
        onTap: () {
          debugPrint('PAGE/LISTADO: alimento presionado');
          _mostrarAlert(dataAlimento);
        },
      ),
    );
  }

  //  DIALOG DE REGISTRO DE ALIMENTOS -----------------------------------------------------------
  void _mostrarAlert(Alimentos alimento) {
    bool firstClick = true;
    //LISTADO COMBO BOX
    List<String> horarioAlimento = ['Otros', 'Desayuno', 'Almuerzo', 'Cena'];
    String horarioSeleccionado = 'Otros';
    // COMBO BOX para registro de alimento (desayuno - almuerzo - cena)
    List<DropdownMenuItem<String>> getHorarioDropdown() {
      List<DropdownMenuItem<String>> listaHorario = [];
      for (var horario in horarioAlimento) {
        listaHorario
            .add(DropdownMenuItem(value: horario, child: Text(horario)));
      }
      return listaHorario;
    }

    // DIALOG como tal
    showDialog(
        //Contexto de la página
        context: context,
        //Cerrar ventana desde afuera
        barrierDismissible: true,
        //Función encargada de crear el dialog
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                  //Redondear borde
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: Text('Registrar consumo de alimento'),
                  content: Column(
                    //Ajustar altura de la columna
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                          'Se registrará el consumo de ${alimento.medida} de ${alimento.nombre}'),
                      //Logo de flutter
                      SizedBox(height: 20),
                      Image(image: NetworkImage(alimento.imagen), height: 100),
                      SizedBox(height: 20),

                      // Seleccionar listado de alimentos -------
                      // Texto
                      Row(children: [
                        Text('Seleccionar horario de registro'),
                        SizedBox(width: 5),
                        Icon(Icons.watch_later_outlined),
                      ]),
                      SizedBox(height: 10),
                      // Combobox (dropdown) horario ............
                      Row(children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration: const ShapeDecoration(
                              color: Colors.white30,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                    width: 1.0,
                                    style: BorderStyle.solid,
                                    color: Colors.green),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(15.0)),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0, vertical: 0.0),
                              child: DropdownButton(
                                iconSize: 45,
                                iconEnabledColor: Colors.green,
                                isExpanded: true,
                                value: horarioSeleccionado,
                                items: getHorarioDropdown(),
                                onChanged: (opt) {
                                  debugPrint(opt);
                                  setState(() {
                                    horarioSeleccionado = opt.toString();
                                    //TODO: Agregar guardado de horario --------------
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ],
                  ),
                  // ACTION - GUARDAR CONSUMO DE ALIMENTO---------------------------------
                  actions: [
                    //Botones de texto
                    TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('Cancelar')),
                    TextButton(
                        onPressed: () async {
                          if (firstClick) {
                            firstClick = false;
                            await _registrarConsumo(ConsumoAlimentos(
                                calorias: alimento.calorias,
                                day: DateTime.now().day,
                                horario: horarioSeleccionado,
                                imagen: alimento.imagen,
                                medida: alimento.medida,
                                month: DateTime.now().month,
                                nombre: alimento.nombre,
                                tipo: alimento.tipo,
                                year: DateTime.now().year));

                            // PRINT para verificar valores que se registraron en el consumo
                            debugPrint('calorías: ${alimento.calorias}');
                            debugPrint('día: ${DateTime.now().day}');
                            debugPrint('horario: $horarioSeleccionado');
                            debugPrint('medida: ${alimento.medida}');
                            debugPrint('mes: ${DateTime.now().month}');
                            debugPrint('nombre: ${alimento.nombre}');
                            debugPrint('tipo: ${alimento.tipo}');
                            debugPrint('año: ${DateTime.now().year}');

                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                          } else {}
                        },
                        child: Text('Aceptar'))
                  ]);
            },
          );
        });
  }
}
