# Multi agents openai

Route a question to one of several specialised sub-agents, on OpenAI.

`add()`-ing a client into another client turns the inner one into a tool. The
orchestrator picks which to call. On OpenAI the tool calls arrive on `r@calls`.
See the [multi-agent guide](/guides/multi.md).

> Source: [`recipes/multi-agents-openai.R`](https://github.com/devOpifex/bond/blob/master/recipes/multi-agents-openai.R)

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

