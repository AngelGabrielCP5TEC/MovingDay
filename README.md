# MovingDay

## Documentación técnica del proyecto

**Motor:** Godot Engine 4.x; el proyecto declara la característica `4.7`  
**Lenguaje de programación:** GDScript  
**Tipo de proyecto:** Videojuego 3D  
**Perspectiva:** Primera persona

---

# Índice

1. [Descripción del proyecto](#1-descripción-del-proyecto)
2. [Concepto y funcionamiento](#2-concepto-y-funcionamiento)
3. [Objetivos del proyecto](#3-objetivos-del-proyecto)
4. [Tecnologías y herramientas](#4-tecnologías-y-herramientas)
5. [Arquitectura general](#5-arquitectura-general)
6. [Principios de diseño](#6-principios-de-diseño)
7. [Estado actual de la implementación](#estado-actual-de-la-implementación)
8. [Limitaciones conocidas](#limitaciones-conocidas)

---

# Estado actual de la implementación

El proyecto contiene una demostración jugable basada en físicas, pero todavía no tiene una escena principal definida mediante `application/run/main_scene` en `project.godot`.

La escena más completa disponible es `Scenes/Enviroment/Test2.tscn`. También existe la escena base de pruebas `Scenes/Enviroment/TestEnviroment.tscn`.

### Implementado

- Movimiento y salto en primera persona.
- Captura del ratón y Escape para liberar el cursor.
- Raycast de detección de objetos.
- Recogida de objetos mientras se mantiene pulsado el botón izquierdo.
- Transporte físico mediante fuerzas y corrección rotacional.
- Excepción de colisión con el jugador durante la sujeción.
- Liberación automática por distancia máxima o pérdida del foco.
- Zonas de entrega configurables.
- Contabilización del progreso de entrega.
- HUD para el objeto seleccionado, la interacción y el progreso.
- Objetos concretos: caja, hamburguesa y botella de kétchup.
- Food truck, señalización, banco y muro de prueba.

### Pendiente o incompleto

- No existe una escena principal configurada para iniciar el juego con `Play`.
- No existen escenas `GeneralHUD` ni `PlayerHUD` aunque están mencionadas en documentación anterior.
- `hold_distance` está declarado en `ObjectM.gd`, pero el transporte usa el punto fijo `HoldPoint` y `max_hold_distance` del controlador.
- En `Test2.tscn`, una instancia de hamburguesa sobrescribe su `object_name` a `Burger22`, por lo que deja de coincidir con el nombre usado por los scripts.
- Los nombres de carpeta `Enviroment` y `FoodTrock` forman parte del estado actual del proyecto y son grafías distintas de sus nombres conceptuales.

# Limitaciones conocidas

- Godot no tiene información de una versión menor exacta del editor almacenada en el proyecto; `project.godot` declara únicamente la versión de características `4.7`.
- El README describe objetivos futuros y estructura prevista además de funcionalidades implementadas; ambos estados deben distinguirse al ampliar el proyecto.
- `ObjectM.gd` declara el control abstracto con `@abstract`; las clases concretas implementan `configure_object()`.
- El HUD no incluye todavía estadísticas del jugador ni mensajes generales independientes.

---

# 1. Descripción del proyecto

**MovingDay** es un videojuego 3D desarrollado en Godot Engine en el que el jugador interactúa con diferentes objetos físicos dentro de un entorno de trabajo.

El concepto del proyecto ha evolucionado hacia un puesto de hamburguesas instalado en un camión de comida rápida (*food truck*).

El jugador podrá manipular diferentes objetos, transportarlos y colocarlos en áreas específicas del entorno. Entre los objetos contemplados se encuentran hamburguesas, cajas y otros elementos que podrán incorporarse posteriormente.

El proyecto utiliza las físicas de Godot para representar el comportamiento de los objetos durante su manipulación. Por tanto, los objetos no se desplazan simplemente siguiendo la cámara del jugador: conservan su comportamiento físico, pueden recibir impactos y reaccionan a las colisiones con el entorno.

La arquitectura está diseñada para permitir la incorporación progresiva de nuevos objetos, áreas de trabajo, interacciones y elementos de interfaz sin tener que reconstruir los sistemas existentes.

## 1.1. Concepto visual

El entorno representa un puesto de comida rápida instalado en un camión.

La temática de las hamburguesas se refleja tanto en los modelos 3D como en la organización de las zonas de trabajo.

Entre los elementos previstos se encuentran:

- Mostradores y superficies de trabajo.
- Áreas para colocar hamburguesas.
- Espacios de almacenamiento para cajas.
- Diferentes objetos manipulables.
- Zonas destinadas a detectar y contabilizar objetos.
- Elementos propios de un puesto de comida rápida.

La organización del escenario debe permitir que cada superficie tenga una función concreta.

Por ejemplo, una zona destinada a hamburguesas no debería contabilizar una caja colocada sobre ella.

---

# 2. Concepto y funcionamiento

La mecánica principal gira alrededor de la interacción física con objetos del entorno.

## 2.1. Movimiento del jugador

El jugador controla un personaje en primera persona mediante una cámara.

El sistema de movimiento permite:

- Desplazarse hacia delante y atrás.
- Desplazarse lateralmente.
- Saltar.
- Orientar la cámara mediante el ratón.

La lógica de movimiento se encuentra separada de los sistemas de interacción y manipulación de objetos.

## 2.2. Detección de objetos

La cámara dispone de un sistema de detección mediante `RayCast3D`.

Este rayo permite identificar los objetos que se encuentran delante del jugador y determinar si pueden ser seleccionados.

Los objetos manipulables utilizan la clase base `ObjectM`, lo que permite reconocerlos mediante una clase común sin necesidad de conocer cada implementación concreta.

## 2.3. Recogida y transporte

El jugador puede sujetar un objeto manteniendo pulsado el botón izquierdo del ratón.

El objeto sigue un punto de referencia situado delante de la cámara, denominado `HoldPoint`.

El transporte utiliza fuerzas físicas para aproximar el objeto a dicho punto.

Esto permite conservar las colisiones con el entorno y mantener el comportamiento de un cuerpo físico.

Características del sistema:

- Solo se puede sujetar un objeto a la vez.
- Mantener pulsado el botón de interacción permite sujetarlo.
- Soltar el botón libera el objeto.
- El objeto puede colisionar con el entorno mientras está sujeto.
- Existe una distancia máxima de transporte.
- Si se pierde el foco de la ventana, el objeto se libera.
- El sistema controla la orientación del objeto mediante un mecanismo de corrección rotacional.

La implementación utiliza fuerzas y control físico, no una vinculación directa del objeto a la cámara.

## 2.4. Áreas de detección

El entorno puede contener áreas destinadas a detectar objetos físicos.

Estas áreas utilizan la clase reutilizable `ObjectArea`.

Cada área puede configurar qué objetos acepta mediante sus nombres (`object_name`).

Ejemplos:

| Área | Objetos aceptados |
|---|---|
| Área de hamburguesas | Burger |
| Almacenamiento de cajas | Box |
| Área general | Los nombres configurados en su lista |

Cuando un objeto válido entra o sale de un área, el sistema emite señales para que otros componentes puedan reaccionar.

Esto permite separar la detección física de la funcionalidad específica de cada área.

## 2.5. Entrega y contabilización

El proyecto dispone de un sistema de entrega compuesto por:

- `DeliveryZone`: gestiona la entrega y reversión de objetos.
- `DeliveryManager`: controla el progreso general de entrega.
- `ObjectArea`: proporciona la detección y el filtrado de objetos.

Cuando un objeto válido entra en la zona de entrega, puede marcarse como entregado.

Cuando sale, el estado de entrega puede revertirse.

El sistema comunica los cambios mediante señales para mantener actualizado el progreso y la interfaz.

## 2.6. Interfaz de usuario

El HUD está organizado en diferentes secciones independientes.

La intención es evitar que toda la interfaz dependa de un único script o de una única escena.

Las secciones implementadas son:

- `ObjectHUD`: información del objeto detectado o transportado.
- `EnviromentHUD`: progreso y estado general del entorno.
- `InteractionHUD`: indicaciones de las acciones disponibles.

No existen todavía escenas o scripts llamados `GeneralHUD`, `PlayerHUD` ni `EnvironmentHUD`; `EnviromentHUD` es el nombre real usado por la implementación.

La comunicación entre los sistemas del juego y las interfaces se centraliza mediante `HUDController`.

---

# 3. Objetivos del proyecto

Los principales objetivos técnicos son los siguientes:

1. Construir un entorno tridimensional interactivo.
2. Implementar un sistema de movimiento en primera persona.
3. Permitir detectar y seleccionar objetos.
4. Implementar la recogida y liberación de objetos mediante físicas.
5. Gestionar diferentes tipos de objetos manipulables.
6. Controlar las colisiones entre jugador, objetos y escenario.
7. Crear áreas configurables que detecten tipos específicos de objetos.
8. Gestionar entregas y contabilización de objetos.
9. Implementar una interfaz modular y escalable.
10. Incorporar modelos 3D, materiales, texturas y animaciones.
11. Utilizar shaders para añadir efectos visuales.
12. Mantener una arquitectura que permita ampliar el proyecto sin acoplar innecesariamente sus sistemas.

---

# 4. Tecnologías y herramientas

## 4.1. Godot Engine

El proyecto está desarrollado utilizando Godot Engine 4.7 o una versión compatible que pueda leer su configuración `4.7`.

Se utilizan principalmente los siguientes elementos del motor:

| Elemento | Utilización |
|---|---|
| `Node3D` | Organización de elementos tridimensionales. |
| `CharacterBody3D` | Control físico del jugador. |
| `RigidBody3D` | Objetos manipulables con físicas. |
| `Area3D` | Detección de cuerpos dentro de regiones. |
| `RayCast3D` | Detección de objetos delante de la cámara. |
| `CollisionShape3D` | Definición de las formas de colisión. |
| `MeshInstance3D` | Representación visual de modelos y geometrías. |
| `Camera3D` | Perspectiva del jugador. |
| `CanvasLayer` | Interfaz gráfica superpuesta al escenario. |
| `Control` | Elementos de interfaz. |
| `Signal` | Comunicación entre sistemas. |
| `StandardMaterial3D` | Materiales de superficies 3D. |

## 4.2. GDScript

GDScript es el lenguaje utilizado para implementar la lógica del videojuego.

Se utiliza para gestionar:

- Movimiento del jugador.
- Interacción con objetos.
- Comportamiento físico.
- Detección de colisiones.
- Sistemas de entrega.
- Comunicación mediante señales.
- Actualización de la interfaz.

## 4.3. Modelos 3D

Los modelos se almacenan dentro de `Assets/Models/`.

Entre los modelos incorporados se encuentra una hamburguesa importada desde formato FBX y utilizada para construir la escena `Burger`.

---

# 5. Arquitectura general

MovingDay utiliza una arquitectura modular basada en la separación de responsabilidades.

Cada sistema tiene una función concreta y se comunica con los demás mediante referencias, métodos y señales.

El objetivo es evitar que un único script tenga que controlar todo el funcionamiento del videojuego.

## 5.1. Sistemas principales

La arquitectura puede dividirse en los siguientes sistemas:

### Player System

Responsable del control del jugador.

Incluye:

- Movimiento.
- Cámara.
- Detección de objetos.
- Punto de sujeción.
- Control de la interacción.

### Object System

Responsable de definir el comportamiento común de los objetos manipulables.

Incluye:

- Clase base `ObjectM`.
- Clases concretas como `Box` y `Burger`.
- Propiedades físicas.
- Transporte.
- Control de orientación.
- Estados de entrega.

### Interaction System

Responsable de gestionar la detección y las interacciones con los objetos.

Incluye:

- `ObjectArea`.
- `DeliveryZone`.
- `HoldController`.

### Delivery System

Responsable del seguimiento de objetos entregados.

Incluye:

- Detección de entregas.
- Reversión de entregas.
- Contabilización del progreso.

### UI System

Responsable de representar información del juego.

Incluye:

- `HUDController`.
- `ObjectHUD`.
- `InteractionHUD`.
- `GeneralHUD` y `PlayerHUD` están previstos, pero todavía no existen implementaciones.

## 5.2. Relación entre sistemas

La relación general entre los componentes es la siguiente:

```text
					MOVINGDAY
						|
		+---------------+---------------+
		|               |               |
	  Player          Objects          UI
		|               |               |
	Camera3D          ObjectM       HUDController
		|               |               |
 InteractionRay     +---+---+       +---+---+
		|            |       |       |       |
 HoldController    Box    Burger  ObjectHUD EnviromentHUD
		|
	 HoldPoint

		Interaction System
				|
		  +-----+------+
		  |            |
	  ObjectArea   DeliveryZone
					   |
				 DeliveryManager
					   |
				 Progress Signals
```

Este esquema representa las responsabilidades generales, no todas las referencias directas entre nodos.

---

# 6. Principios de diseño

Durante el desarrollo se han establecido varios principios para mantener el proyecto organizado.

## 6.1. Separación de responsabilidades

Cada script debe encargarse de una función concreta.

Por ejemplo:

- El jugador controla su movimiento.
- La cámara detecta los objetos.
- `HoldController` gestiona qué objeto está sujeto.
- `ObjectM` controla el comportamiento físico del objeto.
- `ObjectArea` detecta y filtra objetos.
- `DeliveryZone` gestiona las entregas.
- `DeliveryManager` contabiliza el progreso.
- `HUDController` comunica los datos a las interfaces.

## 6.2. Reutilización

Los sistemas genéricos deben poder utilizarse con diferentes objetos y escenas.

Por ejemplo, `ObjectArea` no debe contener comprobaciones específicas para `Burger` o `Box`.

El filtro se configura mediante nombres de objetos desde el Inspector.

Esto permite incorporar nuevos objetos sin modificar el funcionamiento interno del área.

## 6.3. Comunicación mediante señales

Se utilizan señales para notificar acontecimientos entre sistemas.

Por ejemplo:

- Un objeto ha sido detectado.
- Un objeto ha comenzado a sujetarse.
- Un objeto ha sido liberado.
- Un objeto ha sido entregado.
- El progreso de entrega ha cambiado.

Esto permite que los sistemas reaccionen a acontecimientos sin tener que depender directamente de la implementación interna de otros componentes.

## 6.4. Configuración desde el Inspector

Siempre que sea apropiado, los valores que puedan variar entre escenas u objetos se exponen mediante `@export`.

Esto permite configurar propiedades sin modificar el código.

Algunos ejemplos son:

- Masa de los objetos.
- Distancia máxima de sujeción.
- Fuerza de seguimiento.
- Amortiguación.
- Tipos o nombres de objetos aceptados.
- Comportamiento de las zonas de entrega.

## 6.5. Escalabilidad

El proyecto está diseñado para admitir nuevos objetos, áreas de trabajo y funcionalidades.

Por ejemplo, incorporar una nueva clase de objeto no debería obligar a modificar el sistema de recogida ni el sistema general de detección.

La intención es que las nuevas funcionalidades aprovechen los sistemas comunes ya implementados.

# 7. Estructura de carpetas

El proyecto utiliza una organización basada en la separación de recursos según su función.

Esta estructura permite localizar rápidamente los scripts, escenas, modelos, texturas y materiales.

La organización general es la siguiente:

```text
res://
│
├── Assets/
│   ├── Models/
│   │   ├── Enviroment/
│   │   └── ObjectsM/
│   │
│   └── Textures/
│       ├── HUD/
│       └── Objects/
│
├── Scenes/
│   ├── Enviroment/
│   ├── Player/
│   ├── Objects/
│   ├── Interaction/
│   └── UI/
│
├── Scripts/
│   ├── Player/
│   ├── Objects/
│   ├── Interaction/
│   └── UI/
│
└── Materials/
	├── Enviroment/
	├── Objects/
	└── UI/
```

> **Nota:** esta estructura representa la organización establecida para el proyecto. Las carpetas de texturas y materiales son parte de la organización prevista; su contenido se irá completando conforme avance la implementación visual.

## 7.1. Assets/

Contiene los recursos externos utilizados por el videojuego.

Los recursos de esta carpeta no representan necesariamente escenas completas de Godot. Pueden ser modelos, imágenes y otros archivos importados.

### Assets/Models/

Almacena los modelos tridimensionales utilizados en el proyecto.

### Assets/Models/ObjectsM/

Contiene los modelos correspondientes a los objetos manipulables.

Ejemplos:

- Modelo 3D de una hamburguesa.
- Modelos de cajas.
- Otros modelos que se incorporen posteriormente.

Los modelos pueden importarse en formatos compatibles con Godot, como FBX, y utilizarse dentro de escenas propias del proyecto.

### Assets/Textures/

Almacena las imágenes utilizadas como texturas.

Se divide en:

- `HUD/`: texturas utilizadas por la interfaz.
- `Enviroment/`: modelos y recursos del escenario.
- `Objects/`: texturas de los objetos.
- `UI/`: recursos gráficos de la interfaz.

## 7.2. Scenes/

Contiene las escenas del videojuego.

En Godot, una escena es una estructura de nodos que puede representar un objeto, un personaje, una interfaz o un entorno completo.

Las escenas pueden instanciarse dentro de otras escenas para reutilizar funcionalidades.

### Scenes/Enviroment/

Contiene las escenas de los entornos.

Entre ellas se encuentran:

- `TestEnviroment.tscn`: versión base utilizada para probar movimiento, físicas y entrega.
- `Test2.tscn`: escena ampliada con el food truck, botellas, bancos y objetos adicionales.

### Scenes/Player/

Contiene las escenas relacionadas con el jugador.

Entre ellas:

- `Player.tscn`: personaje controlable en primera persona.

### Scenes/Objects/

Contiene las escenas de los objetos manipulables.

Entre ellas:

- `ObjectM.tscn`: escena base de los objetos físicos.
- `Burger.tscn`: escena heredada de `ObjectM` que incorpora el modelo de una hamburguesa.
- `Box.tscn`: escena correspondiente a las cajas.

### Scenes/Interaction/

Contiene las escenas relacionadas con las zonas de detección e interacción.

Entre ellas se encuentra:

- `DeliveryZone.tscn`: área que gestiona la entrega de objetos.

También es la ubicación prevista para las nuevas áreas de trabajo y almacenamiento que se incorporen al entorno.

### Scenes/UI/

Contiene las escenas de la interfaz gráfica.

Entre ellas:

- `HUD.tscn`: interfaz principal.
- `ObjectHUD.tscn`: información de los objetos.
- `EnviromentHUD.tscn`: información del entorno y progreso.
- `InteractionHUD.tscn`: indicaciones de interacción.
- `ActionEntry.tscn`: elemento reutilizable para representar una acción.

## 7.3. Scripts/

Contiene los scripts GDScript que implementan la lógica del videojuego.

Los scripts se organizan por responsabilidad.

### Scripts/Player/

Contiene la lógica relacionada con el jugador y su cámara.

Ejemplos:

- `Player.gd`
- `InteractionController.gd`, asociado al nodo `Camera3D`

### Scripts/Objects/

Contiene la lógica de los objetos manipulables.

Ejemplos:

- `ObjectM.gd`
- `Box.gd`
- `Burger.gd`

### Scripts/Interaction/

Contiene los sistemas encargados de gestionar las interacciones y detecciones.

Ejemplos:

- `HoldController.gd`
- `ObjectArea.gd`
- `DeliveryZone.gd`

### Scripts/UI/

Contiene los scripts de la interfaz gráfica.

Ejemplos:

- `HUDController.gd`
- `ObjectHUD.gd`
- `EnviromentHUD.gd`
- `InteractionHUD.gd`
- `ActionEntry.gd`

## 7.4. Materials/

Contiene los recursos de materiales utilizados por los modelos y superficies del juego.

Se organiza en:

- `Enviroment/`: materiales del escenario.
- `Objects/`: materiales de los objetos.
- `UI/`: materiales destinados a elementos visuales de la interfaz, cuando corresponda.

Los materiales permiten definir propiedades como el color, la textura, la rugosidad y el comportamiento visual de una superficie.

---

# 8. Escenas principales y jerarquías de nodos

Esta sección describe cómo están construidas las escenas principales y qué responsabilidad tiene cada nodo.

Es importante recordar que en Godot una escena puede instanciar otras escenas como hijos. Esto permite reutilizar componentes y mantener separadas sus implementaciones.

## 8.1. TestEnviroment.tscn

Es el escenario utilizado para integrar y probar los sistemas principales del videojuego.

Su estructura general es:

```text
TestEnviroment (Node3D)
│
├── Player
│
├── Ground (StaticBody3D)
│   ├── MeshInstance3D
│   ├── CollisionShape3D
│   ├── ZoneA (MeshInstance3D)
│   └── ZoneB (MeshInstance3D)
│
├── Obstacles (Node3D)
│   └── TestWall (StaticBody3D)
│       ├── MeshInstance3D
│       └── CollisionShape3D
│
├── Boxes (Node3D)
│   ├── Box
│   ├── Box
│   ├── Box
│   └── Box
│
├── DeliveryZone
│
├── DeliveryManager (Node)
│
├── HUD (CanvasLayer)
│
└── DirectionalLight3D
```

La jerarquía representa la composición general del escenario de pruebas. Los nodos y objetos pueden variar conforme evolucione el entorno definitivo del camión de comida rápida.

### TestEnviroment

Nodo raíz de tipo `Node3D`.

Agrupa los elementos que componen el escenario.

### Player

Instancia de `Player.tscn`.

Contiene el personaje controlable y sus sistemas de cámara e interacción.

### Ground

Es un `StaticBody3D` que representa el suelo.

Sus componentes principales son:

- `MeshInstance3D`: representación visual del suelo.
- `CollisionShape3D`: superficie física sobre la que pueden apoyarse los objetos y el jugador.
- `ZoneA` y `ZoneB`: marcadores visuales utilizados durante las pruebas.

### Obstacles

Agrupa los obstáculos del escenario.

El ejemplo utilizado es `TestWall`, un cuerpo estático que permite comprobar el comportamiento de las colisiones durante el transporte de objetos.

### Boxes

Nodo organizador que contiene las instancias de cajas utilizadas para probar las físicas y la interacción.

### DeliveryZone

Instancia de la escena `DeliveryZone.tscn`.

Detecta los objetos admitidos y gestiona su estado de entrega.

### DeliveryManager

Controla la cantidad de objetos entregados y el progreso general.

### HUD

Instancia de la interfaz gráfica.

Muestra la información relevante del jugador, los objetos y el entorno.

### DirectionalLight3D

Proporciona iluminación direccional al escenario.

---

## 8.2. Player.tscn

La escena del jugador utiliza un `CharacterBody3D` como nodo raíz.

Su estructura es:

```text
Player (CharacterBody3D)
│
├── CollisionShape3D
│
└── Head (Node3D)
	│
	└── Camera3D
		│
		├── InteractionRay (RayCast3D)
		│
		├── HoldPoint (Marker3D)
		│
		└── HoldController (Node)
```

### Player

Nodo raíz del personaje.

Su script es `Player.gd`.

Gestiona:

- Movimiento.
- Salto.
- Velocidad.
- Gravedad.
- Rotación horizontal del personaje.
- Entrada del ratón.

### CollisionShape3D

Define la forma de colisión del jugador.

Actualmente utiliza una cápsula (`CapsuleShape3D`).

Permite que el personaje colisione con el suelo y los elementos físicos del escenario.

### Head

Nodo `Node3D` que representa la posición y orientación de la cabeza del jugador.

Separa la rotación vertical de la cámara del movimiento horizontal del personaje.

### Camera3D

Es la cámara en primera persona.

Su script `InteractionController.gd` gestiona la detección de objetos y la interacción.

### InteractionRay

Nodo `RayCast3D` que proyecta un rayo desde la cámara hacia delante.

Permite detectar qué objeto está mirando el jugador.

### HoldPoint

Nodo `Marker3D` que define la posición de referencia a la que debe aproximarse el objeto mientras está sujeto.

No es el padre del objeto transportado.

El objeto conserva su independencia física y utiliza este punto como objetivo para el sistema de seguimiento.

### HoldController

Nodo encargado de gestionar el estado de sujeción.

Utiliza `HoldController.gd`.

Es responsable de:

- Intentar sujetar un objeto.
- Mantener la referencia al objeto sujeto.
- Liberar el objeto.
- Comprobar la distancia máxima de transporte.
- Reaccionar cuando un objeto es entregado y debe liberarse.

---

## 8.3. ObjectM.tscn

`ObjectM.tscn` es la escena base de los objetos manipulables.

Su nodo raíz es un `RigidBody3D`.

Estructura general:

```text
ObjectM (RigidBody3D)
│
└── CollisionShape3D
```

El comportamiento está definido por `ObjectM.gd`.

La escena base proporciona las características comunes que necesitan todos los objetos manipulables.

Entre ellas:

- Identificación mediante `object_name`.
- Dimensiones.
- Masa.
- Parámetros de transporte.
- Control de orientación.
- Estado de sujeción.
- Estado de entrega.

Las escenas concretas heredan de esta escena para reutilizar su comportamiento.

---

## 8.4. Burger.tscn

La hamburguesa es una escena heredada de `ObjectM.tscn`.

Su estructura es:

```text
Burger (ObjectM / RigidBody3D)
│
├── CollisionShape3D
│
└── BurgerModel (Node3D)
	│
	└── Modelo FBX
```

### Burger

Nodo raíz de la hamburguesa.

Hereda el comportamiento físico y de transporte de `ObjectM`.

Utiliza el script `Burger.gd`, que define sus propiedades particulares.

### CollisionShape3D

Define el volumen físico de la hamburguesa.

No tiene por qué coincidir exactamente con la geometría visual del modelo: su función es proporcionar una representación física adecuada para las colisiones.

### BurgerModel

Agrupa los elementos visuales de la hamburguesa.

Permite modificar la representación del modelo sin alterar directamente la lógica física del objeto.

### Modelo FBX

Contiene la geometría visual importada.

El modelo puede incluir una jerarquía interna de nodos y mallas.

---

## 8.5. Box.tscn

La caja es otra implementación concreta de `ObjectM`.

Su función es reutilizar el comportamiento común de la clase base y establecer sus propias propiedades.

La caja se utiliza como objeto de prueba para:

- Recogida.
- Transporte.
- Colisiones.
- Entrega.
- Pruebas de interacción.

Su script es `Box.gd`.

---

## 8.6. DeliveryZone.tscn

La escena representa una región de detección y entrega.

Su estructura es:

```text
DeliveryZone (Area3D)
│
├── CollisionShape3D
│
└── MeshInstance3D
```

El nodo raíz utiliza el script `DeliveryZone.gd`, que hereda de `ObjectArea`.

### DeliveryZone

Gestiona las reglas específicas de entrega.

Dispone de las siguientes propiedades configurables:

- `release_object_on_delivery`: determina si el objeto debe liberarse del jugador al entregarse.
- `allow_pickup_after_delivery`: determina si puede volver a recogerse mientras permanece entregado.

### CollisionShape3D

Define el volumen de detección del área.

### MeshInstance3D

Representa visualmente la zona.

Su geometría visual es independiente del volumen físico de detección.

---

## 8.7. HUD.tscn

La interfaz principal utiliza `CanvasLayer` como nodo raíz.

Su estructura es:

```text
HUD (CanvasLayer)
│
└── Interface (Control)
	│
	├── ObjectHUD
	│
	├── EnviromentHUD
	│
	├── InteractionHUD
	│
	└── Textura de punto de mira
```

La estructura puede ampliarse con nuevas secciones.

### HUD

Contiene `HUDController.gd`.

Es el punto de coordinación entre los sistemas del juego y las interfaces.

Mantiene referencias a los sistemas relevantes y distribuye información mediante señales.

### Interface

Nodo `Control` que agrupa visualmente los elementos de la interfaz.

### ObjectHUD

Muestra información del objeto detectado o transportado.

### EnviromentHUD

Muestra información relacionada con el entorno y el progreso de entrega.

### InteractionHUD

Muestra las acciones disponibles para el jugador.

Utiliza entradas dinámicas para representar los controles y sus descripciones.

### Elementos generales

HUD.tscn incluye una textura de punto de mira.
No existen actualmente componentes implementados llamados `GeneralHUD` o `PlayerHUD`.

---

# 9. Relación entre escenas e instanciación

Una de las características importantes de la arquitectura de MovingDay es el uso de escenas reutilizables.

Por ejemplo:

- `Player.tscn` se instancia dentro del entorno.
- `ObjectM.tscn` sirve como base para construir objetos concretos.
- `Burger.tscn` hereda de `ObjectM.tscn`.
- `DeliveryZone.tscn` utiliza `ObjectArea` como clase base.
- `HUD.tscn` agrupa distintas escenas de interfaz.
- `ActionEntry.tscn` se instancia dinámicamente para mostrar acciones.

Esto evita duplicar estructuras y permite modificar un sistema común sin tener que reconstruir todas sus instancias.

## 9.1. Herencia de escenas

La herencia permite crear una escena especializada a partir de otra.

En MovingDay, `Burger.tscn` utiliza la estructura y el comportamiento de `ObjectM.tscn`, pero incorpora su propio modelo y configuración.

La relación conceptual es:

```text
ObjectM.tscn
	|
	+---- Burger.tscn
	|
	+---- Box.tscn
	|
	+---- Otros objetos futuros
```

Las escenas heredadas conservan las características comunes de la escena base y pueden añadir o modificar elementos específicos.

## 9.2. Instanciación de escenas

Instanciar una escena significa incorporar una escena existente dentro de otra.

Por ejemplo, `TestEnviroment.tscn` contiene instancias de `Player.tscn`, varias instancias de objetos y una instancia de `HUD.tscn`.

Esto permite reutilizar los mismos componentes en diferentes escenarios.

## 9.3. Separación entre representación visual y lógica

En los objetos manipulables se procura mantener separadas:

- La lógica física del objeto.
- La forma de colisión.
- El modelo visual.

Esta separación permite cambiar el modelo o sus materiales sin tener que reescribir el sistema de transporte.

Por ejemplo, la hamburguesa puede sustituir su modelo FBX por otro sin que sea necesario modificar `HoldController.gd` ni la lógica común de `ObjectM.gd`.

# 10. Sistema del jugador

El sistema del jugador controla el movimiento en primera persona y proporciona los componentes necesarios para interactuar con el entorno.

Está compuesto por tres elementos principales:

- `Player.gd`: controla el movimiento del personaje.
- `InteractionController.gd`: gestiona la cámara, la detección de objetos y las entradas de interacción.
- `HoldController.gd`: administra la recogida, sujeción y liberación de objetos.

Estos componentes trabajan conjuntamente, pero mantienen responsabilidades independientes.

---

# 10.1. Player.gd

**Ubicación:** `Scripts/Player/Player.gd`  
**Escena:** `Scenes/Player/Player.tscn`  
**Nodo asociado:** `Player (CharacterBody3D)`

Este script controla el movimiento del jugador mediante el sistema de físicas de Godot.

Utiliza `CharacterBody3D`, un nodo diseñado para personajes que necesitan movimiento controlado por código y detección de colisiones.

## Variables principales

### Movement

| Variable | Función |
|---|---|
| `move_speed` | Velocidad horizontal del jugador. |
| `jump_velocity` | Velocidad inicial del salto. |
| `gravity` | Gravedad obtenida de la configuración del proyecto. |

### Camera

| Variable | Función |
|---|---|
| `mouse_sensitivity` | Sensibilidad del movimiento del ratón. |
| `head` | Referencia al nodo que controla la orientación vertical de la cámara. |

## Funciones

### `_ready()`

Se ejecuta cuando el nodo entra en el árbol de escenas.

En esta implementación se captura el ratón:

```gdscript
Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
```

Esto permite controlar la cámara mediante el movimiento del ratón sin que el cursor se desplace libremente por la pantalla.

### `_unhandled_input(event)`

Procesa eventos de entrada que no han sido consumidos previamente.

Se utiliza para:

- Detectar el movimiento del ratón.
- Rotar horizontalmente el personaje.
- Rotar verticalmente la cabeza.
- Limitar la inclinación vertical de la cámara.
- Mostrar el cursor al pulsar Escape.

La rotación horizontal se aplica al personaje mediante `rotate_y()`.

La rotación vertical se aplica al nodo `Head` mediante `rotate_x()`.

La inclinación vertical se limita utilizando `clamp()`, evitando que la cámara pueda girar libremente más allá de los límites establecidos.

### `_physics_process(delta)`

Gestiona el movimiento del personaje durante los ciclos de físicas.

Sus responsabilidades son:

1. Aplicar gravedad cuando el jugador no está sobre el suelo.
2. Detectar la acción de salto.
3. Obtener la dirección de movimiento mediante `Input.get_vector()`.
4. Transformar esa dirección al espacio local del personaje.
5. Aplicar velocidad horizontal.
6. Reducir progresivamente la velocidad cuando no existe movimiento.
7. Ejecutar `move_and_slide()` para desplazar al personaje y gestionar sus colisiones.

### Funciones y métodos de Godot utilizados

| Método | Utilización |
|---|---|
| `Input.get_vector()` | Obtiene la dirección de movimiento a partir de las entradas configuradas. |
| `is_on_floor()` | Comprueba si el personaje está apoyado sobre una superficie. |
| `move_toward()` | Reduce progresivamente la velocidad hacia un valor objetivo. |
| `move_and_slide()` | Desplaza el personaje teniendo en cuenta las colisiones. |
| `rotate_y()` | Aplica rotación horizontal. |
| `rotate_x()` | Aplica rotación vertical. |
| `clamp()` | Limita un valor entre dos extremos. |

## Input Map

El movimiento utiliza acciones configuradas en el Input Map de Godot.

| Acción | Entrada |
|---|---|
| `move_forward` | W |
| `move_backward` | S |
| `move_left` | A |
| `move_right` | D |
| `jump` | Espacio |
| `ui_cancel` | Escape |

La acción `ui_cancel` se utiliza para mostrar el cursor.

La configuración de las acciones se mantiene separada del código, permitiendo modificar los controles desde el editor.

---

# 11. Sistema de cámara e interacción

## 11.1. InteractionController.gd

**Ubicación:** `Scripts/Interaction/InteractionController.gd`  
**Escena:** `Scenes/Player/Player.tscn`  
**Nodo asociado:** `Camera3D`

Este script controla la detección de objetos y la interacción directa del jugador con ellos.

La cámara es el punto desde el que se realiza la detección, pero no es responsable de controlar directamente las físicas de los objetos.

Su función es identificar qué objeto está mirando el jugador y comunicar esa información al sistema de sujeción.

## Variables y referencias

| Variable | Tipo | Función |
|---|---|---|
| `interaction_ray` | `RayCast3D` | Detecta objetos delante de la cámara. |
| `hold_controller` | `Node` | Referencia al controlador de sujeción. |
| `hold_point` | `Marker3D` | Punto objetivo del transporte. |
| `player` | `CharacterBody3D` | Referencia al personaje. |
| `detected_object` | `ObjectM` | Objeto actualmente detectado. |
| `detected_object_name` | `String` | Nombre del objeto detectado. |

## Señales

### `detected_object_changed(object: ObjectM)`

Se emite cuando cambia el objeto que está mirando el jugador.

Puede comunicar:

- Un nuevo objeto detectado.
- La pérdida de detección de un objeto.
- La ausencia de un objeto seleccionado.

Esta señal es utilizada por `HUDController` para actualizar la información del `ObjectHUD`.

## Funciones

### `_process(delta)`

Ejecuta `update_detected_object()` durante los ciclos de procesamiento.

Esto permite actualizar continuamente la detección del objeto que se encuentra delante del jugador.

### `update_detected_object()`

Gestiona la detección mediante `InteractionRay`.

El procedimiento es:

1. Fuerza la actualización del raycast mediante `force_raycast_update()`.
2. Comprueba si el jugador ya está sujetando un objeto.
3. Si está sujetando uno, elimina la detección actual.
4. Si el rayo no colisiona con ningún elemento, elimina la detección.
5. Si existe una colisión, obtiene el objeto mediante `get_collider()`.
6. Comprueba si el elemento detectado es una instancia de `ObjectM`.
7. Actualiza el estado de detección.

Esta comprobación permite que el sistema ignore elementos del escenario que no sean objetos manipulables.

### `update_detection_state(new_object)`

Actualiza la referencia al objeto detectado.

Antes de modificar el estado, comprueba si el objeto nuevo es diferente del anterior.

Si no ha cambiado, no realiza ninguna operación.

Cuando cambia:

1. Actualiza `detected_object`.
2. Limpia `detected_object_name`.
3. Si existe un objeto, obtiene su `object_name`.
4. Emite `detected_object_changed`.

Esta función evita emitir señales innecesariamente en cada ciclo de procesamiento.

### `_unhandled_input(event)`

Gestiona las entradas relacionadas con la interacción.

Utiliza la acción `interact`.

Cuando se pulsa:

- Comprueba que no sea una repetición automática del evento.
- Ejecuta `try_pickup_object()`.

Cuando se libera:

- Ejecuta `hold_controller.release_object()`.

De esta forma, la recogida depende de mantener pulsado el botón de interacción.

### `try_pickup_object()`

Intenta recoger el objeto detectado.

Antes de hacerlo, comprueba:

1. Que el jugador no esté sujetando otro objeto.
2. Que exista un objeto detectado.
3. Que el objeto no esté entregado con la recogida deshabilitada.

Si todas las condiciones se cumplen, llama a:

```gdscript
hold_controller.try_hold_object(
	detected_object,
	hold_point,
	player
)
```

Esta llamada entrega al controlador las tres referencias necesarias:

- El objeto que se desea recoger.
- El punto al que debe aproximarse.
- El jugador que lo está sujetando.

### `_notification(what)`

Gestiona notificaciones del nodo.

Se utiliza para detectar cuando la aplicación pierde el foco mediante:

```gdscript
NOTIFICATION_APPLICATION_FOCUS_OUT
```

Cuando ocurre, se libera el objeto sujeto.

Esto evita que el objeto permanezca conectado al sistema de transporte si el usuario cambia de ventana o pierde el foco de la aplicación.

## Input Map

La acción utilizada es:

| Acción | Entrada |
|---|---|
| `interact` | Botón izquierdo del ratón |

---

# 12. Sistema de sujeción

## 12.1. HoldController.gd

**Ubicación:** `Scripts/Player/HoldController.gd`  
**Escena:** `Scenes/Player/Player.tscn`  
**Nodo asociado:** `HoldController (Node)`

`HoldController` administra el estado de sujeción de los objetos.

Es importante diferenciarlo de `Camera3D`.

La cámara identifica el objeto que el jugador quiere recoger y solicita la operación.

`HoldController` administra el objeto mientras está sujeto.

Por tanto, no es responsable de detectar qué objeto está mirando el jugador ni de calcular directamente las fuerzas físicas del objeto.

## Variables principales

| Variable | Tipo | Función |
|---|---|---|
| `held_object` | `ObjectM` | Referencia al objeto actualmente sujeto. |
| `player` | `CharacterBody3D` | Referencia al jugador que transporta el objeto. |
| `max_hold_distance` | `float` | Distancia máxima permitida entre el jugador y el objeto. |

`max_hold_distance` se configura desde el Inspector.

## Señales

### `held_object_changed(object: ObjectM)`

Se emite cuando cambia el objeto sujeto.

Puede comunicar:

- El comienzo de una sujeción.
- La liberación de un objeto.

Esta señal es utilizada por `HUDController` para actualizar el estado de la interfaz.

## Funciones

### `try_hold_object(object, hold_point, player_reference)`

Intenta establecer una nueva sujeción.

Primero comprueba que no exista otro objeto sujeto.

Después:

1. Guarda la referencia al objeto.
2. Guarda la referencia al jugador.
3. Ejecuta `start_holding()` en el objeto.
4. Conecta la señal `delivered` del objeto.
5. Emite `held_object_changed`.

La conexión con `delivered` permite que el controlador reaccione cuando el objeto se entrega y debe liberarse automáticamente.

### `release_object()`

Libera el objeto actualmente sujeto.

El procedimiento es:

1. Comprueba que exista un objeto sujeto.
2. Guarda temporalmente su referencia.
3. Ejecuta `stop_holding()` en el objeto, si todavía existe.
4. Limpia la referencia `held_object`.
5. Limpia la referencia `player`.
6. Emite `held_object_changed(null)`.

La emisión de `null` informa a los sistemas conectados de que ya no existe un objeto sujeto.

### `is_holding_object()`

Devuelve un valor booleano indicando si el jugador está sujetando un objeto.

Esta función permite que otros sistemas consulten el estado de sujeción sin acceder directamente a las variables internas del controlador.

### `_physics_process(delta)`

Comprueba periódicamente si se cumplen las condiciones para mantener la sujeción.

Sus comprobaciones son:

- Si no existe un objeto sujeto, no hace nada.
- Si el objeto ha sido eliminado, limpia sus referencias.
- Si el jugador ya no existe, libera el objeto.
- Calcula la distancia entre el jugador y el objeto.
- Si la distancia supera `max_hold_distance`, libera el objeto.

Esta última comprobación impide que un objeto continúe sujeto cuando se aleja demasiado del jugador.

### `_on_object_delivered(release_from_holder)`

Recibe la señal `delivered` emitida por `ObjectM`.

Si el parámetro `release_from_holder` es verdadero, ejecuta `release_object()`.

Esto permite que la zona de entrega determine si un objeto debe soltarse automáticamente al ser entregado.

---

# 13. HoldPoint y seguimiento físico

## 13.1. ¿Qué es HoldPoint?

`HoldPoint` es un nodo `Marker3D` situado delante de la cámara.

Su función es definir la posición objetivo hacia la que debe desplazarse el objeto mientras está sujeto.

Actualmente se encuentra aproximadamente en:

```text
Position: (0, -0.25, -1.5)
```

Estas coordenadas son locales respecto a la cámara.

Esto significa que el punto se desplaza y orienta junto con ella.

## 13.2. ¿El objeto se convierte en hijo de HoldPoint?

No.

Esta es una decisión importante de la arquitectura.

Cuando el jugador recoge un objeto, no se modifica su jerarquía para convertirlo en hijo de la cámara o de `HoldPoint`.

El objeto sigue siendo un `RigidBody3D` independiente.

`HoldPoint` solamente proporciona una posición de referencia para el sistema de transporte.

Esto permite conservar el comportamiento físico del objeto y evitar que quede directamente vinculado a los movimientos de la cámara.

---

# 14. Sistema de transporte mediante fuerzas

## 14.1. Responsabilidad de ObjectM

Aunque `HoldController` administra qué objeto está sujeto, el movimiento físico del objeto se calcula dentro de `ObjectM.gd`.

Esto mantiene separadas dos responsabilidades:

- `HoldController`: gestiona el estado de sujeción.
- `ObjectM`: calcula y aplica el comportamiento físico.

El objeto recibe una referencia al `HoldPoint` cuando se ejecuta `start_holding()`.

A partir de ese momento, utiliza dicha referencia como objetivo de seguimiento.

## 14.2. Seguimiento posicional

Durante `_physics_process()`, `ObjectM` calcula la distancia entre su posición y la posición global de `HoldPoint`.

La implementación utiliza:

- `displacement`: diferencia entre la posición objetivo y la posición actual.
- `target_velocity`: velocidad deseada para aproximarse al punto.
- `velocity_difference`: diferencia entre la velocidad deseada y la velocidad actual.
- `movement_force`: fuerza aplicada al objeto.

El cálculo se limita mediante `hold_max_speed`.

Esto permite controlar la velocidad máxima de aproximación al punto de sujeción.

La fuerza se calcula teniendo en cuenta la masa del objeto:

```gdscript
var movement_force := velocity_difference * hold_damping * mass
```

Esta compensación permite mantener un comportamiento de seguimiento coherente entre objetos con masas diferentes.

Finalmente, se aplica mediante:

```gdscript
apply_central_force(movement_force)
```

No se establece directamente la posición del objeto.

## 14.3. Parámetros de transporte

Los objetos disponen de parámetros configurables.

| Variable | Función |
|---|---|
| `hold_distance` | Distancia de referencia del transporte, según la configuración del objeto. |
| `hold_stiffness` | Controla la intensidad de la aproximación al punto objetivo. |
| `hold_damping` | Controla la respuesta de amortiguación del seguimiento. |
| `hold_max_speed` | Limita la velocidad objetivo de aproximación. |
| `rotation_stiffness` | Controla la intensidad de la corrección de orientación. |
| `rotation_damping` | Amortigua la respuesta rotacional. |
| `max_angular_deviation` | Define el límite de desviación angular utilizado por el sistema. |

Los valores se pueden ajustar desde el Inspector para adaptar el comportamiento a cada tipo de objeto.

---

# 15. Control de orientación

Además del seguimiento posicional, `ObjectM` implementa un sistema de control de rotación.

Su objetivo es mantener una orientación de referencia mientras el objeto está sujeto.

## 15.1. Orientación de referencia

Cuando se ejecuta `start_holding()`, se establece:

```gdscript
hold_rotation = Quaternion.IDENTITY
```

Esto significa que el sistema utiliza la orientación identidad como referencia.

La decisión permite que los objetos adopten una orientación común al recogerse, en lugar de conservar necesariamente la orientación que tenían antes de la interacción.

## 15.2. `_integrate_forces(state)`

El control rotacional se ejecuta mediante `_integrate_forces()`.

Este método permite trabajar directamente con el estado físico del cuerpo durante la integración de las físicas.

La implementación utiliza:

- La rotación actual del objeto.
- La orientación de referencia.
- La diferencia entre ambas rotaciones.
- La velocidad angular.
- Los parámetros de rigidez y amortiguación.
- El tensor de inercia inversa.

La diferencia de orientación se calcula mediante cuaterniones.

Posteriormente se obtiene un error rotacional que permite calcular la aceleración angular objetivo.

El cálculo tiene en cuenta el tensor de inercia para obtener el torque corrector.

Finalmente, el torque se aplica mediante:

```gdscript
state.apply_torque(correction_torque)
```

Esto permite controlar la orientación sin establecer directamente la rotación del objeto.

## 15.3. ¿Por qué se utiliza un sistema físico?

Los objetos deben conservar su comportamiento físico durante el transporte.

Por tanto, la corrección rotacional debe trabajar junto con el motor de físicas, en lugar de imponer directamente una transformación.

La implementación se ha ajustado para evitar oscilaciones y temblores durante la sujeción, tanto en cajas como en hamburguesas.

---

# 16. Flujo completo de una interacción

Esta sección resume cómo trabajan conjuntamente los componentes.

## 16.1. Detección

1. El jugador orienta la cámara hacia un objeto.
2. `InteractionRay` comprueba si existe una colisión.
3. `Camera3D` obtiene el objeto detectado.
4. Comprueba que sea una instancia de `ObjectM`.
5. Actualiza `detected_object`.
6. Emite `detected_object_changed`.
7. `HUDController` recibe la señal y actualiza la información visual.

## 16.2. Recogida

1. El jugador mantiene pulsado el botón izquierdo del ratón.
2. `Camera3D` recibe la acción `interact`.
3. Ejecuta `try_pickup_object()`.
4. Comprueba que el objeto pueda recogerse.
5. Llama a `HoldController.try_hold_object()`.
6. `HoldController` guarda las referencias necesarias.
7. Ejecuta `ObjectM.start_holding()`.
8. El objeto recibe la referencia a `HoldPoint`.
9. `HoldController` emite `held_object_changed`.
10. `HUDController` actualiza la información del objeto sujeto.

## 16.3. Transporte

1. `HoldPoint` se desplaza junto con la cámara.
2. `ObjectM` calcula la diferencia entre su posición y el punto objetivo.
3. Calcula la fuerza necesaria para aproximarse.
4. Aplica la fuerza mediante el motor de físicas.
5. El sistema rotacional corrige la orientación.
6. El objeto conserva sus colisiones con el entorno.

## 16.4. Liberación

1. El jugador suelta el botón izquierdo del ratón.
2. `Camera3D` detecta la liberación de `interact`.
3. Ejecuta `HoldController.release_object()`.
4. El controlador ejecuta `ObjectM.stop_holding()`.
5. El objeto deja de recibir las fuerzas de seguimiento.
6. Se limpian las referencias del controlador.
7. Se emite `held_object_changed(null)`.
8. El HUD actualiza la interfaz.

## 16.5. Diagrama de flujo

```mermaid
flowchart TD
	A["Jugador mira un objeto"] --> B["InteractionRay detecta"]
	B --> C{"¿Es ObjectM?"}
	C -->|No| D["No hay objeto seleccionable"]
	C -->|Sí| E["Camera3D actualiza detección"]
	E --> F["HUDController recibe señal"]
	F --> G["Jugador mantiene interact"]
	G --> H["Camera3D.try_pickup_object"]
	H --> I{"¿Puede recogerse?"}
	I -->|No| J["No se recoge"]
	I -->|Sí| K["HoldController.try_hold_object"]
	K --> L["ObjectM.start_holding"]
	L --> M["Seguimiento mediante fuerzas"]
	M --> N{"¿Se libera o supera la distancia?"}
	N -->|No| M
	N -->|Sí| O["HoldController.release_object"]
	O --> P["ObjectM.stop_holding"]
	P --> Q["Objeto libre"]
```

---

# 17. Configuración de colisiones del jugador y los objetos

MovingDay utiliza las capas de colisión de Godot para separar los diferentes elementos físicos.

La configuración actual es:

| Capa | Identificación |
|---|---|
| Layer 1 | Player |
| Layer 2 | Objects |
| Layer 3 | Environment |

## 17.1. Collision Layer y Collision Mask

Es importante diferenciar estos dos conceptos:

- `Collision Layer`: determina a qué capas pertenece un objeto.
- `Collision Mask`: determina qué capas puede detectar o con cuáles puede colisionar.

La configuración utilizada es:

| Elemento | Collision Layer | Collision Mask |
|---|---|---|
| Player | 1 | 2, 3 |
| ObjectM | 2 | 1, 2, 3 |
| Environment | 3 | 1, 2 |
| DeliveryZone | Ninguna | 2 |

La zona de entrega utiliza `Area3D`, por lo que su detección se configura mediante su máscara de colisión.

## 17.2. Excepción de colisión durante el transporte

Cuando un objeto comienza a sujetarse, `ObjectM.start_holding()` utiliza:

```gdscript
add_collision_exception_with(holding_player)
```

Esto evita que el objeto colisione con el jugador que lo está transportando.

La excepción se elimina cuando se libera el objeto:

```gdscript
remove_collision_exception_with(holding_player)
```

Esta solución permite mantener las colisiones del objeto con el escenario y con otros objetos, sin provocar conflictos físicos con el personaje que lo transporta.

---

# 18. Consideraciones para ampliar el sistema

El sistema está preparado para incorporar nuevas funcionalidades sin modificar necesariamente la estructura principal.

Algunos ejemplos:

- Añadir diferentes parámetros de transporte a cada tipo de objeto.
- Incorporar nuevos modelos que hereden de `ObjectM`.
- Añadir acciones de interacción adicionales.
- Mostrar estadísticas físicas en el HUD.
- Implementar efectos visuales cuando un objeto es seleccionable.
- Añadir animaciones relacionadas con la recogida y colocación.

La incorporación de nuevas funcionalidades debe respetar la separación de responsabilidades entre el jugador, la cámara, el controlador de sujeción y los objetos físicos.

---

# 19. Guía para estudiar el código

Esta guía está diseñada para aprender el proyecto en el mismo orden en que Godot ejecuta sus sistemas. Leer los archivos en este orden evita comenzar por detalles físicos antes de entender la jerarquía y las señales.

## 19.1. Orden recomendado de estudio

### Nivel 1: movimiento del personaje

1. Abre `Scenes/Player/Player.tscn`.
2. Observa la jerarquía `Player -> Head -> Camera3D`.
3. Estudia `Scripts/Player/Player.gd`.
4. Identifica cómo `_ready()`, `_unhandled_input()` y `_physics_process()` se ejecutan en momentos diferentes.
5. Cambia temporalmente `move_speed`, `jump_velocity` y `mouse_sensitivity` desde el Inspector.

Preguntas para practicar:

- ¿Por qué el movimiento horizontal se asigna a `velocity.x` y `velocity.z`? 
		Porque en el espacio 3d, esos dos vectores son en los que el jugador se peude mover horizontalmente.
- ¿Por qué `move_and_slide()` se llama una vez por ciclo de física?
		Porque el calculo de movimiento se hace en cada ciclo de física al se parte de este. Pero quisiera saber porque se decidió así.
- ¿Por qué la rotación vertical pertenece a `Head` y no directamente a `Player`?
		Porque es donde la cámara se situa.

### Nivel 2: objeto físico base

1. Abre `Scenes/Objects/ObjectM.tscn`.
2. Estudia `Scripts/Objects/ObjectM.gd`.
3. Después abre `Box.gd`, `Burger.gd` y `BottleKetchup.gd`.
4. Compara cómo las clases concretas implementan `configure_object()`.

Preguntas para practicar:

- ¿Qué diferencia existe entre `@export`, `var` y `const`?
		@export es para ver en el inspector, var es variable para determinar un atributo, const es para un atributo de clase.
- ¿Por qué todos los objetos heredan de `RigidBody3D`?
		Para heredar las capacidades de movimiento y física de RigidBody3d.
- ¿Qué hace `_ready()` antes de que el objeto pueda ser utilizado?
		Inicializa sus atributos específicos.
- ¿Qué significa que `ObjectM` use `@abstract`?
		Que no se pueden instanciar ObjetosM, solo sus hijos.

### Nivel 3: detección e interacción

1. Abre la cámara dentro de `Scenes/Player/Player.tscn`.
2. Estudia `Scripts/Interaction/InteractionController.gd`.
3. Sigue desde `_process()` hasta `update_detected_object()`.
4. Sigue la acción `interact` desde `_unhandled_input()` hasta `try_pickup_object()`.

Conceptos a identificar:

- `_process()` se ejecuta una vez por frame renderizado.
- `_physics_process()` se ejecuta según el intervalo de física.
- `_unhandled_input()` recibe entradas que no fueron procesadas antes.
- `RayCast3D.force_raycast_update()` actualiza la detección manualmente.
- `get_collider()` devuelve el cuerpo con el que chocó el rayo.
- `is` comprueba si un objeto pertenece a una clase o clase derivada.

		Necesito que me expliques sobre los Emit, que son, cuando se usan, porque lo usas, porque son mejores a otras alternativas.

        ""
		func _notification(what: int) -> void:
			# Evita mantener un objeto sujeto si el usuario cambia a otra ventana.
			if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
				if is_node_ready():
					hold_controller.release_object()
        "" 
		Ese bloque de codigo es necesario? Me gusta, pero creo que no es una funcionalidad que requiera o si?


### Nivel 4: sujeción y transporte

1. Estudia `Scripts/Interaction/HoldController.gd`.
2. Después regresa a `Scripts/Objects/ObjectM.gd`.
3. Observa las llamadas `start_holding()` y `stop_holding()`.

Secuencia exacta:

```text
Pulsar interact
	-> try_pickup_object()
	-> HoldController.try_hold_object()
	-> ObjectM.start_holding()
	-> ObjectM._physics_process()
	-> aplicar fuerza hacia HoldPoint
Soltar interact
	-> HoldController.release_object()
	-> ObjectM.stop_holding()
```

Conceptos físicos principales:

- `displacement` representa la distancia entre el objeto y `HoldPoint`.
- `target_velocity` representa la velocidad deseada.
- `velocity_difference` mide cuanto falta para alcanzar esa velocidad.
- `movement_force` transforma la diferencia en una fuerza que depende de la masa.
- `apply_central_force()` mueve el cuerpo sin teletransportarlo.
- `_integrate_forces()` aplica torque para corregir la rotación.

		Que es el signal y de nuevo explicamelo todo.

### Nivel 5: áreas y entregas

1. Estudia `Scripts/Interaction/ObjectArea.gd`.
2. Continúa con `Scripts/Interaction/DeliveryZone.gd`.
3. Termina con `Scripts/Interaction/DeliveryManager.gd`.

Secuencia exacta:

```text
ObjectM entra en Area3D
	-> ObjectArea._on_body_entered()
	-> DeliveryZone._on_object_entered()
	-> ObjectM.deliver()
	-> señal delivered
	-> DeliveryManager aumenta delivered_count
	-> progreso emitido al HUD
```

Al salir del área, `object_exited` puede revertir la entrega mediante `undo_delivery()`.

### Nivel 6: interfaz

1. Estudia `Scripts/UI/HUDController.gd`.
2. Continúa con `ObjectHUD.gd`, `EnviromentHUD.gd` e `InteractionHUD.gd`.
3. Revisa `ActionEntry.gd` y `ActionEntry.tscn`.

El HUD funciona como puente:

- `InteractionController` informa que objeto está seleccionado.
- `HoldController` informa que objeto está sujeto.
- `DeliveryManager` informa el progreso.
- `HUDController` decide qué datos deben mostrarse.
- Los paneles visuales reciben señales y actualizan sus etiquetas.

## 19.2. Señales que debes seguir

| Señal | Emisor | Receptor principal | Qué comunica |
|---|---|---|---|
| `detected_object_changed` | `InteractionController` | `HUDController` | Cambio del objeto observado por el rayo |
| `held_object_changed` | `HoldController` | `HUDController` | Inicio o fin de sujeción |
| `object_entered` | `ObjectArea` | `DeliveryZone` | Un objeto válido entró al área |
| `object_exited` | `ObjectArea` | `DeliveryZone` | Un objeto válido salió del área |
| `delivered` | `ObjectM` | `DeliveryManager` y `HoldController` | Entrega completada |
| `delivery_reverted` | `ObjectM` | `DeliveryManager` | Entrega anulada |
| `progress_changed` | `DeliveryManager` | `HUDController` | Cambio del contador |

Una señal no ejecuta automáticamente todos los métodos de un nodo: primero debe existir una conexión mediante `signal.connect(callable)`, como ocurre en `_ready()` o `try_hold_object()`.

## 19.3. Ciclos de ejecución

```text
_ready()
  Se ejecuta una vez al entrar el nodo al árbol de escenas.

_process(delta)
  Se ejecuta una vez por frame para lógica visual o detección.

_physics_process(delta)
  Se ejecuta periódicamente para movimiento y fuerzas.

_unhandled_input(event)
  Se ejecuta cuando llega una entrada no consumida.

_integrate_forces(state)
  Se ejecuta durante la integración física de un RigidBody3D.
```

## 19.4. Ejercicio práctico 1: crear un objeto nuevo

1. Duplicar `Scenes/Objects/Box.tscn`.
2. Crear un nuevo script que heredé de `ObjectM`.
3. Implementar `configure_object()`.
4. Asignar un nombre único como `Bottle` o `Cup`.
5. Instanciar el objeto dentro de `Test2.tscn`.
6. Añadir el objeto al grupo `deliverable_objects`.
7. Configurar una zona aceptando ese nombre.

Si el objeto no puede recogerse, revisa primero que:

- Tenga un `RigidBody3D` como raíz.
- Sea una instancia de `ObjectM`.
- Su nodo esté en la capa de colisión 2.
- El RayCast tenga habilitada la máscara de colisión 2.
- `object_name` sea el esperado.

## 19.5. Ejercicio práctico 2: crear una zona distinta

1. Crear una instancia de `DeliveryZone.tscn`.
2. Configurar `accepted_object_names`.
3. Cambiar `release_object_on_delivery`.
4. Cambiar `allow_pickup_after_delivery`.
5. Colocar la zona sobre una superficie real.

Ejemplo conceptual:

```gdscript
accepted_object_names = ["Burger"]
release_object_on_delivery = true
allow_pickup_after_delivery = false
```

Esta zona aceptaría hamburguesas, las marcaría como entregadas y las soltaría automáticamente.

## 19.6. Depuración paso a paso

Comienza por imprimir el estado en el punto correcto:

- Movimiento: `Player.gd`, dentro de `_physics_process()`.
- Selección: `InteractionController.gd`, dentro de `update_detection_state()`.
- Sujeción: `HoldController.gd`, dentro de `try_hold_object()` y `release_object()`.
- Transporte: `ObjectM.gd`, dentro de `_physics_process()`.
- Detección de área: `ObjectArea.gd`, dentro de `_on_body_entered()` y `_on_body_exited()`.
- Entrega: `DeliveryZone.gd`, dentro de sus funciones de entrada y salida.
- Contador: `DeliveryManager.gd`, dentro de las funciones de progreso.

Usa el debugger de Godot para observar los nodos, los valores de las variables y la jerarquía activa. Los comentarios recientes indican qué debe leer el usuario en cada fase, sin cambiar el comportamiento del juego.