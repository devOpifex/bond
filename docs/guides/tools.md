# Tools

A tool lets the model call one of your R functions. You declare what it does
and what it takes; bond sends that declaration to the provider, and when the
model asks for the tool, you decide whether to run it.

## Declaring a tool

A `Tool` is a name, a description, a schema for its arguments, and a handler.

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
```

Three rules govern the handler:

1. **Its formals must match the schema property names.** Bond calls it with
   `do.call(handler, arguments)`, where `arguments` is the named list the model
   produced. A property the handler does not accept is an error at call time.
2. **Give every optional property a default.** Anything not in `required` may
   be absent from the model's arguments.
3. **The description is the prompt.** It is the only thing the model reads to
   decide whether to call the tool. Write it for the model, not for you.

Attach the tool to a client with `add()`. A tool is a property, so this one
*must* be assigned, see [Clients](/guides/clients.md):

```r
chat <- Anthropic() |>
  add(MessageUser("What's the temperature in New York (in celsius)?")) |>
  add(t)
```

## What a handler returns

Return a `ResponseItemText()`. Anything else is coerced:

| Handler returns | Bond sends |
| --- | --- |
| `ResponseItemText("x")` | a text tool result |
| `ToolResponse(list(...))` | passed through as-is |
| any other value | `as.character()` of it, as text |
| a thrown error | the error message, flagged `is_error = TRUE` |

So a handler that stops does not crash your program. The model is told the tool
failed and usually tries to recover:

```r
handler = function(location, unit = "celsius") {
  if (!nzchar(location)) stop("location is required")
  ResponseItemText(lookup(location, unit))
}
```

## Running tools by hand

`send()` never runs a tool. It returns the request, and you dispatch it. This is
the whole point of bond: you keep the decision.

### Anthropic

Tool calls arrive interleaved with text on `r@content`, so filter for them:

```r
r <- send(chat)

for (content in r@content) {
  if (is_anthropic_response_tool_call(content)) {
    res <- tool_call(chat, content)
    print(res)
  }
}

# tool results are now in the history; ask for the final answer
final <- send(chat)
```

### OpenAI

Tool calls arrive on their own class, with all calls on `r@calls`:

```r
r <- send(chat)

if (!is_openai_response_text(r)) {
  results <- tool_calls(chat, r@calls)
  final <- send(chat)
}
```

`tool_calls()` runs a list of calls in order and returns a list of results. It
is a convenience over looping `tool_call()` yourself.

## tool_call() writes to history

`tool_call()` runs the handler *and* appends the result to the client's message
history, in place. You do not assign it, and you do not need to `add()` the
result yourself:

```r
res <- tool_call(chat, content)   # history now contains the tool result
send(chat)                        # the model sees it
```

This is why the follow-up `send()` works with no further plumbing.

## Human in the loop

Because dispatch is yours, you can refuse. `tool_call_reject()` appends an
error result telling the model the call was declined:

```r
r <- send(chat)

for (content in r@content) {
  if (!is_anthropic_response_tool_call(content)) next

  if (interactive() && !askYesNo(sprintf("Run %s?", content@name))) {
    tool_call_reject(chat, content, "User declined.")
    next
  }

  tool_call(chat, content)
}

send(chat)
```

The second argument to `tool_call_reject()` defaults to
`"User rejected the tool call"`.

## Forcing or forbidding tool use

`tool_choice()` tells the provider how eager to be. The accepted values follow
each provider's own API, so they differ between the two.

On `Anthropic()`:

| Call | Meaning |
| --- | --- |
| `tool_choice(chat, "auto")` | the model decides (the default) |
| `tool_choice(chat, "any")` | the model must call some tool |
| `tool_choice(chat, "tool", name = "get_temperature")` | the model must call that tool |
| `tool_choice(chat, "none")` | the model may not call tools |

On `OpenAI()`:

| Call | Meaning |
| --- | --- |
| `tool_choice(chat, "auto")` | the model decides (the default) |
| `tool_choice(chat, "required")` | the model must call some tool |
| `tool_choice(chat, "function", name = "get_temperature")` | the model must call that tool |
| `tool_choice(chat, "none")` | the model may not call tools |

`name` is required when forcing a specific tool, and an error otherwise. Passing
one provider's vocabulary to the other is an error rather than a silent
misconfiguration, so `tool_choice(OpenAI(), "any")` stops rather than reaching
the API.

Anthropic also accepts `disable_parallel_tool_use`, which caps the model at one
tool call per turn:

```r
chat <- tool_choice(chat, "any", disable_parallel_tool_use = TRUE)
```

Like every `set_*()`, `tool_choice()` is copy-on-modify: reassign, or the choice
is lost.

!> A forced choice - `"any"` or `"tool"` on Anthropic, `"required"` or
`"function"` on OpenAI - makes the model call a tool on **every** turn.
[`run()`](/guides/send.md) loops until the model stops calling tools, so it
would never terminate. It errors instead. Drive the loop yourself with `send()`
and `tool_call()`, or force the tool for one turn and then set `"auto"` before
handing over to `run()`.

## Looking a tool up

```r
tool_get(chat, "get_temperature")   # by name
tool_get(chat, content)             # by tool-call object
```

## Letting bond do it all

If you do not need to intervene, `run()` performs the whole loop, dispatching
every tool until the model is done. See [Send and run](/guides/send.md).
