Client <- S7::new_class(
  "Client",
  properties = list(
    base_url = S7::class_character,
    messages = S7::class_list,
    version = S7::class_character,
    api_key = S7::class_character,
    model = S7::class_character,
    tools = S7::class_list,
    max_tokens = S7::class_integer
  )
)

S7::method(serialise, Client) <- function(x, ...) {
  list(
    model = x@model,
    tools = serialise(x@tools),
    messages = serialise(x@messages),
    max_tokens = x@max_tokens
  )
}
