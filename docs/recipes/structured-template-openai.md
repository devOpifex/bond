# Structured template openai

Constrain the model to the shape of a `data.frame`, on OpenAI.

Bond reads the column types and writes the JSON schema for you. See
[structured output](/guides/structured.md).

> Source: [`recipes/structured-template-openai.R`](https://github.com/devOpifex/bond/blob/master/recipes/structured-template-openai.R)

```r
library(bond)

# Define the expected output structure as a data.frame
template <- data.frame(
  capital = character(1),
  country = character(1),
  population = integer(1),
  is_in_europe = logical(1)
)

# Build a structured output request
chat <- OpenAI() |>
  add(MessageUser(
    "What is the capital of France? Include the country name, population, and whether it's in Europe."
  )) |>
  set_structured_output(template)

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)

    if (is_openai_response_done(msg)) {
      print(get_messages(chat))
    }
  }
})

result <- p(s)

while (!later::loop_empty()) {
  later::run_now()
}
```

