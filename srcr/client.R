#' Client
#'
#' A S7 client holds the configuration for a specific API.
#'
#' @param name The name of the client.
#' @param description A description of the client.
#' @param base_url The base URL of the API.
#' @param version The version of the API.
#' @param api_key The API key for the API.
#' @param model The model to use for the API.
#' @param tools A list of [Tool] to use for the API.
#' @param tool_choice How the model should choose a tool, as the provider
#'   expects it on the wire. Set it with [tool_choice()] rather than by hand.
#' @param max_tokens The maximum number of tokens to use for the API.
#' @param retry_backoff The number of seconds to wait before retrying the API.
#' @param retry_max The maximum number of times to retry the API.
#' @param headers Optional headers to add to queries.
#' @param ... Additional arguments to pass to `options` (internal list).
#'
#' @export
Client <- S7::new_class(
  "Client",
  package = "bond",
  properties = list(
    name = S7::class_character,
    description = S7::class_character,
    base_url = S7::class_character,
    version = S7::class_character,
    api_key = S7::class_character,
    model = S7::class_character,
    tools = S7::class_list,
    max_tokens = S7::class_integer,
    tool_choice = S7::class_any,
    .env = S7::class_environment,
    options = S7::class_list,
    retry_backoff = S7::class_integer,
    retry_max = S7::class_integer,
    headers = S7::class_list
  ),
  constructor = function(
    name = character(),
    description = character(),
    base_url = character(),
    version = character(),
    api_key = character(),
    model = character(),
    tools = list(),
    tool_choice = list(),
    max_tokens = 2048L,
    retry_backoff = 25L,
    retry_max = 10L,
    headers = list(),
    ...
  ) {
    e <- new.env(parent = emptyenv())
    e$messages <- list()
    e$usage <- list()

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
      retry_backoff = retry_backoff,
      retry_max = retry_max,
      headers = headers,
      options = list(...)
    )
  }
)

S7::method(serialise, list(Client, Client)) <- function(client, x, ...) {
  obj <- list(
    model = x@model,
    tools = serialise(client, x@tools),
    messages = serialise(client, x@.env$messages),
    max_tokens = x@max_tokens
  )

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  obj
}
