#' Function
#'
#' A Function class to use with the Orchestrator class.
#'
#' @param fn function
#' @param name Name of the function, used to track the step
#'
#' @return Function
#'
#' @export
Function <- S7::new_class(
  "Function",
  properties = list(
    name = S7::class_character,
    fn = S7::class_function,
    .env = S7::class_environment
  ),
  constructor = function(fn = NULL, name = character()) {
    e <- new.env(parent = emptyenv())
    e$messages <- list()

    S7::new_object(
      S7::S7_object(),
      .env = e,
      fn = fn,
      name = name
    )
  }
)

#' Orchestrator
#'
#' A Orchestrator class to build DAG-like workflows.
#'
#' @param entry_point Client | Function
#' @param orchestrator function
#' @param buffer Last result of the previous step
#' @param .env Environment to store the steps
#'
#' @return Orchestrator
#'
#' @export
Orchestrator <- S7::new_class(
  "Orchestrator",
  properties = list(
    entry_point = Client | Function,
    orchestrator = S7::class_function,
    buffer = S7::class_any,
    .env = S7::class_environment
  ),
  constructor = function(
    entry_point = Client(),
    orchestrator = \(...) NULL,
    buffer = character(),
    .env = new.env(parent = emptyenv())
  ) {
    S7::new_object(
      S7::S7_object(),
      entry_point = Client(),
      orchestrator = \(...) NULL,
      buffer = character(),
      .env = new.env(parent = emptyenv())
    )
  }
)

Step <- S7::new_class(
  "Step",
  properties = list(
    name = S7::class_character,
    cls = S7::class_any
  )
)

S7::method(add, list(Orchestrator, Step)) <- function(x, object) {
  x@.env$steps <- append(x@.env$steps, object)
  invisible(x)
}

#' Set the orchestrator function
#'
#' @param x Orchestrator
#' @param object Function
#' @param ... ignored
#'
#' @return Orchestrator
#'
#' @export
set_orchestrator <- S7::new_generic("set_orchestrator", c("x", "object"))

S7::method(
  set_orchestrator,
  list(Orchestrator, S7::class_function)
) <- function(
  x,
  object
) {
  x@orchestrator <- object
  invisible(x)
}

#' Set the orchestrator entry point
#'
#' @param x Orchestrator
#' @param object Client | Function
#' @param ... ignored
#'
#' @return Orchestrator
#'
#' @export
set_entry_point <- S7::new_generic("set_entry_point", c("x", "object"))

S7::method(set_entry_point, list(Orchestrator, Client)) <- function(
  x,
  object
) {
  x@entry_point <- object
  invisible(x)
}

S7::method(set_entry_point, list(Orchestrator, Function)) <- function(
  x,
  object
) {
  x@entry_point <- object
  invisible(x)
}

S7::method(add, list(Orchestrator, Message)) <- function(x, object) {
  add(x@entry_point, object)
  invisible(x)
}

S7::method(add, list(Function, Message)) <- function(x, object) {
  x@.env$messages <- append(x@.env$messages, object)
  invisible(x)
}

S7::method(send, Orchestrator) <- function(x) {
  x@buffer <- send(x@entry_point)
  add(x, Step(name = "Entry Point", cls = S7::S7_class(x@entry_point)))
  orchestrator_response <- x@orchestrator(x@buffer, x@.env$steps)

  while (
    S7::S7_inherits(orchestrator_response, Function) ||
      S7::S7_inherits(orchestrator_response, Client)
  ) {
    x <- add(
      x,
      Step(
        name = orchestrator_response@name,
        cls = S7::S7_class(orchestrator_response)
      )
    )

    add(orchestrator_response, x@buffer)
    x@buffer <- send(orchestrator_response)
    orchestrator_response <- x@orchestrator(x@buffer, x@.env$steps)
  }

  x@buffer
}

S7::method(send, Function) <- function(x) {
  x@fn(x@.env$messages)
}
