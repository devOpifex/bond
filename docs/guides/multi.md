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

## Anthropic

```r
library(bond)

orchestrator <- Anthropic()
orchestrator <- set_system(
  orchestrator,
  "You orchestrate and manage different agents, your job is to correct dispatch input messages to the correct agent using your tools."
)
orchestrator <- tool_choice(orchestrator, "auto")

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

## OpenAI

OpenAI exposes tool calls directly on `r@calls`, so the dispatch loop is a
plain `lapply` over that list - no `is_*_tool_call()` filter is needed.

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
