# lgtm-stack-skills

A collection of [Claude skills](https://www.anthropic.com/news/claude-skills) for building, documenting, and presenting technical work — observability infrastructure, chaptered tutorial sites, branded presentation decks, and Jekyll-based documentation. Each skill is independently usable; together they cover the full lifecycle of "build a thing, document it, present it."

This repository keeps both the **source** of each skill (under `skills/`, so they can be edited and version-controlled) and the **built `.skill` archives** (under `dist/`, so they can be installed directly into a Claude environment).

## Skills

### `lgtm-stack`

> Stand up a local Grafana LGTM observability stack (Loki, Grafana, Tempo, Mimir) with the OpenTelemetry Collector, plus optional Postgres and Kafka, using podman compose. Covers infrastructure templates, Collector configurations (tail sampling, cardinality control), Grafana datasource provisioning, healthcheck and networking patterns, and language-specific instrumentation snippets for Quarkus, Python, C++, and Go.

Bundles the hard-won patterns from setting up observability stacks across multiple projects — the `mem_limit` defaults that avoid compressed-oops AOT failures, the SELinux `:Z` flag for Fedora, the cardinality-control patterns at the Collector edge, the Grafana datasource provisioning that wires trace ↔ logs ↔ metrics correlation.

Triggers: "set up observability", "add monitoring", "Grafana stack", "OpenTelemetry pipeline", "podman compose with telemetry".

### `lgtm-tutorial`

> Author and extend a chapter-based technical tutorial delivered as a Jekyll/GitHub Pages site — write or revise chapters to a consistent depth standard, scaffold a runnable example per chapter, generate paired SVG + Excalidraw diagrams, run the static validation checks, and package each release iteration.

The content-authoring companion to `lgtm-jekyll`. Reach for it whenever working on tutorial content — adding a chapter, writing a runnable example, making a figure, cutting the next iteration.

Triggers: "add a chapter", "write the next example", "make a diagram for X", "package the next iteration".

### `lgtm-presentation`

> Build polished, Red Hat-branded 16:9 technical slide decks (.pptx) programmatically with pptxgenjs — Overpass / Red Hat Text / Red Hat Mono fonts, red #EE0000 accents, custom cover, textured section dividers, the Red Hat logo on every slide, thick speaker notes, status-code / reference tables, dark code slides, and matching SVG + Excalidraw + PNG diagrams from a Python Scene engine.

Builds developer-education and technical presentations in a consistent house style. The deck is JavaScript (programmatic), not hand-placed slides — repeatable, version-controllable, and easy to restyle across an entire series.

Triggers: "create a branded technical presentation", "Red Hat deck", "add a slide", "make a diagram for the deck", "lgtm presentation".

### `lgtm-jekyll`

> Scaffold and author a polished chapter-based documentation or tutorial website as a Jekyll/GitHub Pages site, in the house style of the "eBPF with Aya" book — Red Hat fonts, one configurable accent color, a card-grid homepage, two-level Part → Chapter navigation, numbered chapter pages with breadcrumb and prev/next, dark fenced code, callouts, and a paired SVG + Excalidraw diagram workflow.

The site-scaffolding skill that pairs with `lgtm-tutorial`. Use it to start a new tutorial site or build out new structural pieces (parts, navigation, themes).

Triggers: "start a documentation site", "Jekyll site", "tutorial site like the eBPF book", "card landing page".

## Installation

There are two ways to use a skill from this repo.

### Direct installation (recommended)

Download a `.skill` file from `dist/` and place it in your Claude environment's skill directory. The exact location depends on your setup:

- **Claude Code with skill support:** drop the `.skill` file into `~/.config/claude/skills/` (or your configured location)
- **Custom Claude environments:** wherever your skill loader reads from
- **Anthropic's `package_skill.py` workflow:** the `.skill` file is loadable as-is

After installation, the skill is available to Claude automatically when its description matches a user request.

### Bootstrap a new Claude environment

```bash
# Clone the repo
git clone https://github.com/patterncatalyst/lgtm-stack-skills.git
cd lgtm-stack-skills

# Copy all .skill files into your skill directory
cp dist/*.skill ~/.config/claude/skills/
```

Or install selectively:

```bash
cp dist/lgtm-stack.skill ~/.config/claude/skills/
```

## Development

The `skills/` directory holds the source for each skill as editable directories. Make changes there, then re-package.

### Editing a skill

1. Edit files in `skills/<skill-name>/`
2. Re-package: `./scripts/package.sh <skill-name>`
3. Test: copy the resulting `dist/<skill-name>.skill` into your Claude environment and verify behavior
4. Commit both the source changes and the rebuilt `.skill` artifact

```bash
# Example: tweak the lgtm-stack skill
vim skills/lgtm-stack/templates/compose-lgtm-only.yaml
./scripts/package.sh lgtm-stack

git add skills/lgtm-stack/ dist/lgtm-stack.skill
git commit -m "lgtm-stack: tighten compose-lgtm-only healthcheck timing"
```

### Adding a new skill

1. Create a new directory under `skills/`:
   ```bash
   mkdir -p skills/my-new-skill
   ```

2. Add the required `SKILL.md` at the root of that directory. It must have YAML frontmatter with `name` and `description`:
   ```yaml
   ---
   name: my-new-skill
   description: One paragraph describing what this skill does and when to trigger it. Be pushy with trigger phrases — Claude tends to under-trigger skills.
   ---

   # My New Skill
   ...
   ```

3. Add any supporting files — `templates/`, `references/`, `scripts/`, `assets/` are common subdirectories.

4. Package and commit:
   ```bash
   ./scripts/package.sh my-new-skill
   git add skills/my-new-skill/ dist/my-new-skill.skill
   git commit -m "feat: add my-new-skill skill"
   ```

The packaging script will validate that `SKILL.md` exists and refuse to build a skill without one.

### Anatomy of a skill

Each skill has at minimum:

```
my-skill/
└── SKILL.md         # Required: YAML frontmatter + Markdown body
```

Larger skills typically also have:

```
my-skill/
├── SKILL.md
├── references/      # Detailed docs that SKILL.md points to as needed
├── templates/       # Files to copy into user projects
├── scripts/         # Executable helpers the skill invokes
└── assets/          # Static files (images, fonts, brand assets)
```

The `SKILL.md` should be under ~500 lines. Detail belongs in `references/` files that SKILL.md links to — Claude reads them only when relevant, keeping the main skill context lightweight. See the existing skills for working examples of this pattern.

## Repo layout

```
lgtm-stack-skills/
├── README.md          # This file
├── LICENSE            # MIT
├── .gitignore         # JetBrains, VS Code, OS junk
├── scripts/
│   └── package.sh     # Build .skill files from skills/
├── skills/            # Editable source directories
│   ├── lgtm-stack/
│   ├── lgtm-tutorial/
│   ├── lgtm-presentation/
│   └── lgtm-jekyll/
└── dist/              # Built .skill archives (committed for direct install)
    ├── lgtm-stack.skill
    ├── lgtm-tutorial.skill
    ├── lgtm-presentation.skill
    └── lgtm-jekyll.skill
```

Both `skills/` and `dist/` are tracked in git. The source is the authoritative version; the `.skill` artifacts in `dist/` are committed so consumers can grab them without running the packaging script.

## Versioning

This repo doesn't currently use semantic version tags for individual skills — each skill is at "current" state. When making breaking changes to a skill that other projects depend on, consider either:

- Tagging the repo before the change (`git tag pre-lgtm-stack-rewrite`)
- Maintaining the old skill under a different name (e.g., `lgtm-stack-v1`) until consumers migrate

## License

MIT. See [LICENSE](LICENSE). Use freely, adapt freely; attribution appreciated but not required.

## Contributing

This repo is primarily a personal collection but PRs are welcome. The patterns to follow:

- New skills: must have a clear, narrow triggering description; must include at least one `references/` file or `templates/` file demonstrating the skill's value beyond what's in `SKILL.md`
- Skill edits: explain the change in the commit message; include rebuilt `.skill` artifact in the same commit as the source change
- Documentation: keep `README.md` up to date with new or renamed skills
