Property <- S7::new_class(
  "Property",
  properties = list(
    name = S7::class_character,
    type = S7::class_character,
    description = S7::class_character
  )
)

ToolSchema <- S7::new_class(
  "Schema",
  properties = list(
    type = S7::class_character,
    properties = S7::class_list,
    required = S7::class_list
  )
)

Tool <- S7::new_class(
  "Tool",
  properties = list(
    name = S7::class_character,
    description = S7::class_character,
    schema = ToolSchema,
    handler = S7::class_any
  ),
  validator = function(self) {
    if (!is.function(self@handler)) {
      return("@handler must be a function")
    }
  }
)

add_tool <- S7::new_generic("add_tool", "x")

S7::method(add_tool, Client) <- function(x, tool, ...) {
  x@tools <- append(x@tools, tool)
  invisible(x)
}

S7::method(serialise, Tool) <- function(x) {
  properties <- x@schema@properties |>
    lapply(\(p) {
      list(
        type = p@type,
        description = p@description
      )
    })

  tool <- list(
    name = x@name,
    description = x@description,
    input_schema = list(
      type = x@schema@type,
      properties = properties,
      required = x@schema@required
    )
  )

  names(tool$input_schema$properties) <- sapply(x@schema@properties, \(p) {
    p@name
  })

  invisible(tool)
}

tool_call <- S7::new_generic("tool_call", c("x", "tool"))

S7::method(tool_call, list(Client, S7::class_character)) <- function(
  x,
  tool,
  arguments
) {
  for (t in x@tools) {
    if (t@name != tool) {
      next
    }
    return(.tool_call(x, t@handler, arguments))
  }
}

S7::method(tool_call, list(Client, ResponseToolCall)) <- function(x, tool) {
  for (t in x@tools) {
    if (t@name != tool@name) {
      next
    }
    called <- .tool_call(t@handler, tool@input)
    res <- ResponseToolCalled(tool, called)
    record(x, res)
    return(res)
  }
}

.tool_call <- function(handler, arguments = list()) {
  result <- tryCatch(do.call(handler, arguments), error = \(e) e)
  response_force(result)
}
