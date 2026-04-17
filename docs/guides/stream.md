# Stream

If you have a human in the mix it's recommended to stream tokens, it gives
those energy hungry LLMs the appearance of being performant (and humanlike).

{bond} uses [coro](https://github.com/r-lib/coro) to stream tokens.

## Example

Basic example

```r
library(bond)

chat <- Anthropic() |>
  add(MessageUser(
    "Explain the theory of relativity to me like I'm a five year old"
  )) |>
  add(t) |>
  set_thinking() # this is optional

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())

    # we're done streaming
    if (coro::is_exhausted(msg)) {
      break
    }

    # we're done with the response
    if (is_anthropic_response_done(msg)) {
      print(get_messages(chat))
      break
    }

    # print every chunk
    print(msg)
  }
})

(result <- p(s))

# drive the event loop until the promise resolves
# stops the script from exiting
while (!later::loop_empty()) {
  later::run_now()
}
```

Handling tool calls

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
  handler = function(location, unit) {
    ResponseItemText(sprintf(
      "Wow so hot at %s: a bajilion %s",
      location,
      unit
    ))
  }
)

chat <- Anthropic() |>
  add(MessageUser(
    "What's the temperature in Bern, Switzerland (in celsius)?"
  )) |>
  add(t) |>
  set_thinking() # optional

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    # print every chunk
    print(msg)

    # handle tool calls
    if (is_anthropic_response_tool_call(msg)) {
      res <- tool_call(chat, msg)
      cat("Tool call results:\n")
      print(res)
      next
    }

    if (is_anthropic_response_done(msg)) {
      cat("Done!\n")
    }
  }
})

result <- p(s)

# drive the event loop until the promise resolves
# stops the script from exiting
while (!later::loop_empty()) {
  later::run_now()
}
```
