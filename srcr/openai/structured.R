S7::method(
  set_structured_output,
  list(OpenAI, S7::class_data.frame)
) <- function(
  x,
  schema,
  name = "response",
  strict = TRUE,
  required = NULL,
  additionalProperties = FALSE
) {
  cols <- colnames(schema)
  types <- lapply(schema, \(c) {
    t <- get_json_schema_type(c)
    list(type = t)
  })
  names(types) <- cols

  schema_obj <- list(
    type = "object",
    properties = types,
    additionalProperties = additionalProperties
  )

  if (!length(required)) {
    schema_obj$required <- cols
  } else {
    schema_obj$required <- required
  }

  x@output_config <- list(
    type = "json_schema",
    json_schema = list(
      name = name,
      strict = strict,
      schema = schema_obj
    )
  )

  invisible(x)
}

S7::method(
  set_structured_output,
  list(OpenAI, S7::class_list)
) <- function(
  x,
  schema,
  name = "response",
  strict = TRUE,
  required = NULL,
  additionalProperties = FALSE
) {
  cols <- names(schema)
  types <- lapply(schema, \(c) {
    t <- get_json_schema_type(c)
    list(type = t)
  })
  names(types) <- cols

  schema_obj <- list(
    type = "object",
    properties = types,
    additionalProperties = additionalProperties
  )

  if (!length(required)) {
    schema_obj$required <- cols
  } else {
    schema_obj$required <- required
  }

  x@output_config <- list(
    type = "json_schema",
    json_schema = list(
      name = name,
      strict = strict,
      schema = schema_obj
    )
  )

  invisible(x)
}

S7::method(
  set_structured_output,
  list(OpenAI, S7::class_any)
) <- function(
  x,
  schema
) {
  x@output_config <- schema
  invisible(x)
}

S7::method(set_output_config, OpenAI) <- function(x, ...) {
  opts <- list(...)
  x@output_config <- opts
  invisible(x)
}
