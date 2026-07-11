# bond

Bond is a framework to do useful things with large language models.

The code is 100% written by a human, the documentation website is llm-generated.

You likely want to use [ellmer](https://ellmer.tidyverse.org/) instead.
Bond exists because integrating an LLM into an application, a pipeline, or a
Shiny app tends to demand more control than a convenience wrapper gives you.
The code you write against bond is longer and more explicit than the equivalent
ellmer code. In exchange you decide when a request is sent, when a tool runs,
and what lands in the conversation history.

## What it looks like

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?"))

r <- send(chat)

print(r)
```

`Anthropic()` builds a client, `add()` puts a message on it, and `send()` makes
the request. Everything else in bond is a variation on those three steps: swap
`Anthropic()` for `OpenAI()`, swap `send()` for `stream()` or `run()`, or `add()`
a [tool](/guides/tools.md) instead of a message.

## Where to go next

- [Install and set up](/guides/get-started.md) covers installation and API keys.
- [Clients](/guides/clients.md) explains client configuration and, importantly,
  when bond mutates your object in place and when it does not. Read this one.
- [Send and run](/guides/send.md) covers the request cycle.
- The [recipes](/recipes/) are complete runnable scripts.
- The [API reference](/api.md) is generated from the package documentation.

## Providers

Bond supports Anthropic and OpenAI. The two clients are interchangeable for
plain text and tools, but they differ in what `send()` gives back and in which
features they support. Those differences are called out in each guide.

| Feature | Anthropic | OpenAI |
| --- | --- | --- |
| Text, tools, streaming | yes | yes |
| Structured output | yes | yes |
| Vision / image input | yes | yes |
| Thinking | yes | reasoning content only |
| Batch | yes | no |
| Skills | yes | no |
| Prompt caching | yes | no |
