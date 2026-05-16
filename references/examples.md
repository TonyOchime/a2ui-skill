# A2UI Complete Examples Reference

> All examples use **v0.9 syntax** (primary version).

## Example 1: Restaurant List (Single Column with Dynamic Template)

A complete A2UI message sequence that renders a list of restaurant cards from data.

```json
[
  {
    "version": "v0.9",
    "createSurface": {
      "surfaceId": "default",
      "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json",
      "theme": { "primaryColor": "#FF0000", "font": "Roboto" }
    }
  },
  {
    "version": "v0.9",
    "updateComponents": {
      "surfaceId": "default",
      "components": [
        {
          "id": "root",
          "component": "Column",
          "children": ["title-heading", "item-list"]
        },
        {
          "id": "title-heading",
          "component": "Text",
          "variant": "h1",
          "text": { "path": "/title" }
        },
        {
          "id": "item-list",
          "component": "List",
          "direction": "vertical",
          "children": {
            "componentId": "item-card-template",
            "path": "/items"
          }
        },
        {
          "id": "item-card-template",
          "component": "Card",
          "child": "card-layout"
        },
        {
          "id": "card-layout",
          "component": "Row",
          "children": ["card-image", "card-details"]
        },
        {
          "id": "card-image",
          "component": "Image",
          "variant": "mediumFeature",
          "weight": 1,
          "url": { "path": "imageUrl" }
        },
        {
          "id": "card-details",
          "component": "Column",
          "weight": 2,
          "children": ["template-name", "template-rating", "template-detail", "template-book-button"]
        },
        {
          "id": "template-name",
          "component": "Text",
          "variant": "h3",
          "text": { "path": "name" }
        },
        {
          "id": "template-rating",
          "component": "Text",
          "text": { "path": "rating" }
        },
        {
          "id": "template-detail",
          "component": "Text",
          "text": { "path": "detail" }
        },
        {
          "id": "template-book-button",
          "component": "Button",
          "child": "book-now-text",
          "variant": "primary",
          "action": {
            "event": {
              "name": "book_restaurant",
              "context": {
                "restaurantName": { "path": "name" },
                "imageUrl": { "path": "imageUrl" },
                "address": { "path": "address" }
              }
            }
          }
        },
        {
          "id": "book-now-text",
          "component": "Text",
          "text": "Book Now"
        }
      ]
    }
  },
  {
    "version": "v0.9",
    "updateDataModel": {
      "surfaceId": "default",
      "path": "/title",
      "value": "Found Restaurants"
    }
  },
  {
    "version": "v0.9",
    "updateDataModel": {
      "surfaceId": "default",
      "path": "/items",
      "value": [
        {
          "name": "The Fancy Place",
          "rating": "★★★★☆",
          "detail": "Fine dining experience",
          "imageUrl": "https://picsum.photos/200/300?random=1",
          "address": "123 Luxury Ave, Food City"
        },
        {
          "name": "Quick Bites",
          "rating": "★★★★☆",
          "detail": "Casual and fast",
          "imageUrl": "https://picsum.photos/200/300?random=2",
          "address": "456 Fast Lane, Quick Town"
        }
      ]
    }
  }
]
```

**Key patterns demonstrated:**
- `createSurface` with theme
- Dynamic list template (`componentId` + `path`)
- Scoped data binding inside templates (e.g., `"path": "name"` not `"/items/0/name"`)
- Button with event action and context pulling from template scope
- Multiple `updateDataModel` messages with explicit `path`

---

## Example 2: Booking Form

A form with text input, date picker, and submit button.

```json
[
  {
    "version": "v0.9",
    "createSurface": {
      "surfaceId": "booking",
      "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
    }
  },
  {
    "version": "v0.9",
    "updateComponents": {
      "surfaceId": "booking",
      "components": [
        {
          "id": "root",
          "component": "Column",
          "children": ["header", "form-card"]
        },
        {
          "id": "header",
          "component": "Text",
          "text": "Book Your Table",
          "variant": "h1"
        },
        {
          "id": "form-card",
          "component": "Card",
          "child": "form-layout"
        },
        {
          "id": "form-layout",
          "component": "Column",
          "children": ["restaurant-name", "party-size", "date-picker", "dietary-input", "submit-btn"]
        },
        {
          "id": "restaurant-name",
          "component": "Text",
          "variant": "h3",
          "text": { "path": "/restaurant/name" }
        },
        {
          "id": "party-size",
          "component": "TextField",
          "label": "Party Size",
          "value": { "path": "/booking/partySize" },
          "textFieldType": "number"
        },
        {
          "id": "date-picker",
          "component": "DateTimeInput",
          "value": { "path": "/booking/dateTime" },
          "enableDate": true,
          "enableTime": true
        },
        {
          "id": "dietary-input",
          "component": "TextField",
          "label": "Dietary Requirements",
          "value": { "path": "/booking/dietary" },
          "textFieldType": "longText"
        },
        {
          "id": "submit-btn",
          "component": "Button",
          "child": "submit-text",
          "variant": "primary",
          "action": {
            "event": {
              "name": "submit_booking",
              "context": {
                "restaurantName": { "path": "/restaurant/name" },
                "partySize": { "path": "/booking/partySize" },
                "reservationTime": { "path": "/booking/dateTime" },
                "dietary": { "path": "/booking/dietary" }
              }
            }
          }
        },
        {
          "id": "submit-text",
          "component": "Text",
          "text": "Confirm Booking"
        }
      ]
    }
  },
  {
    "version": "v0.9",
    "updateDataModel": {
      "surfaceId": "booking",
      "path": "/restaurant",
      "value": { "name": "The Fancy Place", "imageUrl": "https://picsum.photos/200/300" }
    }
  },
  {
    "version": "v0.9",
    "updateDataModel": {
      "surfaceId": "booking",
      "path": "/booking",
      "value": { "partySize": "2", "dateTime": "", "dietary": "" }
    }
  }
]
```

