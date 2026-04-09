devtools::load_all()

o <- Orchestrator()

add_one <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 1L)
}

add_one_f <- Function(
  name = "add_one",
  fn = add_one
)

add_ten <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 10L)
}

add_ten_f <- Function(
  name = "add_ten",
  fn = add_ten
)

orchestrator <- function(msg, steps) {
  target <- 100L

  diff <- target - msg@content

  cat("Diff: ", diff, "\n")

  if (diff == 0) {
    return(NULL)
  }

  if (diff > 10) {
    return(add_ten_f)
  }

  add_one_f
}

o <- set_entry_point(o, add_one_f)
o <- set_orchestrator(o, orchestrator)

add(o, MessageUser(1L))

r <- send(o)

print(r)

print(o@.env$steps)
