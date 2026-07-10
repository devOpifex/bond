# Stream

Stream tokens as they arrive, on Anthropic, including thinking and tool calls.

Chunks (`*TextChunk`, `*ThinkingChunk`) carry fragments; completed blocks
(`*Text`, `*Thinking`, `*ToolCall`) carry the whole thing and are what bond
appends to history. See [streaming](/guides/stream.md).

> Source: [`recipes/stream.R`](https://github.com/devOpifex/bond/blob/master/recipes/stream.R)

```r
library(bond)

t <- Tool(
  name = "get_temperature",
  description = "Gets the temperature at a particular place",
  schema = Schema(
    type = "object",
    properties = list(
      Property(
        name = "location",
        type = "string",
        description = "The location to retrieve the temperature for"
      ),
      Property(
        name = "unit",
        type = "string",
        description = "The unit to use, e.g.: celsius"
      )
    ),
    required = list("location")
  ),
  handler = function(location, unit) {
    ResponseItemText(sprintf(
      "Wow so hot at %s: a bajilion %s",
      location,
      unit
    ))
  }
)

chat <- Anthropic() |>
  add(MessageUser(
    "What's the temperature in New York (in celsius)?"
  )) |>
  add(t) |>
  set_thinking()

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)

    if (is_anthropic_response_tool_call(msg)) {
      res <- tool_call(chat, msg)
      cat("RESULTS:\n")
      print(res)
      next
    }

    if (is_anthropic_response_done(msg)) {
      print(get_messages(chat))
    }
  }
})

result <- p(s)

cat("here\n")

# Drive the event loop until the promise resolves
while (!later::loop_empty()) {
  later::run_now()
}
```

