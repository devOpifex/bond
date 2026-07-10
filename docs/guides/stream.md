# Streaming

If you have a human in the mix it's recommended to stream tokens, it gives
those energy hungry LLMs the appearance of being performant (and humanlike).

{bond} uses [coro](https://github.com/r-lib/coro) to stream tokens.

## How it works

`stream(client)` returns a `coro::async_generator`. Calling it yields a promise
for the next event, so you consume it inside a `coro::async()` coroutine with
`await()`, and you drive the event loop with `later::run_now()` until it drains.

The shape is always the same:

```r
s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())

    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)
  }
})

p(s)

# drive the event loop until the promise resolves,
# this stops a script from exiting early
while (!later::loop_empty()) {
  later::run_now()
}
```

Everything else is deciding what to do with each `msg`.

## What the stream yields

Two kinds of event arrive, and telling them apart is the whole trick.

**Chunks** are fragments, emitted as the model types. Each carries only the
delta, not the text so far.

**Completed blocks** are emitted once, when a block finishes. These carry the
whole block, and these are the ones bond appends to the client's history.

In order, for Anthropic:

| Event | Class | Predicate |
| --- | --- | --- |
| a fragment of thinking | `AnthropicResponseThinkingChunk` | `is_anthropic_response_thinking_chunk()` |
| thinking finished | `AnthropicResponseThinking` | `is_anthropic_response_thinking()` |
| a fragment of text | `AnthropicResponseTextChunk` | `is_anthropic_response_text_chunk()` |
| text finished | `AnthropicResponseText` | `is_anthropic_response_text()` |
| the model wants a tool | `AnthropicResponseToolCall` | `is_anthropic_response_tool_call()` |
| the API errored | `AnthropicResponseError` | `is_anthropic_response_error()` |
| the turn is over | `AnthropicResponseDone` | `is_anthropic_response_done()` |

`AnthropicResponseDone` always arrives last, carrying `@message` and
`@stop_reason`. Tool call arguments are streamed as JSON fragments internally
and are only exposed once parsed, on the completed `AnthropicResponseToolCall`,
so `@input` is always a usable list.

For OpenAI the set is smaller: `OpenAIResponseTextChunk` while typing, then a
completed `OpenAIResponseText`, then any `OpenAIResponseToolCall`, then
`OpenAIResponseDone`. Test with `is_openai_response_text_chunk()`,
`is_openai_response_text()`, `is_openai_response_tool_call()` and
`is_openai_response_done()`.

?> `stream()` does not record token usage. Only `send()` does. See
[Observability](/guides/observability.md).

## Printing tokens as they arrive

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser(
    "Explain the theory of relativity to me like I'm a five year old"
  )) |>
  set_thinking() # this is optional

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())

    # we're done streaming
    if (coro::is_exhausted(msg)) {
      break
    }

    # print each fragment as it lands, without a newline
    if (is_anthropic_response_text_chunk(msg)) {
      cat(msg@text)
      next
    }

    # we're done with the response
    if (is_anthropic_response_done(msg)) {
      cat("\n")
      print(get_messages(chat))
      break
    }
  }
})

(result <- p(s))

while (!later::loop_empty()) {
  later::run_now()
}
```

`set_thinking()` is Anthropic-only and makes the model emit its reasoning
first, as `AnthropicResponseThinkingChunk` events. Without it you get text
straight away.

## Handling tool calls mid-stream

When a tool call arrives you dispatch it exactly as you would with `send()`,
with `tool_call()`. The result is appended to the history, so a follow-up
`send()` or `stream()` continues the conversation.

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
    ResponseItemText(sprintf(
      "Wow so hot at %s: a bajilion %s",
      location,
      unit
    ))
  }
)

chat <- Anthropic() |>
  add(MessageUser("What's the temperature in Bern, Switzerland (in celsius)?")) |>
  add(t) |>
  set_thinking() # optional

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    # print every chunk
    print(msg)

    # handle tool calls
    if (is_anthropic_response_tool_call(msg)) {
      res <- tool_call(chat, msg)
      cat("Tool call results:\n")
      print(res)
      next
    }

    if (is_anthropic_response_done(msg)) {
      cat("Done!\n")
    }
  }
})

result <- p(s)

while (!later::loop_empty()) {
  later::run_now()
}
```

Note that the stream ends after the tool call. To get the model's answer using
the tool result, send again once the stream is exhausted.

## Errors

The stream yields an `AnthropicResponseError` rather than throwing, so a
long-running consumer keeps control:

```r
if (is_anthropic_response_error(msg)) {
  warning(msg@message)
  break
}
```

## In Shiny

Streaming into a Shiny app means driving the coro loop from `later` while Shiny
owns the main loop. The [app recipe](/recipes/app.md) shows a complete chat
interface with streaming, thinking, and tool approval.
