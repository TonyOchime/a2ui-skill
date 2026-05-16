# A2UI Protocol Reference

## What is A2UI?

A2UI (Agent-to-UI) is an open-source declarative UI protocol (Apache 2.0, by Google) that lets AI agents generate rich, interactive UIs as JSON messages. Clients render these using their own native components. It is **not** executable code — it is safe, declarative data.

**Core value:** "Safe like data, expressive like code."

## Architecture

```
Agent (LLM/ADK) → A2UI JSON Messages → Transport (A2A/SSE/WS/AG UI)
                                              ↓
Client → Message Parser → Renderer → Native UI (React/Lit/Angular/Flutter)
```

## Key Concepts

| Concept | Description |
|---------|-------------|
| **Surface** | A canvas/container for UI components (dialog, sidebar, main view) |
| **Component** | UI element (Button, TextField, Card, etc.) from a trusted catalog |
| **Data Model** | Application state — components bind to it via JSON Pointer paths |
| **Catalog** | Registry of allowed component types (security boundary) |
| **Message** | JSON object describing a UI operation |

## Message Types

### v0.9 (Primary — "Prompt First" philosophy)

| Message | Purpose |
|---------|---------|
| `createSurface` | Create a new surface, specify catalog and theme |
| `updateComponents` | Add or update UI components in a surface |
| `updateDataModel` | Update application state |
| `deleteSurface` | Remove a UI surface |

### v0.8 (Stable — "Structured Output" philosophy)

| Message | Purpose |
|---------|---------|
| `surfaceUpdate` | Define or update UI components |
| `dataModelUpdate` | Update application state |
| `beginRendering` | Signal the client to render (specifies root) |
| `deleteSurface` | Remove a UI surface |

### Client → Server Messages

| Message | Purpose |
|---------|---------|
| `action` (v0.9) / `userAction` (v0.8) | User interaction (button click, form submit) |
| `error` | Validation failure or runtime error report |

## v0.8 → v0.9 Key Differences

| Aspect | v0.8 | v0.9 |
|--------|------|------|
| **Philosophy** | Structured Output / Function Calling | Prompt-First / In-Context Schema |
| **Component format** | `"component": { "Text": { ... } }` | `"component": "Text", ...props` |
| **String values** | `{ "literalString": "Hello" }` | `"Hello"` |
| **Children** | `{ "explicitList": ["a", "b"] }` | `["a", "b"]` |
| **Data binding** | `{ "path": "/data" }` | `{ "path": "/data" }` (same) |
| **Text/Image styling** | `usageHint` | `variant` |
| **Button styling** | `primary: true` | `variant: "primary"` |
| **Action format** | `{ "name": "..." }` | `{ "event": { "name": "..." } }` |
| **Choice component** | `MultipleChoice` | `ChoicePicker` |
| **Layout props** | `distribution`, `alignment` | `justify`, `align` |
| **TextField value** | `text` | `value` |
| **Data model update** | Array of key-value pairs | Standard JSON object |
| **Surface creation** | `beginRendering` (explicit root) | `createSurface` (root = component with id "root") |
| **Catalog reference** | Implicit | Explicit `catalogId` in `createSurface` |
| **All messages** | No version field | `"version": "v0.9"` required |

## v0.9 Property Rename Summary

| Component | Old (v0.8) | New (v0.9) |
|-----------|------------|------------|
| Row/Column | `distribution` | `justify` |
| Row/Column | `alignment` | `align` |
| Modal | `entryPointChild` | `trigger` |
| Modal | `contentChild` | `content` |
| Tabs | `tabItems` | `tabs` |
| TextField | `text` | `value` |
| Many | `usageHint` | `variant` |
| Client msg | `userAction` | `action` |
| Children | `childrenProperty` | `ChildList` |
| Slider | `minValue`/`maxValue` | `min`/`max` |

## v0.10 (Draft — Under Development)

v0.10 builds on v0.9 with additional features. Check `specification/v0_10/` for current state. Key additions include expanded function support and testing catalog.

## Message Format

A2UI messages are JSON objects, typically streamed as **JSON Lines (JSONL)** — each line is a complete JSON object. They can also be sent as a JSON array.

### v0.9 Message Sequence Example

```jsonl
{"version": "v0.9", "createSurface": {"surfaceId": "main", "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"}}
{"version": "v0.9", "updateComponents": {"surfaceId": "main", "components": [...]}}
{"version": "v0.9", "updateDataModel": {"surfaceId": "main", "path": "/data", "value": {...}}}
```

## Transport Options

A2UI is transport-agnostic:

| Transport | Status | Use Case |
|-----------|--------|----------|
| **A2A Protocol** | ✅ Stable | Multi-agent systems, enterprise |
| **AG UI** | ✅ Stable | Full-stack React apps |
| **REST / SSE** | 💡 Proposed | Web streaming |
| **WebSockets** | 💡 Proposed | Real-time bidirectional |

### A2A Encoding

In A2A, A2UI messages are encoded as a `DataPart` with `mimeType: "application/json+a2ui"`. The `data` field contains a **list** of A2UI messages.

```json
{
  "kind": "data",
  "metadata": { "mimeType": "application/json+a2ui" },
  "data": [
    { "version": "v0.9", "updateComponents": { ... } }
  ]
}
```

## Schema Architecture (v0.9)

The schema is modular:
- **`common_types.json`** — Reusable primitives (IDs, paths, expressions)
- **`server_to_client.json`** — Message envelope (message types)
- **`client_to_server.json`** — Client responses (actions, errors)
- **`basic_catalog.json`** — Unified component + function catalog
- **`basic_catalog_rules.txt`** — Natural language rules for LLM prompt

## Design Principles

1. **LLM-Friendly:** Flat component list with ID references. Easy to generate incrementally.
2. **Framework-Agnostic:** Agent sends abstract component tree. Client maps to native widgets.
3. **Separation of Concerns:** UI structure, application state, client rendering are separate layers.
4. **Security:** Declarative data, not code. Agent can only use components from client's trusted catalog.
