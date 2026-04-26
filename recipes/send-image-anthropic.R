devtools::load_all()

a <- Anthropic() |>
  add(
    MessageUser(
      list(
        as_base64(
          system.file("rlogo.png", package = "bond")
        ),
        list(
          type = "text",
          text = "What's this image about?"
        )
      )
    )
  )

r <- send(a)

print(r)
