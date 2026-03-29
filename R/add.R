add <- S7::new_generic("add", c("x", "object"))

S7::method(add, list(Client, Message)) <- function(x, object, ...) {
  x@.env$messages <- append(x@.env$messages, object)
  invisible(x)
}

S7::method(add, list(Client, Tool)) <- function(x, object, ...) {
  x@tools <- append(x@tools, object)
  invisible(x)
}

S7::method(add, list(Client, Client)) <- function(x, object, ...) {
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

      if (inherits(resp, "error")) {
        return(ResponseItemText(resp$message))
      }

      resp@content |>
        serialise() |>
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
