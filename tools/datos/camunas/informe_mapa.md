# Camuñas — informe del mapa horneado

Generado por `tools/revisa_mapa.py` a partir de `godot/data/camunas/map.json`. Coordenadas de juego en metros: x al este, z al sur, origen en la puerta del ayuntamiento (lat 39.427665, lon -3.459600).

## Tamaño

- Mapa (`bounds`): x -1500 a 1950, z -1800 a 1500 → **3450 × 3300 m**.
- Casco urbano (manzanas a menos de 70 m unas de otras): x -450 a 907, z -761 a 437 → **1356 × 1198 m**, centro en (228, -162). El ayuntamiento queda al suroeste del centro.
- Relieve: rejilla de 299 × 286 cotas cada 12 m, de -9.8 a 67.4 m sobre la puerta del ayuntamiento (factor ×1 sobre el real).

## Recuentos

| | Camuñas | referencia (Madridejos) |
|---|---|---|
| nodos | 1443 | 3222 |
| tramos de calle | 229 | 665 |
| — de coches (k 0) | 179 | 516 |
| — caminos de tierra (k 1) | 49 | 91 |
| — peatonales (k 2) | 1 | 58 |
| — de sentido único | 39 | 209 |
| calles con nombre | 99 | 220 |
| km de calles y caminos | 60.2 | 134.7 |
| edificios del Catastro dentro del mapa | 1437 |  |
| partes de edificio levantadas (tejados) | 4361 | 4726 |
| — a dos aguas / planos | 2164 / 2197 | 1734 / 2992 |
| muros dibujados | 13874 | 13921 |
| manzanas (contornos) | 490 | 1461 |
| casas a mano (`houses`) | 1 | 4775 |
| árboles | 23707 | 13372 |
| — olivos | 23684 | 13010 |
| parcelas: viñas / olivares / labor / parques / pistas / agua | 140 / 64 / 10 / 2 / 1 / 0 | 102 / 70 / 53 / 57 / 8 / 9 |
| lugares con nombre (`pois`) | 24 | 63 |

## Claves de `map.json` respecto a la referencia

Están todas las claves de la referencia, con el mismo tipo. **Vacías aquí y con contenido en Madridejos** (33): `aceras`, `almazara`, `calasanz`, `caridad`, `colegio`, `coop`, `correos`, `cristobal`, `cristoprado`, `cuartel`, `cuevas`, `cultura`, `estacion`, `garages`, `looks`, `masahorro`, `mercamona`, `merkocarry`, `molino`, `noche`, `petril`, `polideportivo`, `puente`, `residencia`, `rize`, `salud`, `santaana`, `sebastian`, `sorpasso`, `toros`, `townhall`, `travesia`, `veterinario`.

- Los marcos de lugares hechos a mano van como `{}` («no está en este pueblo»), incluido `townhall`: el ayuntamiento es un edificio automático más y el origen (0, 0) es su puerta.
- `walls` y `wall_y` tienen **7** listas (7 estilos de fachada + `looks`, que va vacío); en Madridejos son 9.
- `houses` trae 1 casas hechas a mano (abajo): el mapa no dibuja ni sus muros ni su tejado, las dibuja el juego con su línea de `casas_calles.gd`.
- `towers` va vacío: no se inventa ningún campanario.

## Lugares hechos a mano (marcos propios del pueblo)

Los construyen scripts del juego; el mapa les dice dónde. Un punto del rectángulo de un marco es `o + s·u + t·v`, con `s` de 0 a `len` y `t` de 0 a `wid`.

- `church`: `rc` "0745106VJ6604N", `o` [46.51, 164.55], `u` [0.9994, -0.0349], `v` [0.0349, 0.9994], `len` 38.74, `wid` 19.97; 3 partes del Catastro (plantas 1, 2, 1)
- `plaza_ryc`: `osm_way` 225985585; contorno de 20 puntos
- `reloj`: `osm_way` 300710775, `x` 131.48, `z` 142.57, `side` 4.42, `u` [0.8943, -0.4475]; contorno de 4 puntos

