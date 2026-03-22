USER <- "user"
ASSISSTANT <- "assisant"

Message <- S7::new_class(
  "Message",
  properties = list(
    role = S7::class_character,
    content = S7::class_any
  )
)

MessageUser <- S7::new_class(
  "MessageUser",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message,
      role = USER,
      content = content
    )
  }
)

MessageAssisstant <- S7::new_class(
  "MessageAssisstant",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message,
      role = ASSISSTANT,
      content = content
    )
  }
)

S7::method(serialise, Message) <- function(x) {
  list(
    role = x@role,
    content = x@content
  )
}

add_message <- S7::new_generic("add_message", "x")

S7::method(add_message, Client) <- function(x, message, ...) {
  x@messages <- append(x@messages, message)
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
