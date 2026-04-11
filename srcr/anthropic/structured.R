S7::method(
  set_structured_output,
  list(Anthropic, S7::class_data.frame)
) <- function(
  x,
  schema,
  required = NULL,
  additionalProperties = FALSE
) {
  cols <- colnames(schema)
  types <- lapply(schema, \(c) {
    t <- get_json_schema_type(c)
    list(type = t)
  })
  names(types) <- cols

  schema <- list(
    type = "object",
    properties = types,
    additionalProperties = additionalProperties
  )

  if (!length(required)) {
    schema$required <- cols
  }

  x@output_config$format <- list(
    type = "json_schema",
    schema = schema
  )

  invisible(x)
}

S7::method(set_structured_output, list(Anthropic, S7::class_list)) <- function(
  x,
  schema,
  required = NULL,
  additionalProperties = FALSE
) {
  cols <- colnames(x)
  types <- lapply(x, \(c) {
    t <- get_json_schema_type(c)
    list(type = t)
  })
  names(types) <- cols

  schema <- list(
    type = "object",
    properties = types,
    required = required %||% cols,
    additionalProperties = additionalProperties
  )

  dots <- list(...)
  if (!length(required)) {
    schema$required <- cols
  }

  x@output_config$format <- list(
    type = "json_schema",
    schema = schema
  )

  invisible(x)
}

S7::method(
  set_structured_output,
  list(Anthropic, S7::class_any)
) <- function(
  x,
  schema
) {
  x@output_config$format <- schema

  invisible(x)
}
