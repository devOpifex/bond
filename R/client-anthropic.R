Anthropic <- S7::new_class(
  "Anthropic",
  parent = Client,
  properties = list(
    thinking = S7::class_list,
    output_config = S7::class_list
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
  list(
    model = x@model,
    tools = serialise(x@tools),
    messages = serialise(x@.env$messages),
    max_tokens = x@max_tokens,
    thinking = x@thinking
  )
}