Parcelas que levanta el juego y de las que el mapa no dibuja ni muros ni tejado, pero que siguen siendo manzana (`outlines`, `clr`): `0745106VJ6604N`.

## Casas hechas a mano (`houses`)

El frente va de su extremo izquierdo al derecho mirando la casa desde la calle; «alto» es el de sus muros hasta el alero; «suelo» es la cota a la que se asienta.

| casa | referencia catastral | frente: de (x, z) a (x, z) | largo | alto | suelo | piezas |
|---|---|---|---|---|---|---|
| `cristo_1` | `0845414VJ6604N` | 151.40, 131.42 a 159.65, 127.75 | 9.03 m | 4.6 m | 9.67 | 1 |

## Casa para empezar (candidatas)

Viviendas de dos plantas del Catastro, con solar sencillo y fachada a una calle con nombre, las más cercanas al origen. «Ante la puerta» es un punto en la calle, a 1,2 m de la fachada.

| referencia catastral | año | m² | centro (x, z) | fachada (x, z) | calle | ante la puerta (x, z) | cota |
|---|---|---|---|---|---|---|---|
| `0746205VJ6604N` | 1960 | 95 | 21.7, -7.8 | 17.8, -9.6 (11.3 m) | Calle Grande | 16.6, -10.0 | 0.23 |
| `0746206VJ6604N` | 1980 | 144 | 23.5, 0.5 | 21.5, 5.6 (11.5 m) | Glorieta del Soriano | 20.9, 6.7 | 0.10 |
| `0647902VJ6604N` | 1992 | 122 | -23.5, -11.2 | -24.8, -7.5 (17.4 m) | Calle San Sebastián | -25.4, -6.4 | 0.08 |

## Lugares con nombre (`pois`, de OpenStreetMap)

Los nombres son los reales de OpenStreetMap: los de bares, tiendas, bancos y negocios hay que cambiarlos por ficticios antes de enseñarlos en el juego.

| nombre | tipo | x | z |
|---|---|---|---|
| Caja Rural | bank | 147.2 | -75.6 |
| Unicaja Banco | bank | 105.4 | -79.9 |
| Consultorio Médico de Camuñas | doctors | 3.9 | 91.2 |
| Francisco Sánchez "Francisquete" | fountain | 14.5 | 21.0 |
| Repsol | fuel | -841.7 | -884.8 |
| Sociedad Cooperativa Vinícola La Fe | fuel | -364.0 | -510.1 |
| Consejo Regulador Denominación de Origen Protegida Azafrán de La Mancha | government | 113.3 | -109.6 |
| Centro de Interpretación Pecados y Danzantes | museum | -21.7 | 210.1 |
| Parque Municipal | park | 347.4 | 44.4 |
| Ermita de la Veracruz | place_of_worship | 316.4 | 42.0 |
| Iglesia de Nuestra Señora de la Asunción | place_of_worship | 68.3 | 173.3 |
| Casa de Cultura Federico Fliedner | theatre | 108.6 | -116.5 |
| Reloj Municipal | tower | 130.9 | 142.4 |
| Ayuntamiento de Camuñas | townhall | -9.4 | -4.3 |
| Molino de la Unión | windmill | 547.2 | -195.4 |
| El Cementerio | locality | 1363.0 | 186.9 |
| El Pical | locality | 81.4 | 999.3 |
| El Salobral | locality | -1010.6 | -553.4 |
| La Serna | locality | -1343.4 | -200.0 |
| La Vega | locality | 597.5 | 929.9 |
| Las Tejillas | locality | -1346.7 | 1464.9 |
| Los Cerros | locality | 1546.3 | 890.4 |
| San Cristóbal | locality | 1472.6 | -691.5 |
| Santa Lucía | locality | -469.6 | 884.5 |

## Carreteras que salen del mapa

