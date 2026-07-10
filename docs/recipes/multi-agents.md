# Multi agents

Route a question to one of several specialised sub-agents, on Anthropic.

The same idea as the OpenAI version, but Anthropic interleaves tool calls with
text on `r@content`, so the dispatch loop filters with
`is_anthropic_response_tool_call()`. See the
[multi-agent guide](/guides/multi.md).

> Source: [`recipes/multi-agents.R`](https://github.com/devOpifex/bond/blob/master/recipes/multi-agents.R)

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

