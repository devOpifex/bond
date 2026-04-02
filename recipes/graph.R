devtools::load_all()

g <- Graph()

doer <- Anthropic(name = "Doer") |>
  system("You are a doer: you do things, you do things well.")

reviewer <- Anthropic(name = "Reviewer") |>
  system(
    "You are a reviewer: you review things, you review things well. When you are done you answer with <DONE>"
  )

g <- g |>
  add(
    Edge(
      from = NULL,
      to = Node(name = "Doer", client = doer)
    )
  ) |>
  add(
    Edge(
      from = Node(name = "Doer", client = doer),
      to = Node(name = "Reviewer", client = reviewer)
    )
  ) |>
  add(
    EdgeConditional(
      from = Node(name = "Reviewer", client = reviewer),
      to = Node(name = "Doer", client = doer),
      condition = \(message) {
        message@content != "<DONE>"
      }
    )
  ) |>
  add(
    Edge(
      from = Node(name = "Doer", client = doer),
      to = NULL
    )
  )

g <- add(g, MessageUser("Hey what's 4 + 1231231232?"))

res <- send(g)

print(res)
