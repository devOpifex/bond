#' Anthropic Client
#'
#' An S7 class representing an Anthropic client.
#'
#' @param version The version of the API.
#' @param model The model to use.
#' @param base_url The base URL of the API.
#' @param api_key The API key.
#' @param max_tokens The maximum number of tokens to use.
#' @param id The custom ID of the client.
#' @param thinking The thinking messages.
#' @param system The system prompt.
#' @param ... Additional arguments.
#'
#' @name Anthropic
#'
#' @export
Anthropic <- S7::new_class(
  "Anthropic",
  package = "bond",
  parent = Client,
  properties = list(
    custom_id = S7::class_character,
    thinking = S7::class_list,
    output_config = S7::class_any,
    system = S7::class_character
  ),
  constructor = function(
    version = "2023-06-01",
    model = "claude-opus-4-6",
    base_url = "https://api.anthropic.com",
    api_key = Sys.getenv("ANTHROPIC_API_KEY", ""),
    max_tokens = 2048L,
    id = character(),
    thinking = list(),
    system = character(),
    ...
  ) {
    S7::new_object(
      Client(),
      api_key = api_key,
      version = version,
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

S7::method(serialise, Anthropic) <- function(x, ...) {
  obj <- list(
    model = x@model,
    messages = serialise(x@.env$messages),
    max_tokens = x@max_tokens
  )

  if (length(x@thinking)) {
    obj$thinking <- serialise(x@thinking)
  }

  if (length(x@output_config)) {
    obj$output_config <- serialise(x@output_config)
  }

  if (length(x@tools)) {
    obj$tools <- serialise(x@tools)
  }

  if (length(x@system)) {
    obj$system <- x@system
  }

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  if (length(x@tool_choice)) {
    obj$tool_choice <- x@tool_choice
  }

  obj
}

#' @export
S7::method(print, Anthropic) <- function(x, ...) {
  cat("Anthropic\n")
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
