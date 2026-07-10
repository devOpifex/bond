# Send image anthropic

Ask a question about an image.

`read_image()` base64 encodes the file and infers its MIME type. The image is
content *inside* a user message, alongside a text block. See
[messages and images](/guides/messages.md).

> Source: [`recipes/send-image-anthropic.R`](https://github.com/devOpifex/bond/blob/master/recipes/send-image-anthropic.R)

```r
library(bond)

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
```

