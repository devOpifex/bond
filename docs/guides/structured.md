# Structured output

Structured output constrains the model to return JSON matching a schema, rather
than prose you have to parse. Both providers support it, through the same
`set_structured_output()` generic.

## From a data.frame template

The easiest way to describe a shape is to build a zero-row-ish `data.frame`
with the columns and types you want. Bond reads the column types and writes the
JSON schema for you.

```r
library(bond)

template <- data.frame(
  capital = character(1),
  country = character(1),
  population = integer(1),
  is_in_europe = logical(1)
)

chat <- Anthropic() |>
  add(MessageUser(
    "What is the capital of France? Include the country name, population, and whether it's in Europe."
  )) |>
  set_structured_output(template)

r <- send(chat)
```

The R types map onto JSON schema types:

| R | JSON schema |
| --- | --- |
| `character` | `string` |
| `integer` | `integer` |
| `double` | `number` |
| `logical` | `boolean` |
| named `list` | `object` |
| unnamed `list`, `data.frame` | `array` |

Functions, environments and language objects are rejected, since they cannot be
serialised.

Every column is marked required unless you say otherwise:

```r
set_structured_output(template, required = list("capital"))
```

`additionalProperties` defaults to `FALSE`, so the model may not invent fields.

The same code works against OpenAI, which additionally takes `name` and
`strict`:

```r
chat <- OpenAI() |>
  add(MessageUser("What is the capital of France?")) |>
  set_structured_output(template, name = "capital_lookup", strict = TRUE)
```

## From a named list

A named list of prototype values behaves the same way and is lighter than a
`data.frame`:

```r
chat <- Anthropic() |>
  set_structured_output(list(
    capital = character(1),
    population = integer(1)
  ))
```

## From a raw JSON schema

When you need something the template form cannot express, hand bond the schema
directly. Anything that is not a `data.frame` or a named list is passed through
untouched:

```r
manual_schema <- list(
  type = "object",
  properties = list(
    capital = list(type = "string"),
    country = list(type = "string"),
    population = list(type = "integer"),
    is_in_europe = list(type = "boolean")
  )
)

chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?")) |>
  set_output_config(effort = "max", schema = manual_schema)
```

`set_output_config()` sets the provider's output configuration wholesale from
its `...`, so you can pass provider-specific keys such as `effort` alongside
the schema. `set_structured_output()` is the friendlier wrapper that only ever
sets the schema.

## Reading the result

The model still replies with text; that text is now guaranteed to be JSON.
Parse it as you would any JSON:

```r
r <- send(chat)

txt <- r@content[[1]]@text     # Anthropic
answer <- yyjsonr::read_json_str(txt)

answer$capital
#> [1] "Paris"
```

Structured output composes with [streaming](/guides/stream.md): the JSON arrives
in `AnthropicResponseTextChunk` fragments, and is complete on the
`AnthropicResponseText` block.
