# A2UI + ADK Integration Reference (Python)

## Overview

The `a2ui-agent-sdk` Python package integrates with Google ADK to enable agents that generate rich A2UI interfaces. The SDK handles schema management, prompt engineering, JSON parsing, validation, and streaming.

## Installation

```bash
pip install a2ui-agent-sdk google-adk
```

## Core Classes

| Class | Purpose |
|-------|---------|
| `A2uiSchemaManager` | Central coordinator — loads catalogs, manages versions, generates system prompts |
| `CatalogConfig` | Metadata for a component catalog (name, schema path, examples path) |
| `A2uiCatalog` | Processed catalog — validation and LLM instruction rendering |
| `BasicCatalog` | Pre-built basic catalog provider |
| `A2uiStreamParser` | Incremental streaming parser for real-time UI updates |

## Step-by-Step Integration

### Step 1: Initialize Schema Manager

```python
from a2ui.schema.constants import VERSION_0_9
from a2ui.schema.manager import A2uiSchemaManager, CatalogConfig
from a2ui.basic_catalog.provider import BasicCatalog
from a2ui.schema.common_modifiers import remove_strict_validation

# Basic catalog
schema_manager = A2uiSchemaManager(
    version=VERSION_0_9,
    catalogs=[
        BasicCatalog.get_config(
            version=VERSION_0_9,
            examples_path="examples/v0.9"
        )
    ],
    schema_modifiers=[remove_strict_validation],  # Optional: relaxes strict validation
)

# Custom catalog
custom_config = CatalogConfig.from_path(
    name="my_catalog",
    catalog_path="path/to/catalog.json",
    examples_path="path/to/examples"
)
schema_manager = A2uiSchemaManager(
    version=VERSION_0_9,
    catalogs=[BasicCatalog.get_config(version=VERSION_0_9), custom_config],
)
```

### Step 2: Generate System Prompt

```python
instruction = schema_manager.generate_system_prompt(
    role_description="You are a helpful restaurant finding assistant...",
    workflow_description="Analyze the request and return UI...",  # Optional
    ui_description="""
    - If listing restaurants, use the SINGLE_COLUMN_LIST template
    - If booking, use the BOOKING_FORM template
    - Always populate updateDataModel with path specified
    """,
    include_schema=True,       # Injects JSON schema into prompt
    include_examples=True,     # Injects few-shot examples
    validate_examples=True,    # Validates examples against schema
    # Optional: prune schema to save tokens
    allowed_components=["Text", "Button", "Card", "Column", "Row"],
    allowed_messages=["CreateSurfaceMessage", "UpdateSurfaceMessage"],
)
```

### Step 3: Build ADK Agent

```python
from google.adk.agents.llm_agent import LlmAgent
from google.adk.models.lite_llm import LiteLlm

agent = LlmAgent(
    model=LiteLlm(model="gemini/gemini-2.5-flash"),
    name="restaurant_agent",
    description="An agent that finds restaurants and helps book tables.",
    instruction=instruction,
    tools=[get_restaurants],
)
```

Or with direct Gemini model:

```python
agent = LlmAgent(
    model='gemini-2.5-flash',
    name="restaurant_agent",
    instruction=instruction,
    tools=[get_restaurants],
)
```

### Step 4: Build Runner

```python
from google.adk.runners import Runner
from google.adk.artifacts import InMemoryArtifactService
from google.adk.sessions import InMemorySessionService
from google.adk.memory.in_memory_memory_service import InMemoryMemoryService

runner = Runner(
    app_name="Restaurant Agent",
    agent=agent,
    artifact_service=InMemoryArtifactService(),
    session_service=InMemorySessionService(),
    memory_service=InMemoryMemoryService(),
)
```

## Parsing & Validation

### Option A: Full-Response Parsing

Wait for complete LLM response, then parse and validate:

```python
from a2ui.parser.parser import parse_response
from a2ui.a2a.parts import parse_response_to_parts

# Parse full response into A2A parts (text + A2UI data)
final_parts = parse_response_to_parts(full_text, fallback_text="OK.")

# Or manually parse and validate:
response_parts = parse_response(full_text)
for part in response_parts:
    if part.a2ui_json:
        selected_catalog.validator.validate(part.a2ui_json)
```

### Option B: Incremental Streaming (Advanced)

Sub-second UI updates — parse chunks as they arrive:

```python
from google.adk.agents import run_config
from a2ui.parser.streaming import A2uiStreamParser
from a2ui.a2a.parts import stream_response_to_parts

# Enable streaming mode in ADK
run_cfg = run_config.RunConfig(
    streaming_mode=run_config.StreamingMode.SSE
)

# Create stream parser
parser = A2uiStreamParser(catalog=selected_catalog)

# Stream tokens from LLM
async def token_stream():
    async for event in runner.run_async(
        user_id=user_id, session_id=session_id,
        run_config=run_cfg, new_message=message,
    ):
        if event.content and event.content.parts:
            for p in event.content.parts:
                if p.text:
                    yield p.text

# Stream A2UI parts to client
async for part in stream_response_to_parts(parser, token_stream()):
    yield {"is_task_complete": False, "parts": [part]}
```

