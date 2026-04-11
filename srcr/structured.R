#' Set Structured Output
#'
#' Set the structured output for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param schema The schema to use.
#' @param ... Additional arguments.
#'
#' @export
set_structured_output <- S7::new_generic(
  "set_structured_output",
  c("x", "schema")
)

get_json_schema_type <- function(val) {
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
      if (is.data.frame(val)) {
        "array"
      } else if (!is.null(names(val))) {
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
    stop(sprintf("Unknown typeof: '%s'", typeof(val)))
  )
}
