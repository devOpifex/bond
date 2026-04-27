devtools::load_all()

a <- Anthropic() |>
  add(
    MessageUser(
      list(
        read_image(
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
