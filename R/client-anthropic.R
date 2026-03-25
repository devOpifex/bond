Anthropic <- S7::new_class(
  "Anthropic",
  parent = Client,
  properties = list(
    custom_id = S7::class_character,
    thinking = S7::class_list,
    output_config = S7::class_any
  )
)

new_anthropic <- function() {
  Anthropic() |>
    set_version("2023-06-01") |>
    set_model("claude-opus-4-6") |>
    set_base_url("https://api.anthropic.com") |>
    set_api_key(Sys.getenv("ANTHROPIC_API_KEY")) |>
    set_max_tokens(1024L)
}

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

  obj
}
