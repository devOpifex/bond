# Orchestration

Orchestration in bond is very simple in a way.

In most other frameworks you will be provided with an API to build graphs or workflows.
Bond somewhat simplifies this by providing an `Orchestrator` which consists of an 
entry point and a callback which manages the dispatch of messages to the graph.

## Components

### Function

You can use the `Function` component to create a function which can be called by the orchestrator.
This is useful where you want the output of an llm to be processed by a traditional function,
maybe before being sent to another llm.

### Client

The `Client` component is used to create a client which can be used to call the orchestrator.

