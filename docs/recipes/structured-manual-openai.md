# Structured manual openai

Constrain the model to a hand-written JSON schema, on OpenAI.

Anything that is not a `data.frame` or named list is passed through to the
provider untouched. See [structured output](/guides/structured.md).

> Source: [`recipes/structured-manual-openai.R`](https://github.com/devOpifex/bond/blob/master/recipes/structured-manual-openai.R)

```r
library(bond)

manual_schema <- list(
  type = "json_schema",
  json_schema = list(
    name = "capital_info",
    strict = TRUE,
    schema = list(
      type = "object",
      properties = list(
        capital = list(type = "string"),
        country = list(type = "string"),
        population = list(type = "integer"),
        is_in_europe = list(type = "boolean")
      ),
      required = list("capital", "country", "population", "is_in_europe"),
      additionalProperties = FALSE
    )
  )
)

chat2 <- OpenAI() |>
  add(MessageUser(
    "What is the capital of France? Include the country name, population, and whether it's in Europe."
  )) |>
  set_output_config(
    type = manual_schema$type,
    json_schema = manual_schema$json_schema
  )

s2 <- stream(chat2)

p2 <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)

    if (is_openai_response_done(msg)) {
      print(get_messages(chat2))
    }
  }
})

result2 <- p2(s2)

while (!later::loop_empty()) {
  later::run_now()
}
```

