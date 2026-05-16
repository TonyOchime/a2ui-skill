# A2UI Client/Renderer Setup Reference

## Available Renderers

| Renderer | Platform | v0.8 | v0.9 | Status |
|----------|----------|------|------|--------|
| **React** | Web | ✅ | ✅ | Stable |
| **Lit** (Web Components) | Web | ✅ | ✅ | Stable |
| **Angular** | Web | ✅ | ✅ | Stable |
| **Flutter** (GenUI SDK) | Mobile/Desktop/Web | ✅ | ✅ | Stable |
| **Jetpack Compose** | Android | — | — | Planned Q2 2026 |

All web renderers share **`@a2ui/web_core`** — a common foundation providing message processing, state management, and data binding.

## Installation

### React
```bash
npm install @a2ui/react @a2ui/web_core
```

**Components:**
- `<A2UISurface>` — Renders A2UI surfaces
- `useA2UI()` hook — Access message processor
- `MessageProcessor` class — Manages state

### Lit (Web Components)
```bash
npm install @a2ui/lit @a2ui/web_core
```

**Components:**
- `<a2ui-surface>` — Renders surfaces
- Lit Signals for reactive state management

### Angular
```bash
npm install @a2ui/angular @a2ui/web_core
```

**Components:**
- `A2uiRendererService` — Manages message processor
- `a2ui-v09-component-host` — Dynamic component host
- `A2UI_RENDERER_CONFIG` token — Configuration

#### Angular Setup (v0.9)

```typescript
import { ApplicationConfig } from '@angular/core';
import {
  A2UI_RENDERER_CONFIG,
  A2uiRendererService,
  minimalCatalog
} from '@a2ui/angular/v0_9';

export const appConfig: ApplicationConfig = {
  providers: [
    {
      provide: A2UI_RENDERER_CONFIG,
      useValue: {
        catalogs: [minimalCatalog],
        actionHandler: (action) => {
          console.log('Action dispatched:', action);
        }
      }
    },
    A2uiRendererService
  ]
};
```

### Flutter
```bash
flutter pub add flutter_genui
```
Uses the **GenUI SDK** which implements A2UI natively.
Docs: https://docs.flutter.dev/ai/genui

## Connecting to Agents

The client application must:

1. **Receive A2UI messages** from the agent (via transport)
2. **Process messages** using the Message Processor
3. **Send user actions** back to the agent

### Transport Options

- **A2A Protocol** — Standardized agent communication with A2UI extension
- **Server-Sent Events (SSE)** — One-way streaming
- **WebSockets** — Bidirectional real-time
- **AG UI** — Full-stack React protocol

## Custom Component Registration

Register custom components to extend the catalog:

```typescript
// Angular example
import { Catalog, DEFAULT_CATALOG } from '@a2ui/angular';

export const MY_CATALOG = {
  ...DEFAULT_CATALOG,
  HelloWorldBanner: {
    type: () => import('./hello_world_banner').then(r => r.HelloWorldBanner),
    bindings: ({ properties }) => [
      inputBinding('message', () => properties['message'] || undefined)
    ],
  },
} as Catalog;
```

```typescript
// Component implementation
import { DynamicComponent } from '@a2ui/angular';
import { Component, Input } from '@angular/core';

@Component({
  selector: 'hello-world-banner',
  template: `<div><h2>{{ message }}</h2></div>`,
})
export class HelloWorldBanner extends DynamicComponent {
  @Input() message?: string;
}
```

## Enabling Streaming

```bash
export ENABLE_STREAMING=true
npm start -- restaurant
```

## Running the Demo

```bash
# Clone repo
git clone https://github.com/google/a2ui.git && cd a2ui

# Set API key
export GEMINI_API_KEY="your_key"

# One-command demo (Lit client)
cd samples/client/lit
npm run demo:restaurant

# Or manually:
# Terminal 1: Agent
cd samples/agent/adk/restaurant_finder && uv run .
# Terminal 2: Client
cd samples/client/lit/shell && npm run dev
```

## Error Handling

Common errors:
- **Invalid Surface ID** — Surface referenced before `createSurface` received
- **Invalid Component ID** — Must be unique within a surface
- **Invalid Data Path** — Check JSON Pointer syntax
- **Schema Validation Failed** — Message doesn't match A2UI spec
