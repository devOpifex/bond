Anthropic <- S7::new_class(
  "Anthropic",
  parent = Client,
  properties = list(
    custom_id = S7::class_character,
    thinking = S7::class_list,
    output_config = S7::class_any
  ),
  constructor = function(
    version = "2023-06-01",
    model = "claude-opus-4-6",
    base_url = "https://api.anthropic.com",
    api_key = Sys.getenv("ANTHROPIC_API_KEY", ""),
    max_tokens = 2056L,
    id = character(),
    thinking = list(),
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

  obj
}
