# Send and run

Bond gives you three ways to get a reply out of a client.

| Function | Round trips | Runs your tools | Returns |
| --- | --- | --- | --- |
| `send()` | exactly one | no | the raw response |
| `run()` | as many as needed | yes, automatically | the last tool result |
| `stream()` | one, incrementally | no | a generator of events |

`send()` is the primitive. `run()` is the agent loop built on top of it.
`stream()` is covered in [Streaming](/guides/stream.md).

## send()

One request, one response. Whatever the model asks for, `send()` does not act
on it, it just hands it back.

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?"))

r <- send(chat)

print(r)
```

`send()` appends the reply to the client's history in place, so you can
continue the conversation immediately:

```r
add(chat, MessageUser("And Germany?"))
r <- send(chat)
```

### What send() returns depends on the provider

This asymmetry matters, and it is the source of most confusion when porting
code between the two.

**Anthropic** always returns a `MessageAssistant`. Its `@content` is a list of
blocks, interleaving text, thinking, and tool calls:

```r
r <- send(chat)

for (content in r@content) {
  if (is_anthropic_response_text(content)) {
    cat(content@text, "\n")
  }
}
```

**OpenAI** returns one of two different classes:

- `OpenAIResponseText` when the model replied with prose. Read `r@content`.
- `OpenAIResponseToolCalls` when the model wants tools. Read `r@calls`.

So `r@calls` exists only in the tool-calling case. Test before you reach for it:

```r
r <- send(chat)

if (is_openai_response_text(r)) {
  cat(r@content, "\n")
} else {
  # r@calls is a list of OpenAIResponseToolCall
  tool_calls(chat, r@calls)
}
```

## run()

`run()` is `send()` in a loop. It sends, executes every tool the model asked
for, sends the results back, and repeats until the model stops asking for
tools.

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

chat <- Anthropic() |>
  add(MessageUser("What's the temperature in New York (in celsius)?")) |>
  add(t)

r <- run(chat)
```

**`run()` returns the last tool result, not the model's final answer.** The
final prose is the last message in the history:

```r
print(r)                  # the tool result
print(get_messages(chat)) # the whole exchange, final answer last
```

That surprises people. If you want the answer, read the history. `run()`'s
return value is there so you can see what the last tool produced.

Use `run()` when you trust the tools to run unattended. Use `send()` plus
`tool_call()` when a human should approve each call, or when you want to do
something between turns. That is covered in [Tools](/guides/tools.md).

## Errors and retries

Every request retries on failure: up to `retry_max = 10L` attempts, waiting
`retry_backoff = 25L` seconds. Both are properties of the client:

```r
chat <- Anthropic(retry_max = 3L, retry_backoff = 5L)
```

A non-retryable failure raises an R error, so wrap `send()` in `tryCatch()` if
a failed call should not take down the caller.

## Token usage

`send()` records the provider's usage numbers on the client. `stream()` does
not.

```r
get_usage_total(chat)
#> $input_tokens
#> [1] 412
#>
#> $output_tokens
#> [1] 87
```

See [Observability](/guides/observability.md).
