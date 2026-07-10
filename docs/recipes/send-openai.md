# Send openai

A single request with a tool, dispatching the tool call by hand, on OpenAI.

OpenAI puts tool calls on their own response class, so they arrive on `r@calls`
rather than mixed into the content. See [tools](/guides/tools.md).

> Source: [`recipes/send-openai.R`](https://github.com/devOpifex/bond/blob/master/recipes/send-openai.R)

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

o <- OpenAI() |>
  add(MessageDeveloper(
    "What's the temperature in Geneva (in celsius)?"
  )) |>
  add(t)

r <- send(o)

print(r)

res <- tool_call(o, r)

print(res)

rr <- send(o)

print(rr)

print(get_usage_total(o))
```

