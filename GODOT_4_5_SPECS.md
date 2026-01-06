# Godot 4.5.1 Verified Feature Specifications
This file acts as the "Source of Truth" for the AI Agent. Only features listed here are considered valid "New" features. For everything else, fallback to stable Godot 4.2+ knowledge.

## GDScript Features
1.  **Typed Dictionaries**
    *   Syntax: `var dict: Dictionary[KeyType, ValueType] = {}`
    *   Example: `var scores: Dictionary[String, int] = {"P1": 100}`
    
2.  **Variadic Arguments**
    *   Syntax: `func name(required_arg, ...variadic_args: Array):`
    *   Usage: Useful for summing, logging, or passing pass-through arguments.
    
3.  **Abstract Classes**
    *   Syntax: `@abstract class_name MyClass`
    *   **Constraint:** `@abstract` methods may have parser issues with bodies. Use `push_error("Not implemented")` in a standard function if the `@abstract func` syntax fails.

4.  **Deep Duplication**
    *   Method: `my_array.duplicate_deep()`
    *   Usage: recursively copies nested Arrays/Dictionaries/Resources.

5.  **Tooling**
    *   **Inspector Buttons:** Use `@export_tool_button("Text")` if supported by the specific build. 
    *   **Fallback:** If that fails, use the Boolean Setter Pattern:
        ```gdscript
        @export var btn: bool = false:
            set(v): if v: my_func(); btn = false
        ```

## Engine Features
*   **Version Tag:** `project.godot` features should include `"4.5"`.

## Best Practices & Guidelines

### 1. Typed Dictionaries
*   **DO** use for critical data structures (Inventory, Stats, Save Data) to catch bugs early.
*   **DO NOT** use for generic JSON parsing where keys might be unpredictable (use standard 'Dictionary').
*   **WHY?** Performance is better, and the Editor gives autocomplete suggestions.

### 2. Abstract Classes
*   **DO** use for core architecture: 'BaseEnemy', 'BaseWeapon', 'State'.
*   **DO NOT** use for single-use scripts (e.g., 'MainMenuLogic'). It adds unnecessary complexity.
*   **DO NOT** nest deeper than 3 levels (e.g., 'Node -> Entity -> Enemy -> FlyingEnemy'). Godot prefers Composition over deep Inheritance.

### 3. Variadic Arguments (...)
*   **DO** use for utility functions: 'Math.sum()', 'Logger.log()', or signal proxies.
*   **DO NOT** use for core game loop logic (e.g., '_process'). Allocating the array every frame is a performance risk.

### 4. Tooling (@tool)
*   **DO** use 'Engine.is_editor_hint()' to protect game logic (physics/timers) from running in the editor.
*   **DO NOT** spawn physics bodies in '@tool' scripts without cleanup; they can leak into the scene file.

## Advanced Engine Features (4.5+)
*   **Stencil Buffer:** Use for portals, magical masks, and selective rendering effects.
*   **Logger Class:** Extend the new 'Logger' class to intercept engine errors for custom debug consoles in release builds.
*   **FoldableContainer:** Use this new UI node for collapsible menus (inventory categories, settings).
*   **TileMap Physics:** 4.5 automatically chunks and merges 2D TileMap collision shapes for performance.

## Community Optimization Tips
*   **Tweens vs AnimationPlayer:** For simple scripted movement or UI pops, ALWAYS use 'create_tween()' instead of an 'AnimationPlayer' node. It is lighter and cleaner.
*   **Groups for Decoupling:** Prefer 'get_tree().call_group("Enemies", "take_damage")' over direct node references when managing hordes.
*   **Iterative Logic:** Avoid deep recursion in GDScript; use iterative loops to prevent stack overflows.

## Architectural Safety Patterns

### 1. Resource-Driven Design
*   **Concept:** Use custom resources ('class_name ItemData extends Resource') to define static game data (Stats, Loot Tables, Enemy Configs).
*   **Rule:** Resources should generally be *data containers*. Avoid putting complex game state logic inside Resources unless they are purely functional.
*   **Benefit:** Allows designers to balance the game via the Inspector without touching code.

### 2. The 'Safe Await' Pattern
*   **Problem:** Awaiting a signal on an object that gets freed causes a crash or infinite hang.
*   **Solution:** Always check validity or use a timeout race.
    ```gdscript
    # Bad
    await enemy.died
    
    # Good
    if is_instance_valid(enemy):
        await enemy.died
    ```

### 3. Strict Export Hints
*   **Rule:** Never use bare '@export var'. Always provide hints to help the Level Designer.
    *   '@export_file("*.tscn") var level_path: String'
    *   '@export_range(0.0, 1.0, 0.1) var volume: float'
    *   '@export_multiline var description: String'

### 4. Dependency Injection
*   **Concept:** Avoid 'get_node("../../Player")'.
*   **Rule:** Pass dependencies down from a Manager/Parent via functions or '@export' assignment.
*   **Pattern:** 'func initialize(target_player: Player, config: GameConfig):'
