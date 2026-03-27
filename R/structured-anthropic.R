get_anthropic_type <- function(val) {
  switch(
    typeof(val),
    "logical" = "boolean",
    "integer" = "integer",
    "double" = "number",
    "character" = "string",
    "complex" = "string",
    "raw" = "string",
    "NULL" = "null",
    "list" = {
      if (is.data.frame(r_val)) {
        "array"
      } else if (!is.null(names(r_val))) {
        "object"
      } else {
        "array"
      }
    },
    "closure" = stop("Functions ('closure') are not serializable to JSON"),
    "builtin" = stop("Functions ('builtin') are not serializable to JSON"),
    "special" = stop("Functions ('special') are not serializable to JSON"),
    "environment" = stop("Environments are not serializable to JSON"),
    "symbol" = stop("Symbols are not serializable to JSON"),
    "language" = stop("Language objects are not serializable to JSON"),
    "pairlist" = stop("Pairlists are not serializable to JSON"),
    "expression" = stop("Expressions are not serializable to JSON"),
    "externalptr" = stop("External pointers are not serializable to JSON"),
    "weakref" = stop("Weak references are not serializable to JSON"),
    "bytecode" = stop("Bytecode objects are not serializable to JSON"),
    stop(sprintf("Unknown typeof: '%s'", typeof(r_val)))
  )
}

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
    t <- get_anthropic_type(c)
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
    t <- get_anthropic_type(c)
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
