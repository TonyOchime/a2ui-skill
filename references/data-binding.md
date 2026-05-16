# A2UI Data Binding Reference

## Structure vs State

A2UI separates:
1. **UI Structure** (Components) — What the interface looks like
2. **Application State** (Data Model) — What data it displays

This enables reactive updates, data-driven UIs, reusable templates, and bidirectional binding.

## The Data Model

Each surface has a JSON object holding state:

```json
{
  "user": { "name": "Alice", "email": "alice@example.com" },
  "cart": {
    "items": [{ "name": "Widget", "price": 9.99, "quantity": 2 }],
    "total": 19.98
  }
}
```

## JSON Pointer Paths (RFC 6901)

| Path | Resolves To |
|------|------------|
| `/user/name` | `"Alice"` |
| `/cart/items/0` | `{ "name": "Widget", ... }` |
| `/cart/items/0/price` | `9.99` |

## Literal vs Path-Bound Values (v0.9)

**Literal (fixed):**
```json
{ "id": "title", "component": "Text", "text": "Welcome" }
```

**Data-bound (reactive):**
```json
{ "id": "username", "component": "Text", "text": { "path": "/user/name" } }
```

When `/user/name` changes, the text **automatically updates** — no component updates needed.

> **v0.8 difference:** Literals use `{ "literalString": "Welcome" }` wrapper. v0.9 uses plain values.

## Updating the Data Model (v0.9)

```json
{
  "version": "v0.9",
  "updateDataModel": {
    "surfaceId": "main",
    "path": "/user",
    "value": { "name": "Alice", "email": "alice@example.com" }
  }
}
```

**⚠️ CRITICAL:** Always specify `path` in `updateDataModel`. Messages without `path` are silently ignored.

**Granular updates** — update only what changed:
```json
{ "version": "v0.9", "updateDataModel": { "surfaceId": "main", "path": "/user/name", "value": "Bob" } }
```

> **v0.8 difference:** Uses `dataModelUpdate` with `contents` array of typed key-value pairs:
> `[{ "key": "name", "valueString": "Alice" }]`

## Dynamic Lists (Templates)

Render arrays of data using templates:

```json
{
  "id": "product-list",
  "component": "Column",
  "children": {
    "componentId": "product-card",
    "path": "/products"
  }
}
```

**Data:**
```json
{
  "products": [
    { "name": "Widget", "price": "$9.99" },
    { "name": "Gadget", "price": "$19.99" }
  ]
}
```

**Result:** Two cards rendered, one per product.

### Scoped Paths Inside Templates

Inside a template, paths are **scoped to the array item**:

```json
{ "id": "product-name", "component": "Text", "text": { "path": "name" } }
```

- For `/products/0`: `name` → "Widget"
- For `/products/1`: `name` → "Gadget"

Adding/removing items from the array automatically updates the rendered list.

## Input Bindings (Bidirectional)

Interactive components update the data model when the user interacts:

| Component | Property | User Action | Data Update |
|-----------|----------|-------------|-------------|
| TextField | `value: { "path": "/form/name" }` | Types "Alice" | `/form/name` = "Alice" |
| CheckBox | `value: { "path": "/form/agreed" }` | Checks box | `/form/agreed` = true |
| ChoicePicker | `selections: { "path": "/form/country" }` | Selects "CA" | `/form/country` = ["ca"] |
| Slider | `value: { "path": "/settings/vol" }` | Slides to 75 | `/settings/vol` = 75 |

### The Read/Write Contract

1. **Read (Model → View):** Component pulls value from bound path
2. **Write (View → Model):** User interaction immediately writes new value to local data model

**Synchronous:** Local model updates are synchronous — no race conditions between typing and clicking.

## String Interpolation (v0.9)

v0.9 introduces `formatString` for mixing static text with data:

```json
{
  "text": {
    "call": "formatString",
    "args": { "format": "Hello, ${/user/name}! You have ${/cart/itemCount} items." }
  }
}
```

> `${...}` interpolation is **ONLY** supported within the `formatString` function — not in general string properties.

## Best Practices

1. **Use granular updates** — update only changed paths, not entire model
2. **Organize by domain** — `{ "user": {...}, "cart": {...}, "ui": {...} }`
3. **Pre-compute display values** — send `"$19.99"` not `19.99` for formatted display
4. **Use templates for lists** — one template, many instances via dynamic children
