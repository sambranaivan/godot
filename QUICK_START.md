# 🚀 Guía de Inicio Rápido - Dragon Ball Super Butoden Remake

## ⚡ Ejecutar Inmediatamente

1. **Abre Godot 4** 
2. **Importa el proyecto** seleccionando `project.godot`
3. **Presiona F5** o el botón "Play" 
4. **¡A luchar!** 

## 🎮 Controles Básicos

| Acción | Jugador 1 | Jugador 2 |
|--------|-----------|-----------|
| Movimiento | WASD | Flechas |
| Puño | F | 1 |
| Patada | G | 2 |
| Ki Blast | H | 3 |
| Bloquear | E | 0 |

## 🥊 Cómo Jugar

### Movimientos Básicos
- **Camina** con las teclas de dirección
- **Salta** con la tecla arriba
- **Agáchate** con la tecla abajo
- **Bloquea** para reducir el daño recibido

### Ataques
- **Puño/Patada**: Ataques básicos rápidos
- **Ki Blast**: Proyectil de energía (consume 20 Ki)
- **Kamehameha**: ↓↘→ + Ki Blast (consume 50 Ki)

### Sistema de Combate
- **Vida**: 100 puntos cada jugador
- **Ki**: Se regenera automáticamente
- **Rounds**: Mejor de 3 rounds
- **Tiempo**: 90 segundos por round

## 🎯 Combos Básicos

1. **Combo Simple**: Puño → Puño → Patada
2. **Combo Aéreo**: Salto → Puño → Patada
3. **Combo Ki**: Puño → Ki Blast
4. **Super Combo**: Patada → Kamehameha

## 🔧 Problemas Comunes

**¿El juego no inicia?**
- Verifica que tienes Godot 4.2 o superior
- Asegúrate de abrir el archivo `project.godot`

**¿Los controles no responden?**
- Revisa que las ventanas del juego tengan foco
- Los controles están configurados en inglés (WASD, no QWER)

**¿Los personajes son cuadrados de colores?**
- Es normal, son sprites temporales para testing
- El gameplay funciona perfectamente

## 🌟 Características Implementadas

✅ **Sistema de combate completo**  
✅ **Movimientos especiales (Kamehameha)**  
✅ **Sistema de Ki y vida**  
✅ **Cámara dinámica**  
✅ **Efectos visuales**  
✅ **Sistema de rounds**  
✅ **Interfaz de usuario**  
✅ **Controles para 2 jugadores**  

## 🎨 Personalización Rápida

### Cambiar Daño de Ataques
Edita `scripts/FighterController.gd` líneas 30-34:
```gdscript
@export var punch_damage: int = 15  # Era 10
@export var kick_damage: int = 20   # Era 15
```

### Cambiar Velocidad de Movimiento
En el mismo archivo, línea 25:
```gdscript
@export var move_speed: float = 300.0  # Era 200.0
```

### Cambiar Tiempo de Round
En `scripts/FightUI.gd` línea 23:
```gdscript
var match_time: float = 120.0  # Era 90.0 (2 minutos)
```

## 🎮 Tips de Juego

1. **Administra tu Ki** - No gastes todo en ataques básicos
2. **Usa el bloqueo** - Reduce significativamente el daño
3. **Controla el espacio** - Mantén distancia para Ki Blasts
4. **Timing de saltos** - Los ataques aéreos son poderosos
5. **Kamehameha estratégico** - Úsalo cuando el oponente esté aturdido

## 🚀 ¡Disfruta luchando!

Este es un proyecto completamente funcional de Dragon Ball Super Butoden. Aunque los gráficos son simples, toda la mecánica de combate está implementada y es muy divertida de jugar.

**¡Que comience la batalla!** ⚡🥊