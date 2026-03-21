USER <- "user"
ASSISSTANT <- "assisant"

new_message <- function(role, content) {
  structure(
    list(role = role, content = content),
    class = c("message", "list")
  )
}

new_message_user <- function(content) {
  new_message(USER, content)
}

new_message_assisstant <- function(content) {
  new_message(ASSISSTANT, content)
}

add_message <- S7::new_generic("add_message", "x")

S7::method(add_message, Client) <- function(x, message, ...) {
  x@messages <- append(x@messages, list(message))
  x
}

clear_messages <- S7::new_generic("clear_messages", "x")

S7::method(clear_messages, Client) <- function(x, ...) {
  x@messages <- list()
  x
}

get_messages <- S7::new_generic("get_messages", "x")

S7::method(get_messages, Client) <- function(x, ...) {
  x@messages
}
