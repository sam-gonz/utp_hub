# UTP Hub — Cuaderno de campus

Preferencias confirmadas: minimalismo; priorizar pendientes, clase actual y siguiente; tema automático con selección manual.

## Dirección

Interfaz de agenda universitaria. Superficies opacas, márgenes de 20 px, tarjetas de 18 px, divisores finos. Sin malla ambiental, reflejos, desenfoque ni gradientes decorativos. Navegación inferior persistente con etiquetas.

El inicio sigue el orden: fecha y título → pendientes ordenados por entrega (máximo dos para mantener las clases a la vista) → clase actual y siguiente → cuentas → acciones auxiliares. Índice, saldo y expediente permanecen en Kardex. Las clases indican que proceden del horario local.

## Paleta semántica

| Rol | Claro | Oscuro |
| --- | --- | --- |
| Fondo | #F5F7FA | #101A23 |
| Tarjeta | #FFFFFF | #182632 |
| Texto principal | #172A3A | #EDF3F8 |
| Texto secundario | #526678 | #B4C3D0 |
| Texto auxiliar | #617386 | #A4B5C4 |
| Azul pizarra | #365F7D | #A7C9E3 |
| Fondo de énfasis | #E8F0F6 | #263F52 |
| Aviso | #875619 / #FBF1DE | #F2CC87 / #403522 |
| Vencida | #A33730 / #FBECEB | #F7ACA6 / #432B2E |
| Éxito | #296A5A / #E9F4EF | #99D1C5 / #203E39 |

## Tipografía

Open Sans regular, semibold y bold, incluida con licencia Apache 2.0 en assets/fonts. Título principal 30/36, títulos de sección 15–20, cuerpo 14–16, metadatos 12. El contenido de las nuevas tarjetas puede crecer sin truncar títulos. Los textos existentes comparten la familia HubSans.

## Comportamiento y accesibilidad

- Automático por defecto; Claro y Oscuro se guardan. Conservar la elección explícita de la versión anterior.
- Responder a cambios de brillo del sistema cuando está seleccionado Automático.
- Controles nuevos de al menos 48 dp. Botones semánticos, foco y etiquetas de navegación.
- La siguiente clase cruza al siguiente día o semana. El final de una clase no cuenta como clase en curso.
- Recalcular el horario cada 30 segundos mientras el inicio está montado.
- Mostrar pendiente de conexión y detalles expandibles; no presentar ausencia de datos como una consulta exitosa.
- Respetar movimiento reducido en la transición de pestañas.

## Uso de skills

Se consultó ui-ux-pro-max para dirección y Flutter. Las dos búsquedas completas devolvieron patrones de landing comercial que no correspondían a la app; se descartó esa composición. La recomendación de Minimalism & Swiss Style sí corresponde a dashboards. Esta especificación adapta esos principios al contexto del estudiante y a la paleta autorizada. frontend-design orienta la jerarquía y la consistencia de componentes.
