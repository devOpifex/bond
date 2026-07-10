# Send anthropic

A single request with a tool, dispatching the tool call by hand, on Anthropic.

`send()` never runs a tool: it hands you the request and you decide. Tool calls
are interleaved with text on `r@content`. See [tools](/guides/tools.md).

> Source: [`recipes/send-anthropic.R`](https://github.com/devOpifex/bond/blob/master/recipes/send-anthropic.R)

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

a <- Anthropic() |>
  add(MessageUser(
    "What's the temperature in New York (in celsius)?"
  )) |>
  add(t)

r <- send(a)

print(r)

for (content in r@content) {
  if (is_anthropic_response_tool_call(content)) {
    res <- tool_call(a, content)
    cat("RESULTS:\n")
    print(res)
  }
}

print(get_usage_total(a))
```

