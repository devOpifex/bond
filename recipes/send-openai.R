devtools::load_all()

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
