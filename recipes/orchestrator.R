devtools::load_all()

o <- Orchestrator()

add_one <- function(msgs) {
  print(msgs)
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 1L)
}

add_one_f <- Function(
  fn = add_one
)

add_two <- function(msgs) {
  print(msgs)
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 2L)
}

add_two_f <- Function(
  fn = add_two
)

orchestrator <- function(msg) {
  target <- 100L

  diff <- target - msg@content

  if (diff == 0) {
    return(NULL)
  }

  if (diff > 80) {
    return(add_two_f)
  }

  add_one_f
}

o <- set_entry_point(o, add_one_f)
o <- set_orchestrator(o, orchestrator)

add(o, MessageUser(1L))

print(add_one_f)

r <- send(o)

print(r)
