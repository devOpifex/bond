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
  handler = function(location, unit) {
    ResponseItemText(sprintf(
      "Wow so hot at %s: a bajilion %s",
      location,
      unit
    ))
  }
)

chat <- OpenAI() |>
  add(MessageUser(
    "What's the temperature in New York (in celsius)?"
  )) |>
  add(t)

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)
  }
})

result <- p(s)

cat("here\n")

# Drive the event loop until the promise resolves
while (!later::loop_empty()) {
  later::run_now()
}
