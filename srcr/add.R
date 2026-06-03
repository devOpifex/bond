#' Add to the Client
#'
#' Add an object to the client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param object An object to add to the client.
#' @param ... Ignored.
#'
#' @name add
#'
#' @export
add <- S7::new_generic("add", c("x", "object"))

S7::method(add, list(Client, S7::class_character)) <- function(x, object, ...) {
  x@.env$messages <- append(x@.env$messages, MessageUser(object))
  invisible(x)
}

S7::method(add, list(Client, Message)) <- function(x, object, ...) {
  x@.env$messages <- append(x@.env$messages, object)
  invisible(x)
}

S7::method(add, list(Client, Tool)) <- function(x, object, ...) {
  x@tools <- append(x@tools, object)
  invisible(x)
}

S7::method(add, list(Client, S7::class_list)) <- function(x, object, ...) {
  x@.env$messages <- append(x@.env$messages, object)
  invisible(x)
}

S7::method(add, list(Client, Client)) <- function(
  x,
  object,
  ...,
  clear = TRUE
) {
  t <- Tool(
    name = object@name,
    description = object@description,
    schema = Schema(
      type = "object",
      properties = list(
        Property(
          name = "message",
          type = "string",
          description = "The message to send to the agent."
        )
      ),
      required = list("message")
    ),
    handler = \(message) {
      add(object, MessageUser(message))

      resp <- tryCatch(send(object), error = \(e) e)

      if (clear) {
        clear_messages(object)
      }

      if (inherits(resp, "error")) {
        return(ResponseItemText(resp$message))
      }

      serialise(x, resp@content) |>
        yyjsonr::write_json_str() |>
        ResponseItemText()
    }
  )

  x@tools <- append(x@tools, t)
  invisible(x)
}

S7::method(add, list(Message, Message)) <- function(x, object, ...) {
  x@content <- append(
    x@content,
    list(object@content)
  )
  invisible(x)
}

S7::method(add, list(Message, S7::class_list)) <- function(x, object, ...) {
  x@content <- append(
    x@content,
    list(object)
  )
  invisible(x)
}
