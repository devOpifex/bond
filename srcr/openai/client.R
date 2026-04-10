#' OpenAI Client
#'
#' An S7 class representing an OpenAI client.
#'
#' @param model The model to use.
#' @param base_url The base URL of the API.
#' @param api_key The API key.
#' @param max_tokens The maximum number of tokens to use.
#' @param id The custom ID of the client.
#' @param thinking The thinking messages.
#' @param system The system prompt.
#' @param ... Additional arguments.
#'
#' @name OpenAI
#'
#' @export
OpenAI <- S7::new_class(
  "OpenAI",
  package = "bond",
  parent = Client,
  properties = list(
    custom_id = S7::class_character,
    thinking = S7::class_list,
    output_config = S7::class_any,
    system = S7::class_character
  ),
  constructor = function(
    model = "gpt-5.4",
    base_url = "https://api.openai.com",
    api_key = Sys.getenv("OPENAI_API_KEY", ""),
    max_tokens = 2048L,
    id = character(),
    thinking = list(),
    system = character(),
    ...
  ) {
    S7::new_object(
      Client(),
      api_key = api_key,
      model = model,
      base_url = base_url,
      max_tokens = max_tokens,
      custom_id = id,
      thinking = thinking,
      system = system,
      ...
    )
  }
)

S7::method(serialise, OpenAI) <- function(x, ...) {
  obj <- list(
    model = x@model,
    messages = serialise(x@.env$messages),
    max_completion_tokens = x@max_tokens
  )

  # this is fucking annoying but I'm not sure how else to do without
  # having to rewrite `serialise` to also accept Client #pain
  if (length(x@tools)) {
    obj$tools <- serialise(x@tools) |>
      lapply(\(tool) {
        tool$parameters <- tool$input_schema
        tool$input_schema <- NULL

        list(
          type = "function",
          "function" = tool
        )
      })
  }

  if (length(x@system)) {
    obj$messages <- append(
      list(list(role = "system", content = x@system)),
      obj$messages
    )
  }

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  obj
}

#' @export
S7::method(print, OpenAI) <- function(x, ...) {
  cat("OpenAI\n")
  cat("  Model: ", x@model, "\n", sep = "")
  cat("  Version: ", x@version, "\n", sep = "")
  cat("  Base URL: ", x@base_url, "\n", sep = "")
  cat(
    "  API Key: ",
    ifelse(length(x@api_key), "********", "None"),
    "\n",
    sep = ""
  )
  cat("  Max Tokens: ", x@max_tokens, "\n", sep = "")
  cat("  Custom ID: ", x@custom_id, "\n", sep = "")
  cat("  Thinking: ", length(x@thinking), "\n", sep = "")
  cat("  System Prompt: ", x@system, "\n", sep = "")
  invisible(x)
}
