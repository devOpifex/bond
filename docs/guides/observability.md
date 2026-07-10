# Observability

## Token usage

Every `send()` records the provider's usage numbers on the client. They
accumulate across the whole conversation.

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?"))

send(chat)
send(chat)

get_usage_total(chat)
#> $input_tokens
#> [1] 412
#>
#> $output_tokens
#> [1] 87
```

`get_usage_total()` sums every recorded call. `get_usage_raw()` gives you the
per-call records, exactly as the provider returned them, so you can see cache
hits or reasoning tokens that the total ignores:

```r
get_usage_raw(chat)
#> [[1]]
#> [[1]]$input_tokens
#> [1] 206
#> ...
```

The field names differ by provider, which the totals paper over:

| Provider | Raw fields | Totalled as |
| --- | --- | --- |
| Anthropic | `input_tokens`, `output_tokens` | `input_tokens`, `output_tokens` |
| OpenAI | `prompt_tokens`, `completion_tokens` | `prompt_tokens`, `completion_tokens` |

!> **`stream()` does not record usage.** Only `send()` does. A client used
purely for streaming reports zero tokens. If you need to account for streamed
tokens, count them yourself as chunks arrive, or issue a `send()` for the
accounting path.

`clear_messages()` empties the message history but leaves usage intact, so
totals survive a reset.

## Persistence

`store()` serialises an entire client, history included, with `saveRDS()`.

```r
store(chat, "chat.rds")
```

`restore()` reads it back. It is a generic dispatching on a client, so it needs
one to dispatch on even though every value comes from the file. The first
argument is otherwise ignored:

```r
chat <- restore(Anthropic(), "chat.rds")

get_messages(chat)
```

This round-trips the API key too, since it is a property of the client. Do not
commit the resulting `.rds` to a repository.

## Inspecting what will be sent

`serialise()` builds the request body bond would POST, without sending it. It
is the fastest way to see what a client actually looks like on the wire:

```r
chat <- Anthropic() |>
  set_system("You are terse.") |>
  add(MessageUser("hi"))

str(serialise(chat, chat))
#> List of 4
#>  $ model     : chr "claude-opus-4-6"
#>  $ messages  :List of 1
#>  $ max_tokens: int 2048
#>  $ system    : chr "You are terse."
```

It takes the client twice: once to select the provider's serialisation methods,
once as the thing being serialised. The same generic renders messages, tools
and responses, so `serialise(chat, my_tool)` shows a single tool's JSON schema.
