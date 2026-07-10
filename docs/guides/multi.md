# Multi-agent

A multi-agent setup uses one client as an orchestrator that routes incoming
messages to specialised sub-agents. In bond, this is done by `add()`-ing a
client into another client: the inner client is automatically exposed as a
tool on the outer one. Its `set_name()` becomes the tool name and its
`set_description()` becomes the tool description, so make sure both are set
on every sub-agent.

The orchestrator decides which sub-agent to invoke through normal tool use.
When you run `tool_call()` on a routing call, bond forwards the message to
the chosen sub-agent, calls `send()` on it, and serialises the response back
as a tool result the orchestrator can read on its next turn.

This works on both providers; the only difference is how you walk the
response - `r@content` on Anthropic, `r@calls` on OpenAI.

!> A sub-agent without `set_name()` becomes a tool with an empty name, which
the provider will reject. Set both name and description on every sub-agent.

## How the wrapping works

`add(orchestrator, computer)` builds a `Tool` whose schema is a single required
string called `message`. When the orchestrator calls it, bond adds that string
to the sub-agent as a `MessageUser`, calls `send()` on the sub-agent, serialises
the reply to JSON, and hands it back as the tool result.

Because a sub-agent is wrapped as a tool, `add()` here is copy-on-modify: assign
the result, or the sub-agent is silently lost. See [Clients](/guides/clients.md).

!> The two providers differ in whether a sub-agent remembers previous calls.
An **OpenAI** sub-agent has its history cleared after every dispatch, so each
call is independent; pass `clear = FALSE` to keep it. An **Anthropic**
sub-agent never clears, so its history grows with each dispatch, and it takes
no `clear` argument. Passing one is silently ignored. If an Anthropic sub-agent
must be stateless, call `clear_messages()` on it yourself between turns.

## Anthropic

```r
library(bond)

orchestrator <- Anthropic()
orchestrator <- set_system(
  orchestrator,
  "You orchestrate and manage different agents, your job is to correct dispatch input messages to the correct agent using your tools."
)

computer <- Anthropic()
computer <- set_system(
  computer,
  "You are a computer: you can compute anything!!!"
)
computer <- set_name(computer, "Computer")
computer <- set_description(computer, "I'm a computer, I can compute anything")

planner <- Anthropic()
planner <- set_system(
  planner,
  "You are a holiday planner: you give great holiday recommendations"
)
planner <- set_name(planner, "Planner")
planner <- set_description(
  planner,
  "You are a holiday planner: you give great holiday recommendations"
)

orchestrator <- add(orchestrator, computer)
orchestrator <- add(orchestrator, planner)

orchestrator <- add(
  orchestrator,
  MessageUser(
    "I'm going on holiday to Egypt: what's a great thing to visit in Cairo, Egypt?"
  )
)

r <- send(orchestrator)

bin <- r@content |>
  lapply(\(content) {
    print(content)
    if (is_anthropic_response_tool_call(content)) {
      res <- tool_call(orchestrator, content)
      print(res)
      cat("Sending back to orchestrator\n")
      response <- send(orchestrator)
      print(response)
    }
  })
```

After each routed call, sending again on the orchestrator returns its final
synthesised answer using the sub-agent's response as context.

?> The [recipe](/recipes/multi-agents.md) also calls
`tool_choice(orchestrator, "auto")`. That is the default, so it changes nothing
here - but forcing a tool instead (`"any"`, or `"tool"` with a name) is a
reasonable way to stop an orchestrator answering questions itself rather than
dispatching them. Do not combine a forced choice with `run()`: it never
terminates, and bond errors rather than let it. See [Tools](/guides/tools.md).

## OpenAI

OpenAI exposes tool calls directly on `r@calls`, so the dispatch loop is a
plain `lapply` over that list - no `is_*_tool_call()` filter is needed.

Remember that `r@calls` only exists when the model actually asked for a tool. If
it answered directly you get an `OpenAIResponseText` instead, so guard with
`is_openai_response_text()` in production code.

```r
library(bond)

orchestrator <- OpenAI()
orchestrator <- set_system(
  orchestrator,
  "You orchestrate and manage different agents, your job is to correct dispatch input messages to the correct agent using your tools."
)

computer <- OpenAI()
computer <- set_system(
  computer,
  "You are a computer: you can compute anything!!!"
)
computer <- set_name(computer, "Computer")
computer <- set_description(computer, "I'm a computer, I can compute anything")

planner <- OpenAI()
planner <- set_system(
  planner,
  "You are a holiday planner: you give great holiday recommendations"
)
planner <- set_name(planner, "Planner")
planner <- set_description(
  planner,
  "You are a holiday planner: you give great holiday recommendations"
)

orchestrator <- add(orchestrator, computer)
orchestrator <- add(orchestrator, planner)

orchestrator <- add(
  orchestrator,
  MessageUser(
    "I'm going on holiday to Egypt: what's a great thing to visit in Cairo, Egypt?"
  )
)

r <- send(orchestrator)

bin <- r@calls |>
  lapply(\(call) {
    res <- tool_call(orchestrator, call)
    print(res)
    cat("Sending back to orchestrator\n")
    response <- send(orchestrator)
    print(response)
  })
```

## When to reach for the Orchestrator instead

This pattern lets the *model* choose the route. When you want to choose it
yourself, in R, with explicit control flow, use the
[`Orchestrator`](/guides/orchestration.md) class. The two compose: an
`Orchestrator` step can be a client that itself has sub-agents.
