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

extract_schema <- S7::new_generic("extract_schema", "x")

S7::method(extract_schema, S7::class_data.frame) <- function(
  x,
  ...
) {
  cols <- colnames(x)
  types <- lapply(x, \(c) {
    t <- get_anthropic_type(c)
    list(type = t)
  })
  names(types) <- cols

  list(
    type = "object",
    properties = types,
    ...
  )
}

S7::method(extract_schema, S7::class_list) <- function(
  x,
  ...
) {
  cols <- colnames(x)
  types <- lapply(x, \(c) {
    t <- get_anthropic_type(c)
    list(type = t)
  })
  names(types) <- cols

  list(
    type = "object",
    properties = types,
    ...
  )
}