**Key patterns demonstrated:**
- Form with multiple input types (TextField, DateTimeInput)
- Bidirectional data binding (user edits update the data model)
- Submit button with context gathering all form fields
- Pre-populating form with initial data

---

## Example 3: Simple Confirmation

```json
[
  {
    "version": "v0.9",
    "createSurface": {
      "surfaceId": "confirmation",
      "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
    }
  },
  {
    "version": "v0.9",
    "updateComponents": {
      "surfaceId": "confirmation",
      "components": [
        {
          "id": "root",
          "component": "Card",
          "child": "confirm-layout"
        },
        {
          "id": "confirm-layout",
          "component": "Column",
          "children": ["check-icon", "confirm-title", "confirm-details"]
        },
        {
          "id": "check-icon",
          "component": "Icon",
          "name": "check_circle"
        },
        {
          "id": "confirm-title",
          "component": "Text",
          "text": "Booking Confirmed!",
          "variant": "h2"
        },
        {
          "id": "confirm-details",
          "component": "Text",
          "text": { "path": "/confirmation/summary" }
        }
      ]
    }
  },
  {
    "version": "v0.9",
    "updateDataModel": {
      "surfaceId": "confirmation",
      "path": "/confirmation",
      "value": {
        "summary": "Table for 4 at The Fancy Place on Dec 15 at 7:00 PM"
      }
    }
  }
]
```

---

## Example 4: Minimal Hello World

The simplest possible A2UI surface:

```json
[
  {
    "version": "v0.9",
    "createSurface": {
      "surfaceId": "hello",
      "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
    }
  },
  {
    "version": "v0.9",
    "updateComponents": {
      "surfaceId": "hello",
      "components": [
        {
          "id": "root",
          "component": "Text",
          "text": "Hello, World!",
          "variant": "h1"
        }
      ]
    }
  }
]
```

---

## Example 5: Agent Prompt Builder Pattern

How to structure `prompt_builder.py` for an A2UI agent:

```python
from a2ui.schema.constants import VERSION_0_9
from a2ui.schema.manager import A2uiSchemaManager
from a2ui.basic_catalog.provider import BasicCatalog
from a2ui.schema.common_modifiers import remove_strict_validation

ROLE_DESCRIPTION = (
    "You are a helpful restaurant finding assistant. "
    "Your final output MUST be a A2UI UI JSON response."
)

UI_DESCRIPTION = """
- If listing restaurants, use restaurant data from `get_restaurants` tool
  to populate `updateDataModel` with `path: "/items"` and array value.
- IMPORTANT: Always specify path when using updateDataModel.
- If 5 or fewer restaurants, use SINGLE_COLUMN_LIST template.
- If more than 5, use TWO_COLUMN_LIST template.
- If booking requested, use BOOKING_FORM template.
- If booking submitted, use CONFIRMATION template.
"""

schema_manager = A2uiSchemaManager(
    version=VERSION_0_9,
    catalogs=[
        BasicCatalog.get_config(
            version=VERSION_0_9,
            examples_path="examples/v0.9",
        )
    ],
    schema_modifiers=[remove_strict_validation],
)

instruction = schema_manager.generate_system_prompt(
    role_description=ROLE_DESCRIPTION,
    ui_description=UI_DESCRIPTION,
    include_schema=True,
    include_examples=True,
    validate_examples=True,
)
```

---

## Common Gotchas

1. **Missing `path` in `updateDataModel`** — Data update is silently ignored
2. **Missing `"version": "v0.9"`** — Required on every v0.9 message
3. **No `root` component** — v0.9 requires exactly one component with `id: "root"`
4. **Scoped vs absolute paths** — Inside templates use relative paths (`"name"` not `"/items/0/name"`)
5. **Button needs `child`** — Button label is a separate Text component referenced by ID
6. **`createSurface` before `updateComponents`** — Surface must exist before adding components
7. **Data model before render** — Send `updateDataModel` with initial values for bound fields
