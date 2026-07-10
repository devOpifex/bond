# Install and set up

## Install

```r
pak::pak("devOpifex/bond")
```

Bond only hard-depends on [S7](https://rconsortium.github.io/S7/). Everything
else is a suggestion, pulled in when you use the feature that needs it:

| Package | Needed for |
| --- | --- |
| `httr2` | every request to a provider |
| `coro` | [streaming](/guides/stream.md) and [batch](/guides/batch.md) results |
| `later` | driving the event loop that streams run on |
| `yyjsonr` | serialising sub-agent responses in [multi-agent](/guides/multi.md) setups |
| `base64enc` | encoding [images](/guides/messages.md) |

In practice you want all of them:

```r
install.packages(c("httr2", "coro", "later", "yyjsonr", "base64enc"))
```

## API keys

Bond reads exactly two environment variables, and nothing else. There are no R
`options()` and no config file.

| Client | Variable |
| --- | --- |
| `Anthropic()` | `ANTHROPIC_API_KEY` |
| `OpenAI()` | `OPENAI_API_KEY` |

Set them in `~/.Renviron` so they survive a restart:

```
ANTHROPIC_API_KEY=sk-ant-...
OPENAI_API_KEY=sk-...
```

Then restart R. The key is read when you *construct* the client, so a key
exported after the client exists will not be picked up.

If you would rather pass a key explicitly, or you are talking to a proxy or a
compatible third-party endpoint:

```r
chat <- Anthropic() |>
  set_api_key(Sys.getenv("MY_OTHER_KEY")) |>
  set_base_url("https://my-proxy.example.com")
```

## Your first request

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?"))

r <- send(chat)

print(r)
```

`send()` returns the assistant's reply and appends it to the client's history,
so you can keep the conversation going by adding another message and sending
again:

```r
add(chat, MessageUser("And of Germany?"))

r <- send(chat)
```

Note that `add()` on a message did not need `chat <- add(chat, ...)`. That is
deliberate, and it is the one thing about bond worth understanding before you
write anything real. It is explained in [Clients](/guides/clients.md).

## Checking it worked

If the key is missing you will get an authentication error from the provider
rather than a bond error. To confirm what the client is holding:

```r
print(Anthropic())
#> Anthropic
#>   Model: claude-opus-4-6
#>   Version: 2023-06-01
#>   Base URL: https://api.anthropic.com
#>   API Key: ********
#>   Max Tokens: 2048
#>   Custom ID:
#>   Thinking: 0
#>   System Prompt:
```

`API Key: None` means the environment variable was not set.
