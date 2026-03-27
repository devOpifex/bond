StructuredOutput <- S7::new_class(
  "StructuredOutput",
  properties = list()
)

set_structured_output <- S7::new_generic(
  "set_structured_output",
  c("x", "schema")
)
