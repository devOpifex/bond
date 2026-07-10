# Run

Let bond drive the whole tool loop with `run()`.

`run()` sends, executes every tool the model asks for, feeds the results back,
and repeats until the model stops calling tools. Note that it returns the
*last tool result*, not the final answer, which lives in `get_messages()`.
See [send and run](/guides/send.md).

> Source: [`recipes/run.R`](https://github.com/devOpifex/bond/blob/master/recipes/run.R)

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

r <- run(a)

cat("last tool call:\n")
print(r)

cat("messages:\n")
print(get_messages(a))
```

