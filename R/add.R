add <- S7::new_generic("add", c("x", "object"))

S7::method(add, list(Client, Message)) <- function(x, object, ...) {
  x@.env$messages <- append(x@.env$messages, object)
  invisible(x)
}

S7::method(add, list(Client, Tool)) <- function(x, object, ...) {
  x@tools <- append(x@tools, object)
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
