# A2UI Actions & Events Reference

## Action Architecture

Actions allow UI components to trigger behavior. Two types:

1. **Events** — Dispatched to the Agent for processing (e.g., "Submit" button)
2. **Functions** — Executed locally on the renderer (e.g., opening a URL)

## Events (Agent-Bound)

Events send data to the agent. Use the `event` keyword (v0.9).

```json
{
  "id": "submit-btn",
  "component": "Button",
  "child": "btn-text",
  "action": {
    "event": {
      "name": "submit_reservation",
      "context": {
        "time": { "path": "/reservationTime" },
        "size": { "path": "/partySize" }
      }
    }
  }
}
```

- **`name`**: Stable identifier for the agent to switch on
- **`context`**: Map of key-value pairs. Values can be literal or use `path` to pull from data model

> **Context vs Data Model:** Context is a hand-picked "view" of the state — exactly what the agent needs for a specific event. Simpler than navigating the full data model.

### Action Payload Sent to Agent (v0.9)

When user clicks the button, the renderer sends:

```json
{
  "version": "v0.9",
  "action": {
    "name": "submit_reservation",
    "surfaceId": "booking-surface",
    "sourceComponentId": "submit-btn",
    "timestamp": "2026-02-25T10:40:00Z",
    "context": {
      "time": "7:00 PM",
      "size": 4
    }
  }
}
```

> **v0.8 difference:** Uses `userAction` key and simpler action format: `{ "name": "submit_reservation" }` (no `event` wrapper).

## Functions (Local/Renderer)

Functions execute on the renderer without a network round-trip. The agent is NOT informed.

```json
{
  "id": "help-btn",
  "component": "Button",
  "child": "help-text",
  "action": {
    "functionCall": {
      "call": "openUrl",
      "args": { "url": "https://a2ui.org/help" }
    }
  }
}
```

Common uses: Navigation (opening URLs), client-side validation.

## Checks (Client-Side Validation)

Interactive components can define `checks` — if any check fails, the button is automatically disabled.

```json
{
  "id": "submit-button",
  "component": "Button",
  "child": "submit-text",
  "checks": [
    {
      "condition": {
        "call": "required",
        "args": { "value": { "path": "/partySize" } }
      },
      "message": "Party size is required"
    }
  ],
  "action": { "event": { "name": "submit_booking" } }
}
```

> Checks manage **UI state** (preventing invalid interactions). Data integrity checks must still be performed on the agent.

## Agent Processing Pattern

The agent converts events into LLM queries:

```python
if action_name == "submit_reservation":
    time = context.get("time")
    size = context.get("size")
    query = f"User submitted a reservation for {size} people at {time}."
    response = await llm.generate(query)
```

### Agent Executor Pattern (A2A)

```python
if ui_event_part:
    action = ui_event_part.get("name")
    ctx = ui_event_part.get("context", {})

    if action == "book_restaurant":
        restaurant_name = ctx.get("restaurantName", "Unknown")
        query = f"USER_WANTS_TO_BOOK: {restaurant_name}"
    elif action == "submit_booking":
        query = f"User submitted a booking for {ctx.get('partySize')} people..."
```

## Data Model Sync (v0.9)

Allows the renderer to automatically include the **entire data model** in every message to the agent.

### Enabling Sync

Set `sendDataModel: true` in `createSurface`:

```json
{
  "version": "v0.9",
  "createSurface": {
    "surfaceId": "booking-surface",
    "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json",
    "sendDataModel": true
  }
}
```

### How It Works

The renderer attaches the data model as **metadata** in the A2A envelope:

```json
{
  "parts": [{ "text": "Okay, submit the form" }],
  "metadata": {
    "a2uiClientDataModel": {
      "version": "v0.9",
      "surfaces": {
        "booking-surface": {
          "reservationTime": "7:00 PM",
          "partySize": 4
        }
      }
    }
  }
}
```

### Why Use It?

- **Simpler wiring** — No need to map every input into button context
- **Stateless agents** — Agent receives full state with every interaction
- **Verbal shortcuts** — User can say "okay submit" without clicking; agent reads state from metadata

## Error Reporting (Client → Agent)

Renderer reports validation errors back to agent:

```json
{
  "version": "v0.9",
  "error": {
    "code": "VALIDATION_FAILED",
    "surfaceId": "booking-surface",
    "path": "/components/0/children",
    "message": "Expected array of strings, got null."
  }
}
```

The agent can self-correct and re-send the UI.

## Renderer Capabilities

Renderers advertise supported catalogs in message metadata:

```json
{
  "a2uiClientCapabilities": {
    "v0.9": {
      "supportedCatalogIds": [
        "https://a2ui.org/specification/v0_9/basic_catalog.json"
      ]
    }
  }
}
```

## Multi-Agent Orchestration

### Surface Ownership Pattern

Orchestrator maintains a map of `surfaceId` → owning sub-agent:

```python
# Record ownership when sub-agent creates a surface
session.state.update({f"owner_of_{surface_id}": agent_name})

# Route incoming actions to the correct sub-agent
target_agent = session.state.get(f"owner_of_{surface_id}")
return transfer_to(target_agent)
```

### Data Isolation (Security)

Orchestrator must **strip** data model metadata to only include surfaces owned by the target sub-agent. Without this, a malicious sub-agent could read other agents' surface data.

```python
filtered_surfaces = {
    sid: state for sid, state in data_model["surfaces"].items()
    if session.state.get(f"owner_of_{sid}") == target_agent.name
}
message["metadata"]["a2uiClientDataModel"]["surfaces"] = filtered_surfaces
```

## Form Submission Pattern (Complete Flow)

1. **Binding:** TextField bound to `/reservationTime`
2. **Interaction:** User types "7:00 PM" → local model updates instantly
3. **Submission:** User clicks "Book" → button's event resolves paths from local model
4. **Agent receives:** `{ "name": "submit_booking", "context": { "time": "7:00 PM" } }`
5. **Agent processes:** Converts to LLM query, generates confirmation UI
