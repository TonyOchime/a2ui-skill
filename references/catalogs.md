# A2UI Catalogs Reference

## What is a Catalog?

A catalog is a **JSON Schema file** defining the components, functions, and themes an agent can use to build A2UI surfaces. It's the contract between agent and renderer — the security boundary that restricts what the agent can render.

## The Basic Catalog

Pre-built catalog maintained by the A2UI team with general-purpose components.

- **URI:** `https://a2ui.org/specification/v0_9/basic_catalog.json`
- **Components:** Text, Image, Icon, Divider, Row, Column, List, Card, Button, TextField, CheckBox, Slider, DateTimeInput, ChoicePicker, Modal, Tabs
- **Use for:** Prototypes, demos, greenfield apps

## Catalog Schema Structure

```json
{
  "$id": "https://example.com/my_catalog/v1/catalog.json",
  "catalogId": "https://example.com/my_catalog/v1/catalog.json",
  "components": {
    "MyComponent": {
      "type": "object",
      "description": "Description for LLM",
      "properties": {
        "message": { "type": "string", "description": "The text" }
      },
      "required": ["message"]
    }
  },
  "functions": [...],
  "theme": { ... }
}
```

**Required fields:** `catalogId`

## Custom Catalog Example

```json
{
  "$id": "https://github.com/.../hello_world/v1/catalog.json",
  "components": {
    "HelloWorldBanner": {
      "type": "object",
      "description": "A simple banner greeting.",
      "properties": {
        "message": { "type": "string", "description": "The banner text." },
        "backgroundColor": { "type": "string", "default": "#f0f0f0" }
      },
      "required": ["message"]
    }
  }
}
```

**Agent output using this catalog:**

```json
[
  {
    "version": "v0.9",
    "createSurface": {
      "surfaceId": "hello",
      "catalogId": "https://github.com/.../hello_world/v1/catalog.json"
    }
  },
  {
    "version": "v0.9",
    "updateComponents": {
      "surfaceId": "hello",
      "components": [
        {
          "id": "root",
          "component": "HelloWorldBanner",
          "message": "Hello, world!",
          "backgroundColor": "#4CAF50"
        }
      ]
    }
  }
]
```

## Extending the Basic Catalog

Import all basic components and add your own:

```json
{
  "$id": "https://example.com/extended/v1/catalog.json",
  "components": {
    "allOf": [
      { "$ref": "basic_catalog_definition.json#/components" },
      {
        "SuggestionChips": {
          "type": "object",
          "description": "A list of suggested prompts",
          "properties": {
            "suggestions": { "type": "array" }
          },
          "required": ["suggestions"]
        }
      }
    ]
  }
}
```

> **Run `assemble_catalog.py`** to resolve `$ref` before publishing!

## Cherry-Picking Components

Import only specific components:

```json
{
  "components": {
    "allOf": [
      { "$ref": "basic_catalog.json#/components/Text" },
      { "MyPopup": { ... } }
    ]
  }
}
```

## Freestanding Catalogs

Catalogs **must be standalone** (no external `$ref`) for LLM inference. Use the build tool to bundle:

```bash
uv run tools/build_catalog/assemble_catalog.py \
  my_components.json \
  --output-name my_catalog \
  --catalog-id "https://example.com/my_catalog/v1" \
  --version 0.9 \
  --extend-basic-catalog \
  --out-dir dist
```

**Options:**
- `--extend-basic-catalog` — Include all basic catalog components
- `--version` — `0.9` or `0.10`
- `--catalog-id` — Custom URI (defaults to `urn:a2ui:catalog:<name>`)

## Catalog Negotiation

### Step 1: Agent Advertises (Optional)

In A2A AgentCard:
```json
{
  "capabilities": {
    "extensions": [{
      "uri": "https://a2ui.org/a2a-extension/a2ui/v0.8",
      "params": {
        "supportedCatalogIds": [
          "https://a2ui.org/specification/v0_9/basic_catalog.json"
        ]
      }
    }]
  }
}
```

### Step 2: Client Advertises (Required)

In message metadata:
```json
{
  "metadata": {
    "a2uiClientCapabilities": {
      "supportedCatalogIds": [
        "https://a2ui.org/specification/v0_9/basic_catalog.json"
      ]
    }
  }
}
```

### Step 3: Agent Selects

Agent picks best match in `createSurface`:
```json
{
  "createSurface": {
    "surfaceId": "main",
    "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
  }
}
```

Catalog is **locked for the lifetime** of that surface.

## Versioning

### CatalogId Convention

Use **URI** format: `https://example.com/catalogs/mysurface/v1/catalog.json`
- Globally unique, human-inspectable
- **No runtime fetching** — catalog must be known at compile/deploy time

### Breaking vs Non-Breaking Changes

**Breaking (major version bump `v1` → `v2`):**
- Adding/removing container components (drops child trees)
- Changing field types
- Adding required properties without defaults

**Non-Breaking (same major version):**
- Adding leaf components (Badge, Tooltip)
- Adding optional properties
- Removing properties
- Adding new functions/styles

### Migration Pattern

1. Client updates `supportedCatalogIds` to include both v1 and v2
2. Agents rebuilt with v2 prefer it when client supports it
3. Old agents continue matching v1

## Two-Phase Validation

1. **Agent-Side (Pre-Send):** Validate generated JSON against catalog schema before transmitting
2. **Client-Side:** Validate received JSON against local catalog definition

Failed validation → `VALIDATION_FAILED` error sent back to agent for self-correction.

## Inline Catalogs

Supported for development but **not recommended** in production. Sent via `inlineCatalogs` in client capabilities.

## Recommendations

| Use Case | Recommendation |
|----------|---------------|
| Mature frontend | Define catalog mirroring your design system |
| Greenfield app | Start with Basic Catalog, evolve later |
