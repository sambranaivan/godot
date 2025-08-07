# Dragon Ball Super Butoden Remake

Una réplica del clásico juego de lucha 2D Dragon Ball Super Butoden para SNES, desarrollada en Godot Engine 4.

## 🎮 Características

- **Sistema de combate completo** con ataques básicos, bloqueos y movimientos especiales
- **Movimientos especiales** como el icónico Kamehameha
- **Sistema de Ki** para ataques especiales
- **Interfaz de usuario** con barras de vida, ki y timer de combate
- **Cámara dinámica** que sigue la acción
- **Efectos visuales** para impactos y movimientos especiales
- **Sistema de rounds** (mejor de 3)

## 🕹️ Controles

### Jugador 1 (WASD)
- **W, A, S, D** - Movimiento (arriba, izquierda, abajo, derecha)
- **F** - Puño
- **G** - Patada
- **H** - Ráfaga de Ki
- **E** - Bloquear

### Jugador 2 (Flechas)
- **Flechas direccionales** - Movimiento
- **1** - Puño
- **2** - Patada
- **3** - Ráfaga de Ki
- **0** - Bloquear

## 🚀 Movimientos Especiales

- **Kamehameha**: ↓↘→ + Ki Blast (requiere 50 de Ki)
- **Combos**: Encadena ataques básicos para combos
- **Ataques aéreos**: Realiza ataques mientras saltas

## 📋 Instalación y Ejecución

### Requisitos
- Godot Engine 4.2 o superior

### Instrucciones
1. **Descarga e instala** [Godot Engine 4](https://godotengine.org/download)
2. **Clona o descarga** este repositorio
3. **Abre Godot** y selecciona "Importar"
4. **Navega** hasta la carpeta del proyecto y selecciona `project.godot`
5. **Ejecuta** el proyecto presionando F5 o el botón "Play"

## 🎯 Mecánicas de Juego

### Sistema de Combate
- **Vida**: Cada personaje tiene 100 puntos de vida
- **Ki**: Sistema de energía para ataques especiales (máximo 100)
- **Bloqueo**: Reduce el daño recibido a 1/3
- **Stun**: Los golpes causan un breve aturdimiento
- **Knockback**: Los ataques empujan al oponente

### Sistema de Rounds
- **3 rounds máximo** para determinar el ganador
- **90 segundos** por round
- **Gana** el primero en ganar 2 rounds
- **Empate por tiempo**: Gana quien tenga más vida

## 🛠️ Estructura del Proyecto

```
godot/
├── project.godot          # Configuración principal
├── scenes/               # Escenas del juego
│   ├── Fighter.tscn     # Personaje luchador
│   ├── KiBlast.tscn     # Proyectil de ki
│   ├── Kamehameha.tscn  # Ataque especial
│   ├── FightUI.tscn     # Interfaz de combate
│   ├── MainGame.tscn    # Escena principal
│   └── MainMenu.tscn    # Menú principal
├── scripts/             # Scripts de juego
│   ├── FighterController.gd  # Control de personajes
│   ├── GameManager.gd        # Lógica principal
│   ├── FightUI.gd           # Interfaz de usuario
│   └── ...                  # Otros scripts
├── assets/              # Recursos del juego
├── textures/           # Texturas y sprites
├── sounds/             # Efectos de sonido
└── stages/             # Escenarios de pelea
```

## 🎨 Características Técnicas

- **Engine**: Godot 4.2
- **Resolución**: 1280x720
- **Física**: Sistema de física 2D de Godot
- **Estados**: Máquina de estados para personajes
- **Colisiones**: Sistema de hitboxes/hurtboxes
- **Efectos**: Partículas y tweens para efectos visuales

## 🔧 Personalización

### Añadir Nuevos Personajes
1. Crea nuevos sprites en `textures/characters/`
2. Configura las animaciones en el AnimatedSprite2D
3. Ajusta los parámetros del FighterController
4. Añade movimientos especiales personalizados

### Crear Nuevos Escenarios
1. Diseña el background en `stages/`
2. Configura el parallax scrolling
3. Ajusta los límites del escenario
4. Añade elementos interactivos

### Modificar Movimientos Especiales
1. Edita `FighterController.gd`
2. Añade nuevas funciones de movimientos especiales
3. Crea efectos visuales correspondientes
4. Configura los inputs necesarios

## 🐛 Problemas Conocidos

- Los sprites son placeholders básicos
- Falta audio e implementación de sonidos
- Los efectos visuales son simplificados
- No hay selección de personajes
- No hay guardado de configuraciones

## 🔄 Próximas Mejoras

- [ ] Sprites animados de Dragon Ball
- [ ] Sistema de audio completo
- [ ] Más personajes jugables
- [ ] Selección de escenarios
- [ ] Modo historia/arcade
- [ ] Efectos visuales mejorados
- [ ] Sistema de configuraciones
- [ ] Multiplayer en línea

## 📝 Licencia

Este proyecto es una recreación con fines educativos. Dragon Ball es propiedad de Akira Toriyama, Bird Studio/Shueisha, Toei Animation.

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas! Si quieres mejorar el juego:

1. Fork el proyecto
2. Crea una rama para tu feature
3. Commit tus cambios
4. Push a la rama
5. Abre un Pull Request

## 🎯 Inspiración

Este proyecto está inspirado en:
- Dragon Ball Z: Super Butōden (SNES)
- Dragon Ball FighterZ
- Street Fighter II
- King of Fighters

---

**¡Disfruta luchando en el mundo de Dragon Ball!** 🐉⚡