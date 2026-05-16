# A2UI Component Catalog Reference

> All examples use **v0.9 syntax** (primary). See `protocol.md` for v0.8 differences.

## Component Structure (Adjacency List Model)

Components are a **flat list with ID references** — NOT nested trees. This is LLM-friendly and supports incremental updates.

Every component has:
- **`id`** (required): Unique identifier within the surface
- **`component`** (required): Component type string (e.g., `"Text"`, `"Button"`)
- **Properties**: Type-specific configuration
- **`weight`** (optional): Flex-grow value when inside Row/Column
- **`accessibility`** (optional): Accessibility attributes

---

## Layout Components

### Row
Horizontal layout. Children arranged left-to-right.

```json
{
  "id": "toolbar",
  "component": "Row",
  "children": ["btn1", "btn2", "btn3"],
  "justify": "spaceBetween",
  "align": "center"
}
```
**Properties:** `children` (array or template), `justify`, `align`

### Column
Vertical layout. Children arranged top-to-bottom.

```json
{
  "id": "content",
  "component": "Column",
  "children": ["header", "body", "footer"],
  "justify": "start",
  "align": "stretch"
}
```
**Properties:** `children` (array or template), `justify`, `align`

### List
Scrollable list. Supports static children and dynamic templates.

```json
{
  "id": "message-list",
  "component": "List",
  "children": {
    "componentId": "message-item",
    "path": "/messages"
  },
  "direction": "vertical"
}
```
**Properties:** `children` (array or template), `direction`, `align`

---

## Display Components

### Text
Display text with styling variant.

```json
{
  "id": "title",
  "component": "Text",
  "text": "Welcome to A2UI",
  "variant": "h1"
}
```
**Properties:** `text` (string or DataBinding), `variant`
**Variants:** `h1`, `h2`, `h3`, `h4`, `h5`, `caption`, `body` (default: `body`)

> Simple Markdown formatting is supported in text (without HTML, images, or links).

### Image
Display images from URLs.

```json
{
  "id": "hero",
  "component": "Image",
  "url": "https://example.com/hero.png",
  "fit": "cover",
  "variant": "hero"
}
```
**Properties:** `url` (string or DataBinding), `description` (accessibility), `fit`, `variant`
**Fit values:** `contain`, `cover`, `fill`, `none`, `scaleDown`
**Variants:** `icon`, `avatar`, `smallFeature`, `mediumFeature`, `largeFeature`, `header`

### Icon
Display icons from the standard set.

```json
{
  "id": "check-icon",
  "component": "Icon",
  "name": "check"
}
```
**Properties:** `name` (string or DataBinding)

### Divider
Visual separator line.

```json
{
  "id": "separator",
  "component": "Divider",
  "axis": "horizontal"
}
```
**Properties:** `axis` (`horizontal` or `vertical`)

---

## Interactive Components

### Button
Clickable button that triggers an action.

```json
{
  "id": "submit-btn",
  "component": "Button",
  "child": "submit-text",
  "variant": "primary",
  "action": {
    "event": {
      "name": "submit_form",
      "context": {
        "data": { "path": "/form" }
      }
    }
  }
}
```
**Properties:** `child` (component ID for label), `variant`, `action`, `checks`
**Variants:** `primary`, `borderless`

> Button requires a `child` component (usually a Text) for its label.
> Button can have `checks` for client-side validation (see actions.md).

### TextField
Text input field.

```json
{
  "id": "email-input",
  "component": "TextField",
  "label": "Email Address",
  "value": { "path": "/user/email" },
  "textFieldType": "shortText"
}
```
**Properties:** `label` (string), `value` (string or DataBinding), `textFieldType`, `validationRegexp`
**Types:** `shortText`, `longText`, `number`, `obscured`, `date`

### CheckBox
Boolean toggle.

```json
{
  "id": "terms-checkbox",
  "component": "CheckBox",
  "label": "I agree to the terms",
  "value": { "path": "/form/agreedToTerms" }
}
```
**Properties:** `label` (string), `value` (DataBinding, boolean)

### Slider
Numeric range input.

```json
{
  "id": "volume",
  "component": "Slider",
  "value": { "path": "/settings/volume" },
  "min": 0,
  "max": 100
}
```
**Properties:** `value` (DataBinding), `min`, `max`

### DateTimeInput
Date and/or time picker.

```json
{
  "id": "date-picker",
  "component": "DateTimeInput",
  "value": { "path": "/booking/date" },
  "enableDate": true,
  "enableTime": false
}
```
**Properties:** `value` (DataBinding), `enableDate`, `enableTime`

### ChoicePicker
Select options from a list (replaces v0.8 `MultipleChoice`).

```json
{
  "id": "country-select",
  "component": "ChoicePicker",
  "options": [
    { "label": "USA", "value": "us" },
    { "label": "Canada", "value": "ca" }
  ],
  "selections": { "path": "/form/country" },
  "maxAllowedSelections": 1
}
```
**Properties:** `options` (array), `selections` (DataBinding), `maxAllowedSelections`

---

## Container Components

### Card
Container with elevation/border and padding.

```json
{
  "id": "info-card",
  "component": "Card",
  "child": "card-content"
}
```
**Properties:** `child` (component ID)

### Modal
Overlay dialog triggered by an entry point.

```json
{
  "id": "confirmation-modal",
  "component": "Modal",
  "trigger": "open-modal-btn",
  "content": "modal-content"
}
```
**Properties:** `trigger` (component ID), `content` (component ID)

### Tabs
Tabbed interface for switchable content panels.

```json
{
  "id": "settings-tabs",
  "component": "Tabs",
  "tabs": [
    { "title": "General", "child": "general-tab" },
    { "title": "Privacy", "child": "privacy-tab" }
  ]
}
```
**Properties:** `tabs` (array of `{ title, child }`)

---

## Children: Static vs Dynamic

**Static** — Fixed list of child IDs:
```json
{ "children": ["back-btn", "title", "menu-btn"] }
```

**Dynamic (Template)** — Generate children from data array:
```json
{
  "children": {
    "componentId": "item-template",
    "path": "/items"
  }
}
```
For each item in `/items`, the `item-template` component tree is rendered. Paths inside templates are **scoped** to the array item (e.g., `"path": "name"` resolves to `/items/0/name`).

## Values: Literal vs Data-Bound

**Literal (fixed):**
```json
{ "text": "Hello World" }
```

**Data-bound (reactive):**
```json
{ "text": { "path": "/user/name" } }
```
When `/user/name` changes, the text automatically updates.

## Best Practices

1. **Descriptive IDs**: Use `"user-profile-card"` not `"c1"`
2. **Shallow hierarchies**: Avoid deep nesting (3-4 levels max)
3. **Separate structure from content**: Use data bindings over literals for dynamic data
4. **Reuse with templates**: One template component, many instances via dynamic children
5. **Root component**: Must have `id: "root"` in v0.9
