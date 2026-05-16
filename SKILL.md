---
name: a2ui-guide
description: >
  MUST READ before building agents that generate rich UI via A2UI protocol.
  A2UI (Agent-to-UI) declarative protocol reference — message types, component catalog,
  data binding, actions, ADK integration, client renderers, and catalog management.
  Covers v0.8 (stable), v0.9 (primary), and v0.10 (draft).
  Use when building ADK agents that output A2UI JSON for rendering on web/mobile/desktop.
metadata:
  license: Apache-2.0
  author: oktony
  source: https://github.com/google/A2UI
---

# A2UI Guide — Agent-to-UI Protocol

> **A2UI is a declarative UI protocol for agent-driven interfaces.**
> Agents generate JSON messages describing UI intent. Clients render them natively
> (React, Angular, Lit, Flutter) using trusted component catalogs. No code execution.

## Reference Files

| File | Contents |
|------|----------|
| `references/protocol.md` | Protocol overview, message types (v0.8/v0.9), version differences, architecture |
| `references/components.md` | Full Basic Catalog component cheatsheet — all components with v0.9 syntax |
| `references/data-binding.md` | Data model, JSON Pointer paths, reactive bindings, dynamic lists, input bindings |
| `references/actions.md` | Events vs Functions, action wiring, checks, data model sync, orchestration |
| `references/adk-integration.md` | Python ADK agent integration — A2uiSchemaManager, parsing, streaming, validation |
| `references/client-setup.md` | Client renderer setup — React, Lit, Angular, Flutter packages and patterns |
| `references/catalogs.md` | Catalog architecture, custom catalogs, negotiation, versioning, build tools |
| `references/examples.md` | Complete working examples — restaurant list, booking form, dynamic templates |

Read the relevant reference file(s) for the task at hand.

## Quick Start (ADK + A2UI in 30 seconds)

```python
from a2ui.schema.constants import VERSION_0_9
from a2ui.schema.manager import A2uiSchemaManager
from a2ui.basic_catalog.provider import BasicCatalog
from google.adk.agents.llm_agent import LlmAgent

schema_manager = A2uiSchemaManager(
    version=VERSION_0_9,
    catalogs=[BasicCatalog.get_config(version=VERSION_0_9, examples_path="examples/v0.9")],
)

instruction = schema_manager.generate_system_prompt(
    role_description="You are a helpful assistant...",
    ui_description="Use cards for results, forms for input...",
    include_schema=True,
    include_examples=True,
)

root_agent = LlmAgent(
    model='gemini-2.5-flash',
    name="my_agent",
    instruction=instruction,
    tools=[...],
)
```

## Key Rules

1. **v0.9 is the primary version** — use flat component format (`"component": "Text"`) not nested wrappers
2. **Root component must have id `"root"`** in v0.9
3. **Always specify `path` in `updateDataModel`** — messages without path are ignored
4. **Wrap A2UI JSON** in `<a2ui>` / `</a2ui>` tags in LLM output for parsing
5. **Validate against schema** before sending to client — use `selected_catalog.validator.validate()`
6. **Install SDK**: `pip install a2ui-agent-sdk` (agent side), `npm install @a2ui/react` or `@a2ui/lit` or `@a2ui/angular` (client side)