| vía | tipo | nombre | borde | cruza en (x, z) | sentido único |
|---|---|---|---|---|---|
| CM-4133 | secondary | — | E | 1950, -111 | no |
| CM-4133 | secondary | — | O | -1500, -1132 | no |
| CM-42 | motorway | — | O | -1500, 25 | sí |
| CM-42 | motorway | — | O | -1500, -9 | sí |
| CM-42 | motorway | — | S | -27, 1500 | sí |
| CM-42 | motorway | — | S | 9, 1500 | sí |
| TO-3182 | tertiary | — | S | 1148, 1500 | no |
| unclassified | unclassified | — | O | -1500, 1437 | no |

Destinos que OpenStreetMap pone en los carteles de los enlaces: CM-42 / A-4 → Camuñas, Toledo; CM-42 / A-4 → Toledo; CM-42 → Alcázar de San Juan, Tomelloso; TO-3182 → Herencia; motorway_link → Camuñas; tertiary → Camuñas.

## Ríos y arroyos (OpenStreetMap)

`map.json` no tiene ríos (el formato solo conoce el agua de las piscinas, `areas` k 5): no se dibujan. Para saber dónde están:

- Río Amarguillo: 4037 m dentro del mapa; pasa a 323 m del ayuntamiento, por (-100, 307).

## Calles con nombre (99)

Avenida de Castilla-La Mancha, Avenida de la Constitución, Avenida del Progreso, Calle Alcázar, Calle Antonio García Moreno, Calle Antonio Machado, Calle Ceniza, Calle Cerrillo de la Suela, Calle Cervantes, Calle Charco, Calle Ciudad de Coconia, Calle Codo, Calle Concordia, Calle Coro Villamudria, Calle Corta, Calle Cristo, Calle Cuartel, Calle Cuesta de la Iglesia, Calle Cuesta del Castaño, Calle Dalí, Calle Daoíz, Calle Depósito, Calle Doctor Castroviejo, Calle Doctor Fleming, Calle Dolores Camacho, Calle Don Quijote, Calle El Greco, Calle Emilio Martín Benito, Calle Empedrada, Calle Esperanza, Calle Florentino Iznaola, Calle Francisco Quiñónez, Calle Francisquete, Calle General Castaños, Calle Goya, Calle Grande, Calle Hongo, Calle Horno, Calle Héroes del Dos de Mayo, Calle Imperial, Calle Isaac Consuegra, Calle José María Gómez, Calle José Romero, Calle José Simeón Oliva, Calle Juan Sebastián Elcano, Calle Libertad, Calle Los Colegios, Calle Los Membrillos, Calle Madrid, Calle Maestro Don Julián, Calle Magallanes, Calle María Vicenta, Calle Matadero, Calle Membrillo, Calle Miguel Hernández, Calle Miguel de Unamuno, Calle Molino, Calle Moreno Nieto, Calle Máximo Ovelar, Calle Norte, Calle Nueva, Calle Pajares, Calle Palma, Calle Pensamiento, Calle Picasso, Calle Pozo Nuevo, Calle Pósito, Calle Rojo Gallego, Calle Salitrera, Calle San Sebastián, Calle Sancho Panza, Calle Tembleque, Calle Teniente Ruiz, Calle Tercia, Calle Toledillo, Calle Triunfo, Calle Valentín Almansa, Calle Valverde, Calle Veracruz, Calle de la Guindalera, Calle de las Viñas, Calle del Carmen, Calle del Cerro de la Horca, Calle las Eras, Camino Bajo de Villafranca a Camuñas, Camino de Camuñas a Villacañas, Camino de Madridejos a Alcázar de San Juan, Camino del Cerro Gallego, Carril de la Cañada Gonzalo, Cuesta de San Cristóbal, Glorieta del Soriano, Plaza Vieja, Plaza de España, Plaza del Arenal, Travesía Empedrada, Travesía Hongo, Travesía Triunfo, Travesía Veracruz, Travesía de Castilla-La Mancha.
