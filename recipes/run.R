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
