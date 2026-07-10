# Clients

A client holds everything about a conversation: which model to call, the
credentials, the tools available, and the message history so far. Bond ships
two, `Anthropic()` and `OpenAI()`, both built on the base `Client` class.

```r
chat <- Anthropic()
chat <- OpenAI()
```

## Defaults

Everything is set through constructor arguments. There is no config file and no
R `options()`.

| Argument | `Anthropic()` | `OpenAI()` |
| --- | --- | --- |
| `model` | `"claude-opus-4-6"` | `"gpt-5.4"` |
| `base_url` | `https://api.anthropic.com` | `https://api.openai.com` |
| `api_key` | `Sys.getenv("ANTHROPIC_API_KEY")` | `Sys.getenv("OPENAI_API_KEY")` |
| `version` | `"2023-06-01"` | not applicable |
| `max_tokens` | `2048L` | `2048L` |
| `system` | none | none |
| `thinking` | none | none |

Inherited from `Client`, and rarely changed: `retry_max = 10L` and
`retry_backoff = 25L` seconds, applied to every request.

Configure either at construction or with the `set_*()` functions:

```r
chat <- Anthropic(model = "claude-opus-4-6", max_tokens = 4096L)

# equivalent
chat <- Anthropic() |>
  set_model("claude-opus-4-6") |>
  set_max_tokens(4096L)
```

Two argument names do not match their property, which is easy to trip over:

- The constructor takes `id`, but the property is `@custom_id`. Set it later
  with `set_id()`. It is only used by [batch](/guides/batch.md).
- `set_max_tokens()` takes its value as `n`, not `max_tokens`.

## Reference or copy?

This is the one thing to understand before writing anything real with bond.

A client keeps its **message history in an environment**. Environments are
mutable, so anything that touches history changes your client in place, with no
assignment needed. Everything else is a regular S7 property, which is
copy-on-modify: you get a *new* client back and must assign it.

```r
chat <- Anthropic()

add(chat, MessageUser("hello"))   # history: mutates in place, no assignment
chat <- add(chat, my_tool)        # tools: without `chat <-` the tool is LOST
chat <- set_model(chat, "...")    # every set_*() must be assigned
```

The two `add()` calls look identical and behave differently, because `add()`
dispatches on what you give it. Concretely:

```r
chat <- Anthropic()

add(chat, MessageUser("hello"))
length(get_messages(chat))
#> [1] 1                      # the message stuck

add(chat, my_tool)
length(chat@tools)
#> [1] 0                      # the tool did not

chat <- add(chat, my_tool)
length(chat@tools)
#> [1] 1                      # now it did
```

The functions that mutate in place, needing no assignment:

| Function | Effect |
| --- | --- |
| `add(client, <Message>)` | appends to history |
| `send()` | appends the assistant reply to history |
| `stream()` | appends completed blocks to history |
| `tool_call()` | appends the tool result to history |
| `tool_call_reject()` | appends the rejection to history |
| `clear_messages()` | empties history |

Everything else returns a modified copy: `add(client, <Tool>)`,
`add(client, <Client>)`, and every `set_*()`.

**The safe habit is to always assign.** `chat <- add(chat, ...)` is correct in
both cases, because the in-place functions also return the client. The pipe
does this naturally, which is why the guides are written that way:

```r
chat <- Anthropic() |>
  set_system("You are terse.") |>
  add(my_tool) |>
  add(MessageUser("hello"))
```

## System prompts

```r
chat <- Anthropic() |>
  set_system("You are a helpful assistant who answers in one sentence.")
```

The system prompt is a property, so it must be assigned. Setting it again
replaces it rather than appending.

## Inspecting and resetting history

```r
get_messages(chat)      # list of Message objects
set_messages(chat, msgs) # replace wholesale, e.g. after compaction
clear_messages(chat)    # start over, keeping model/tools/system
```

`clear_messages()` is what you want between independent questions on the same
configured client. It keeps the tools and system prompt.

## Persistence

`store()` writes a client, history and all, to disk with `saveRDS()`.

```r
store(chat, "chat.rds")

chat <- restore(Anthropic(), "chat.rds")
```

`restore()` is a generic dispatching on a client, so it needs a client to
dispatch on even though it reads everything from the file. The first argument is
otherwise ignored.

## Extra request options

Anything the provider accepts but bond does not model can be passed through
with `set_options()`, which is spliced into the request body:

```r
chat <- Anthropic() |>
  set_options(list(temperature = 0.2, top_p = 0.9))
```

Use `set_options()` and not the constructor. `Anthropic(temperature = 0.2)` is
accepted without complaint but the option is dropped, because the provider
constructors pass `...` to the parent class rather than into `@options`:

```r
Anthropic(temperature = 0.2)@options
#> list()                     # silently ignored

set_options(Anthropic(), list(temperature = 0.2))@options
#> $temperature
#> [1] 0.2
```

## Next

- [Messages and images](/guides/messages.md) for what you can put in a client.
- [Send and run](/guides/send.md) for getting a reply out of one.
