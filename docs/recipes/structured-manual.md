# Structured manual

Constrain the model to a hand-written JSON schema, on Anthropic.

`set_output_config()` sets the output configuration wholesale, so you can pass
provider-specific keys such as `effort` alongside the schema. See
[structured output](/guides/structured.md).

> Source: [`recipes/structured-manual.R`](https://github.com/devOpifex/bond/blob/master/recipes/structured-manual.R)

```r
library(bond)

manual_schema <- list(
  type = "object",
  properties = list(
    capital = list(type = "string"),
    country = list(type = "string"),
    population = list(type = "integer"),
    is_in_europe = list(type = "boolean")
  )
)

chat2 <- Anthropic() |>
  add(MessageUser(
    "What is the capital of France? Include the country name, population, and whether it's in Europe."
  )) |>
  set_output_config(effort = "max", schema = manual_schema)

s2 <- stream(chat2)

p2 <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)

    if (is_anthropic_response_done(msg)) {
      print(get_messages(chat2))
    }
  }
})

result2 <- p2(s2)

while (!later::loop_empty()) {
  later::run_now()
}
```

