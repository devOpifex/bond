new_message <- function(role, content) {
  structure(
    list(role = role, content = content),
    class = c("message", "list")
  )
}

add_message <- new_generic("add_message", "x", function(x, message, ...) {
  s7::s7_dispatch()
})

method(add_message, Client) <- function(x, message, ...) {
  x@messages <- append(x@messages, list(message))
}

clear_messages <- new_generic("clear_messages", "x", function(x, ...) {
  s7::s7_dispatch()
})

method(clear_message, Client) <- function(x, ...) {
  x@messages <- list()
}
