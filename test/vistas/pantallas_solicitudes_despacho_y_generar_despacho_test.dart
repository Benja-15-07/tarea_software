
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:proyecto_banco_sangre/logica/enums/tipo_despacho.dart';
import 'package:proyecto_banco_sangre/logica/enums/tipo_sangre.dart';
import 'package:proyecto_banco_sangre/logica/registro_donacion.dart';
import 'package:proyecto_banco_sangre/logica/registro_despacho.dart';
import 'package:proyecto_banco_sangre/logica/registro_solicitud_despacho.dart';

import 'package:proyecto_banco_sangre/vistas/pantalla_solicitudes_despacho.dart';
import 'package:proyecto_banco_sangre/vistas/pantalla_generar_despacho.dart';

void main() {
  final tipoSangre = TipoSangre.values.first;

  late RegistroDonacion registroDonacion;
  late RegistroSolicitudDespacho registroSolicitudDespacho;
  late RegistroDespacho registroDespacho;

  setUp(() {
    //inventario de prueba.
    registroDonacion = RegistroDonacion();

    registroDonacion.ingresarDonacion(
      tipoSangre: tipoSangre,
      volumenDonado: 450,
      fechaDeToma: DateTime(2026, 11, 15),
      rutDonante: 'RUT_VALIDO',
    );

    registroDonacion.ingresarDonacion(
      tipoSangre: tipoSangre,
      volumenDonado: 450,
      fechaDeToma: DateTime(2026, 11, 16),
      rutDonante: 'RUT_VALIDO',
    );

    //registro de solicitudes con IDs controlados.
    final ids = ['SOL-001', 'SOL-002'];
    int indice = 0;

    registroSolicitudDespacho = RegistroSolicitudDespacho(
      registroDonacion: registroDonacion,
      generarId: () => ids[indice++],
    );

    //primera solicitud: urgente.
    registroSolicitudDespacho.ingresarSolicitud(
      unidadesSolicitadas: {tipoSangre: 1},
      tipoDespacho: TipoDespacho.urgente,
      fechaSolicitud: DateTime(2026, 11, 18),
    );

    //segunda solicitud: normal.
    registroSolicitudDespacho.ingresarSolicitud(
      unidadesSolicitadas: {tipoSangre: 1},
      tipoDespacho: TipoDespacho.normal,
      fechaSolicitud: DateTime(2026, 11, 20),
    );

    //ambos registros utilizan el mismo inventario.
    registroDespacho = RegistroDespacho(
      registroDonacion: registroDonacion,
    );
  });

  //construye la pantalla que se va a probar.
  Widget construirPantalla() {
    return MaterialApp(
      home: PantallaSolicitudesDespacho(
        registroSolicitudDespacho: registroSolicitudDespacho,
        registroDespacho: registroDespacho,
      ),
    );
  }

  group('PantallaSolicitudesDespacho', () {

    // TEST 1
    testWidgets(
      'Acceder al detalle de una solicitud de despacho',
      (WidgetTester tester) async {
        await tester.pumpWidget(construirPantalla());

        // Expandir la categoría de despacho urgente.
        await tester.tap(find.text('Despacho urgente'));
        await tester.pumpAndSettle();

        // Seleccionar la primera solicitud.
        await tester.tap(find.text('Solicitud #SOL-001'));
        await tester.pumpAndSettle();

        // Comprobar que se abrió la pantalla de detalle.
        expect(find.byType(PantallaGenerarDespacho), findsOneWidget);

        expect(find.text('Generar despacho'), findsNWidgets(2));
        expect(find.text('Detalle de solicitud'), findsOneWidget);

        // Comprobar que corresponde a la solicitud seleccionada.
        expect(find.text('SOL-001'), findsOneWidget);
      },
    );

    // TEST 2
    testWidgets(
      'Mostrar la información correspondiente a la solicitud seleccionada',
      (WidgetTester tester) async {
        await tester.pumpWidget(construirPantalla());

        // Expandir la categoría de despacho normal.
        await tester.tap(find.text('Despacho normal'));
        await tester.pumpAndSettle();

        // Seleccionar la segunda solicitud.
        await tester.tap(find.text('Solicitud #SOL-002'));
        await tester.pumpAndSettle();

        // Comprobar que se abrió la pantalla de detalle.
        expect(find.byType(PantallaGenerarDespacho), findsOneWidget);

        // Comprobar que se muestra el ID correcto.
        expect(find.text('SOL-002'), findsOneWidget);

        // Comprobar que se muestra el tipo de despacho correcto.
        expect(
          find.text(TipoDespacho.normal.etiqueta),
          findsOneWidget,
        );

        // Comprobar que se muestra la fecha de la solicitud seleccionada.
        expect(
          find.text('20/11/2026 00:00'),
          findsOneWidget,
        );

        // Comprobar que se muestra la cantidad solicitada.
        expect(find.text('1 unidad'), findsOneWidget);

        // Comprobar que no se muestra información de la otra solicitud.
        expect(find.text('SOL-001'), findsNothing);
        expect(find.text('18/11/2026 00:00'), findsNothing);
      },
    );
  });
}
