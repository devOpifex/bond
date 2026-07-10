# Send

`send()` is the synchronous request to a provider. The simplest case is a plain
text exchange - build a client, add a `MessageUser`, and `send()`. This guide
focuses on the more interesting case: tool use, where the model can ask you to
run a function and feed the result back into the conversation.

A `Tool` declares a name, a description, a JSON schema for its arguments, and an
R handler. The handler returns a `ResponseItemText` (or compatible content) that
is sent back to the model on the next `send()`.

## OpenAI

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
  handler = function(location, unit = "celsius") {
    ResponseItemText(sprintf("Wow so hot at %s: a bajilion %s", location, unit))
  }
)

o <- OpenAI() |>
  add(MessageDeveloper(
    "What's the temperature in Geneva (in celsius)?"
  )) |>
  add(t)

r <- send(o)

print(r)
```

If the model decides to call a tool, the response carries the calls on
`r@calls`. `tool_call()` runs the matching handler(s) and appends the result
to the client. A second `send()` continues the conversation with the tool
output already in context.

```r
res <- tool_call(o, r)

print(res)

rr <- send(o)

print(rr)

print(get_usage_total(o))
```

`get_usage_total()` aggregates token usage across every `send()` made on the
client.

## Anthropic

The Anthropic API uses `MessageUser` rather than `MessageDeveloper`, and its
responses interleave content types - text, thinking, and tool calls all live
on `r@content`. Filter for tool calls with `is_anthropic_response_tool_call()`.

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
  handler = function(location, unit = "celsius") {
    ResponseItemText(sprintf("Wow so hot at %s: a bajilion %s", location, unit))
  }
)

a <- Anthropic() |>
  add(MessageUser(
    "What's the temperature in New York (in celsius)?"
  )) |>
  add(t)

r <- send(a)

print(r)

for (content in r@content) {
  if (is_anthropic_response_tool_call(content)) {
    res <- tool_call(a, content)
    cat("RESULTS:\n")
    print(res)
  }
}

print(get_usage_total(a))
```

After dispatching every tool call, a follow-up `send(a)` will return the
model's final answer using the tool results already attached to the client.
