# Domain Docs

BeeKeeper uses a **single-context** domain documentation layout.

## Layout & Reading Rules

- `GLOSSARY.md` at the repository root (if present): canonical terminology for BeeKeeper concepts (e.g., Planner Mode, Integrator Mode, frontier tickets, 0-token gates).
- `docs/adr/` at the repository root (if present): Architecture Decision Records for hard-to-reverse workflow, portability, or platform trade-offs.

## Consumer Rules

- If `GLOSSARY.md` or `docs/adr/` does not yet exist, **proceed silently** — do not create them upfront. Use `/domain-modeling` or `/grill-with-docs` to create them lazily when durable terms or architectural decisions crystallize.
- When `GLOSSARY.md` exists, reuse its exact terms in specs, tickets, skill instructions, and documentation.
- When an existing ADR conflicts with a proposed change, call out the conflict explicitly instead of silently overriding it.