> `A2uiStreamParser` performs content-based change detection — components are only re-yielded if content changes.

## Version Negotiation (A2A)

Negotiate which A2UI version to use based on client capabilities:

```python
from a2ui.a2a.extension import try_activate_a2ui_extension, get_a2ui_agent_extension

# In agent executor:
active_ui_version = try_activate_a2ui_extension(context, agent_card)

if active_ui_version:
    runner = ui_runners[active_ui_version]
    schema_manager = schema_managers[active_ui_version]
else:
    runner = text_runner  # Fallback to text-only
```

### Building AgentCard with A2UI Extension

```python
from a2a.types import AgentCapabilities, AgentCard

extensions = []
for version, sm in schema_managers.items():
    ext = get_a2ui_agent_extension(
        version,
        sm.accepts_inline_catalogs,
        sm.supported_catalog_ids,
    )
    extensions.append(ext)

agent_card = AgentCard(
    name="My Agent",
    capabilities=AgentCapabilities(streaming=True, extensions=extensions),
    ...
)
```

## Multi-Version Support

Pre-configure schema managers and runners for each version:

```python
from a2ui.schema.constants import VERSION_0_8, VERSION_0_9

schema_managers = {
    VERSION_0_8: A2uiSchemaManager(version=VERSION_0_8, catalogs=[...]),
    VERSION_0_9: A2uiSchemaManager(version=VERSION_0_9, catalogs=[...]),
}
ui_runners = {
    VERSION_0_8: build_runner(build_agent(schema_managers[VERSION_0_8])),
    VERSION_0_9: build_runner(build_agent(schema_managers[VERSION_0_9])),
}

# At runtime, select based on negotiation
version = try_activate_a2ui_extension(context, agent_card)
runner = ui_runners.get(version, text_runner)
```

## Validation & Retry Loop

```python
max_retries = 1
attempt = 0

while attempt <= max_retries:
    attempt += 1
    # Run LLM, collect response
    full_response = await run_agent(query)

    try:
        response_parts = parse_response(full_response)
        for part in response_parts:
            if part.a2ui_json:
                selected_catalog.validator.validate(part.a2ui_json)
        # Valid — send to client
        yield {"is_task_complete": True, "parts": parse_response_to_parts(full_response)}
        return
    except (ValueError, json.JSONDecodeError, jsonschema.ValidationError) as e:
        if attempt <= max_retries:
            query = (
                f"Your previous response was invalid. {e}. "
                "You MUST generate valid A2UI JSON. Retry the original request."
            )
```

## Dynamic Catalogs (Context-Aware)

For agents that need different catalogs based on user request:

```python
# Store catalog in session state
async def _prepare_session(self, context, run_request, runner):
    capabilities = context.message.metadata.get("a2ui_client_capabilities")
    a2ui_catalog = self.schema_manager.get_selected_catalog(
        client_ui_capabilities=capabilities
    )
    examples = self.schema_manager.load_examples(a2ui_catalog, validate=True)

    await runner.session_service.append_event(session, Event(
        actions=EventActions(state_delta={
            "system:a2ui_enabled": True,
            "system:a2ui_catalog": a2ui_catalog,
            "system:a2ui_examples": examples,
        })
    ))

# Access via providers
def get_a2ui_catalog(ctx):
    return ctx.state.get("system:a2ui_catalog")
```

## Key Imports Cheatsheet

```python
# Schema management
from a2ui.schema.constants import VERSION_0_8, VERSION_0_9, A2UI_OPEN_TAG, A2UI_CLOSE_TAG
from a2ui.schema.manager import A2uiSchemaManager, CatalogConfig
from a2ui.basic_catalog.provider import BasicCatalog
from a2ui.schema.common_modifiers import remove_strict_validation

# Parsing
from a2ui.parser.parser import parse_response, ResponsePart
from a2ui.parser.streaming import A2uiStreamParser

# A2A integration
from a2ui.a2a.extension import try_activate_a2ui_extension, get_a2ui_agent_extension
from a2ui.a2a.parts import parse_response_to_parts, stream_response_to_parts, create_a2ui_part

# ADK
from google.adk.agents.llm_agent import LlmAgent
from google.adk.agents import run_config
from google.adk.runners import Runner
from google.adk.models.lite_llm import LiteLlm

# A2A types
from a2a.types import AgentCapabilities, AgentCard, AgentSkill, DataPart, Part, TextPart
from a2a.server.agent_execution import AgentExecutor, RequestContext
```

## Environment Variables

```bash
export GEMINI_API_KEY="your_key"        # For Gemini API
export GOOGLE_API_KEY="your_key"        # Alternative
export LITELLM_MODEL="gemini/gemini-2.5-flash"  # Model selection
```

## Project Structure (Typical)

```
my_a2ui_agent/
├── __init__.py
├── __main__.py
├── agent.py              # Agent class with schema manager + runner
├── agent_executor.py     # A2A AgentExecutor (handles events)
├── prompt_builder.py     # Role/UI descriptions
├── tools.py              # ADK tools
├── .env                  # API keys
├── pyproject.toml
└── examples/
    └── v0.9/
        ├── single_column_list.json
        ├── booking_form.json
        └── confirmation.json
```
