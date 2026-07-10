#' Property
#'
#' An S7 class representing a property of a schema.
#'
#' @param name The name of the property.
#' @param type The type of the property.
#' @param description The description of the property.
#'
#' @name Property
#'
#' @export
Property <- S7::new_class(
  "Property",
  package = "bond",
  properties = list(
    name = S7::class_character,
    type = S7::class_character,
    description = S7::class_character
  )
)

#' Schema
#'
#' An S7 class representing a schema.
#'
#' @param type The type of the schema.
#' @param properties The properties of the schema.
#' @param required The required properties of the schema.
#'
#' @name Schema
#'
#' @export
Schema <- S7::new_class(
  "Schema",
  package = "bond",
  properties = list(
    type = S7::class_character,
    properties = S7::class_list,
    required = S7::class_list
  )
)

#' Tool
#'
#' An S7 class representing a tool.
#'
#' @param name The name of the tool.
#' @param description The description of the tool.
#' @param schema The schema of the tool.
#' @param handler The handler of the tool.
#'
#' @name Tool
#'
#' @export
Tool <- S7::new_class(
  "Tool",
  package = "bond",
  properties = list(
    name = S7::class_character,
    description = S7::class_character,
    schema = Schema,
    handler = S7::class_any
  ),
  validator = function(self) {
    if (!is.function(self@handler)) {
      return("@handler must be a function")
    }
  }
)

#' Tool Choice
#'
#' A S7 generic for setting the tool choice.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Additional arguments.
#'
#' @export
tool_choice <- S7::new_generic("tool_choice", "x")

S7::method(serialise, list(Client, Tool)) <- function(client, x) {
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

#' Tool Get
#'
#' A S7 generic for getting a tool.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to get.
#' @param ... ignored
#'
#' @export
tool_get <- S7::new_generic("tool_get", c("x", "tool"))

S7::method(tool_get, list(Client, S7::class_character)) <- function(
  x,
  tool
) {
  for (t in x@tools) {
    if (t@name != tool) {
      next
    }
    return(t)
  }
}

#' Tool Call
#'
#' A S7 generic for calling a tool.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to call.
#' @param ... Additional arguments.
#'
#' @details It does not add the tool call to the client, but returns the
#'   response from the tool call. You can use [add] to add the response to
#'   the client. This is to allow human-in-the-loop interactions.
#'
#' @export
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
    return(.tool_call(t@handler, arguments))
  }
}

#' Call Multiple Tools
#'
#' Call several tools, in order.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tools A list of tool calls, as returned by the provider.
#' @param ... Passed to methods.
#'
#' @return A list of tool results, one per element of `tools`.
#'
#' @seealso [tool_call] to call a single tool.
#'
#' @export
tool_calls <- S7::new_generic("tool_calls", c("x", "tools"))

S7::method(tool_calls, list(Client, S7::class_list)) <- function(x, tools, ...) {
  lapply(tools, \(tool) tool_call(x, tool))
}

.tool_call <- function(handler, arguments = list()) {
  result <- tryCatch(do.call(handler, arguments), error = \(e) e)
  response_force(result)
}

#' Reject a tool call
#'
#' A S7 generic for rejecting a tool call.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to call.
#' @param ... Additional arguments.
#'
#' @export
tool_call_reject <- S7::new_generic("tool_call_reject", c("x", "tool"))
