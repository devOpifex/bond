# Messages and images

A conversation is a list of messages. Bond models each role as its own class.

| Class | Role | Use |
| --- | --- | --- |
| `MessageUser()` | `user` | what you say to the model |
| `MessageAssistant()` | `assistant` | what the model says back |
| `MessageDeveloper()` | `developer` | instructions, OpenAI |
| `MessageTool()` | `tool` | a tool result, carries `tool_call_id` |
| `Message()` | any | the base class, set `role` yourself |

Add them to a client with `add()`:

```r
chat <- Anthropic() |>
  add(MessageUser("What is the capital of France?"))
```

A bare string is wrapped in a `MessageUser()` for you, so this is the same
thing:

```r
chat <- Anthropic() |>
  add("What is the capital of France?")
```

Remember from [Clients](/guides/clients.md) that adding a message mutates the
client in place. You do not need to assign the result, though assigning is
harmless and is what the pipe does.

## Which role for which provider

Anthropic has no developer role. Use `MessageUser()` and set standing
instructions with `set_system()` instead:

```r
Anthropic() |>
  set_system("You are terse.") |>
  add(MessageUser("Explain relativity."))
```

OpenAI accepts `MessageDeveloper()` for instructions that should outrank the
user, and bond folds `set_system()` into a `system` message for you:

```r
OpenAI() |>
  add(MessageDeveloper("You are terse.")) |>
  add(MessageUser("Explain relativity."))
```

## Inspecting history

```r
get_messages(chat)       # list of Message objects, oldest first
clear_messages(chat)     # wipe it, keeping tools and system prompt
set_messages(chat, msgs) # replace it, e.g. with a compacted history
```

`send()` appends the assistant's reply, and `tool_call()` appends the tool
result, so `get_messages()` after a few turns shows the whole exchange. This is
also where `run()` leaves the model's final prose.

## Images

Images are content *inside* a user message, not something you `add()` to a
client. Build the message content as a list mixing images and text blocks:

```r
library(bond)

chat <- Anthropic() |>
  add(
    MessageUser(
      list(
        read_image(system.file("rlogo.png", package = "bond")),
        list(type = "text", text = "What's this image about?")
      )
    )
  )

r <- send(chat)

print(r)
```

`read_image()` reads a file, base64 encodes it, and infers the MIME type from
the extension. It returns an `Image` object that bond serialises correctly for
whichever provider you are talking to.

Supported extensions: `png`, `jpg`, `jpeg`, `gif`, `bmp`, `webp`, `svg`.

The pieces are exposed individually if you need them:

```r
get_mime_type("plot.png")   #> "image/png"
as_base64("plot.png")       #> an Image object
```

`read_image()` is a thin wrapper around `as_base64()`; use whichever reads
better.

## Building messages incrementally

To assemble a multi-part message in a loop, build the content list first and
construct the message once:

```r
content <- list(list(type = "text", text = "Compare these:"))

for (path in c("a.png", "b.png")) {
  content <- append(content, read_image(path))
}

chat <- Anthropic() |> add(MessageUser(content))
```

`add()` does have methods for a `Message`, but they take another `Message` or a
plain `list`, not an `Image`:

```r
add(msg, read_image("a.png"))
#> Error: Can't find method for generic `add(x, object)`
```

Unlike a client, a `Message` is a plain S7 object, so `add()` on it is
copy-on-modify and the assignment is required.
