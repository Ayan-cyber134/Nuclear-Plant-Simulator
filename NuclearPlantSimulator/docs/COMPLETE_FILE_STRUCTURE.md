# Complete project structure

- `.github/workflows/release.yml` — CI build and tagged release workflow.
- `assets/ui/` — scalable SVG branding and interface icons.
- `assets/materials/` — material library notes and future Godot resources.
- `assets/models/` — optional imported models; runtime procedural geometry is the fallback.
- `scenes/Main.tscn` — game entry scene.
- `scenes/ui/` — reusable UI component scenes.
- `scripts/Main.gd` — game composition, HUD and interaction routing.
- `scripts/data/GuidebookData.gd` — in-game guidebook chapters.
- `scripts/data/FacilityCatalog.gd` — facility directory metadata.
- `scripts/player/Player.gd` — first-person and mobile movement.
- `scripts/systems/PlantSimulation.gd` — fictional game simulation.
- `scripts/systems/SaveManager.gd` — local career save/load.
- `scripts/ui/` — interactive terminals, directory, pause panel and status cards.
- `scripts/world/World.gd` — generated 3D facility environment.

All simulation content is fictional and simplified. It is not a plant design, operating procedure,
safety analysis, or engineering training system.
