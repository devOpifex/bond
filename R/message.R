USER <- "user"
ASSISSTANT <- "assistant"

Message <- S7::new_class(
  "Message",
  package = "bond",
  properties = list(
    role = S7::class_character,
    content = S7::class_any
  )
)

MessageUser <- S7::new_class(
  "MessageUser",
  package = "bond",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message(USER, content)
    )
  }
)

MessageAssisstant <- S7::new_class(
  "MessageAssisstant",
  package = "bond",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message(ASSISSTANT, content)
    )
  }
)

S7::method(serialise, Message) <- function(x) {
  list(
    role = x@role,
    content = serialise(x@content)
  )
}

clear_messages <- S7::new_generic("clear_messages", "x")

S7::method(clear_messages, Client) <- function(x, ...) {
  x@.env$messages <- list()
  invisible(x)
}

get_messages <- S7::new_generic("get_messages", "x")

S7::method(get_messages, Client) <- function(x, ...) {
  x@.env$messages
}
