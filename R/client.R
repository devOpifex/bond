Client <- S7::new_class(
  "Client",
  properties = list(
    name = S7::class_character,
    description = S7::class_character,
    base_url = S7::class_character,
    version = S7::class_character,
    api_key = S7::class_character,
    model = S7::class_character,
    tools = S7::class_list,
    max_tokens = S7::class_integer,
    tool_choice = S7::class_character,
    .env = S7::class_environment,
    options = S7::class_list
  ),
  constructor = function(
    name = character(),
    description = character(),
    base_url = character(),
    version = character(),
    api_key = character(),
    model = character(),
    tools = list(),
    tool_choice = character(),
    max_tokens = 2056L,
    ...
  ) {
    e <- new.env(parent = emptyenv())
    e$messages <- list()

    S7::new_object(
      S7::S7_object(),
      name = name,
      description = description,
      base_url = base_url,
      version = version,
      api_key = api_key,
      model = model,
      tools = tools,
      max_tokens = max_tokens,
      tool_choice = tool_choice,
      .env = e,
      options = list(...)
    )
  }
)

S7::method(serialise, Client) <- function(x, ...) {
  obj <- list(
    model = x@model,
    tools = serialise(x@tools),
    messages = serialise(x@.env$messages),
    max_tokens = x@max_tokens
  )

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  obj
}
