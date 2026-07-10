# App

A complete Shiny chat application: streaming tokens, visible thinking, and
human-in-the-loop tool approval.

The interesting part is `consume_stream()`, which wraps bond's coro generator
in a promise so it can be driven by a `shiny::ExtendedTask`. Chunks are pushed
to the browser as custom messages, and when a tool call arrives the stream
resolves early so the UI can ask the user to approve it before
`tool_call()` runs.

> Source: [`recipes/app.R`](https://github.com/devOpifex/bond/blob/master/recipes/app.R)

```r
library(bond)
library(shiny)
library(bslib)
library(promises)

# Tool definition
t <- Tool(
  name = "get_temperature",
  description = "Gets the temperature at a particular place",
  schema = Schema(
    type = "object",
    properties = list(
      Property(
        name = "location",
        type = "string",
        description = "The location to retrieve the temperature for"
      ),
      Property(
        name = "unit",
        type = "string",
        description = "The unit to use, e.g.: celsius"
      )
    ),
    required = list("location")
  ),
  handler = function(location, unit = "celsius") {
    ResponseItemText(sprintf("Wow so hot at %s: a bajilion %s", location, unit))
  }
)

# Inline JavaScript for chat functionality
chat_js <- "
// Append chunk to current streaming bubble
Shiny.addCustomMessageHandler('stream-chunk', function(msg) {
  const el = document.getElementById('current-stream');
  if (el) {
    el.textContent += msg.text;
    el.scrollIntoView({block: 'end', behavior: 'smooth'});
  }
});

// Add completed message to history
Shiny.addCustomMessageHandler('chat-append', function(msg) {
  const history = document.getElementById('chat-history');
  const thinkingEl = document.getElementById('current-thinking');
  
  const div = document.createElement('div');
  div.className = 'chat-message ' + msg.role;
  div.innerHTML = msg.html;
  
  // Insert before the thinking element (which comes before stream)
  history.insertBefore(div, thinkingEl);
  div.scrollIntoView({block: 'end', behavior: 'smooth'});
});

// Clear streaming area
Shiny.addCustomMessageHandler('chat-clear-stream', function(msg) {
  const el = document.getElementById('current-stream');
  if (el) {
    el.textContent = '';
  }
});

// Show streaming element (new assistant message starting)
Shiny.addCustomMessageHandler('stream-start', function(msg) {
  const el = document.getElementById('current-stream');
  if (el) {
    el.style.display = 'block';
  }
});

// Hide streaming element
Shiny.addCustomMessageHandler('stream-end', function(msg) {
  const el = document.getElementById('current-stream');
  if (el) {
    el.style.display = 'none';
  }
});

// Show thinking element (thinking starting)
Shiny.addCustomMessageHandler('thinking-start', function(msg) {
  const el = document.getElementById('current-thinking');
  if (el) {
    el.style.display = 'block';
    el.textContent = '';
  }
});

// Append chunk to current thinking bubble
Shiny.addCustomMessageHandler('stream-thinking-chunk', function(msg) {
  const el = document.getElementById('current-thinking');
  if (el) {
    el.textContent += msg.text;
    el.scrollIntoView({block: 'end', behavior: 'smooth'});
  }
});

// Hide thinking element
Shiny.addCustomMessageHandler('thinking-end', function(msg) {
  const el = document.getElementById('current-thinking');
  if (el) {
    el.style.display = 'none';
  }
});
"

# CSS for chat styling
chat_css <- "
.chat-message {
  padding: 8px 12px;
  margin: 4px 0;
  border-radius: 8px;
}
.chat-message.user {
  background-color: #e3f2fd;
  margin-left: 20%;
}
.chat-message.assistant {
  background-color: #f5f5f5;
  margin-right: 20%;
}
.chat-message.tool {
  background-color: #fff3e0;
  margin-right: 20%;
  font-family: monospace;
  font-size: 0.9em;
}
#current-stream {
  background-color: #f5f5f5;
  margin-right: 20%;
  padding: 8px 12px;
  border-radius: 8px;
  white-space: pre-wrap;
  display: none;
}
#current-stream:empty {
  display: none;
}
#chat-history {
  display: flex;
  flex-direction: column;
}
#current-thinking {
  background-color: #f0f0f0;
  margin-right: 20%;
  padding: 8px 12px;
  border-radius: 8px;
  border-left: 3px solid #9e9e9e;
  white-space: pre-wrap;
  display: none;
  font-style: italic;
  color: #666;
}
#current-thinking:empty {
  display: none;
}
.chat-message.thinking {
  background-color: #f0f0f0;
  margin-right: 20%;
  border-left: 3px solid #9e9e9e;
  font-style: italic;
  color: #666;
}
"

consume_stream <- function(chat, session = NULL) {
  promise(function(resolve, reject) {
    s <- stream(chat)
    current_text <- ""
    current_thinking <- ""
    thinking_started <- FALSE

    process <- coro::async(function() {
      repeat {
        msg <- coro::await(s())
        if (coro::is_exhausted(msg)) {
          break
        }

        if (is_anthropic_response_thinking_chunk(msg)) {
          if (!thinking_started && !is.null(session)) {
            session$sendCustomMessage("thinking-start", list())
            thinking_started <<- TRUE
          }
          current_thinking <<- paste0(current_thinking, msg@thinking)
          if (!is.null(session)) {
            session$sendCustomMessage(
              "stream-thinking-chunk",
              list(text = msg@thinking)
            )
          }
          next
        }

        if (is_anthropic_response_text_chunk(msg)) {
          if (thinking_started && !is.null(session)) {
            if (nzchar(current_thinking)) {
              session$sendCustomMessage(
                "chat-append",
                list(
                  role = "thinking",
                  html = format_message_html("thinking", current_thinking)
                )
              )
            }
            session$sendCustomMessage("thinking-end", list())
            thinking_started <<- FALSE
          }
          current_text <<- paste0(current_text, msg@text)
          if (!is.null(session)) {
            session$sendCustomMessage("stream-chunk", list(text = msg@text))
          }
          next
        }

        if (is_anthropic_response_tool_call(msg)) {
          if (thinking_started && !is.null(session)) {
            if (nzchar(current_thinking)) {
              session$sendCustomMessage(
                "chat-append",
                list(
                  role = "thinking",
                  html = format_message_html("thinking", current_thinking)
                )
              )
            }
            session$sendCustomMessage("thinking-end", list())
          }
          resolve(list(
            result = msg,
            text = current_text,
            thinking = current_thinking
          ))
          return()
        }

        if (is_anthropic_response_done(msg)) {
          if (thinking_started && !is.null(session)) {
            if (nzchar(current_thinking)) {
              session$sendCustomMessage(
                "chat-append",
                list(
                  role = "thinking",
                  html = format_message_html("thinking", current_thinking)
                )
              )
            }
            session$sendCustomMessage("thinking-end", list())
          }
          resolve(list(
            result = msg,
            text = current_text,
            thinking = current_thinking
          ))
          return()
        }
      }
      resolve(list(
        result = NULL,
        text = current_text,
        thinking = current_thinking
      ))
    })

    # Start processing
    result <- process()

    # Drive the coro event loop via later
    poll <- function() {
      later::run_now(timeoutSecs = 0)
      if (!later::loop_empty()) {
        later::later(poll, delay = 0.01)
      }
    }
    poll()
  })
}

# Helper to format message as HTML
format_message_html <- function(role, content) {
  label <- switch(
    role,
    "user" = "<strong>You:</strong> ",
    "assistant" = "<strong>Assistant:</strong> ",
    "thinking" = "<em>Thinking:</em> ",
    "tool" = ""
  )
  paste0(label, htmltools::htmlEscape(content))
}

format_tool_html <- function(name, input, result) {
  input_str <- jsonlite::toJSON(input, auto_unbox = TRUE)
  paste0(
    "<strong>Tool:</strong> ",
    htmltools::htmlEscape(name),
    "<br>",
    "<em>Input:</em> ",
    htmltools::htmlEscape(input_str),
    "<br>",
    "<em>Result:</em> ",
    htmltools::htmlEscape(result@content[[1]]@text)
  )
}

ui <- page_fluid(
  tags$head(
    tags$script(HTML(chat_js)),
    tags$style(HTML(chat_css))
  ),

  card(
    card_header("Chat"),
    card_body(
      id = "chat-container",
      style = "height: 400px; overflow-y: auto;",
      div(
        id = "chat-history",
        # Messages inserted here via JS
        div(id = "current-thinking"),
        div(id = "current-stream")
      )
    )
  ),

  # Tool approval - conditional
  uiOutput("tool_approval_ui"),

  # Input area
  layout_columns(
    textInput(
      "message",
      NULL,
      placeholder = "Type a message...",
      width = "100%"
    ),
    actionButton("send", "Send", class = "btn-primary"),
    col_widths = c(10, 2)
  )
)

server <- function(input, output, session) {
  chat <- reactiveVal(Anthropic() |> add(t) |> set_thinking())
  pending_tool <- reactiveVal(NULL)

  # ExtendedTask for streaming
  stream_task <- ExtendedTask$new(function(chat_snapshot) {
    consume_stream(chat_snapshot, session)
  }) |>
    bslib::bind_task_button("send")

  # Send button triggers stream
  observeEvent(input$send, {
    req(nzchar(input$message))

    # Add user message to chat
    user_msg <- input$message
    chat(chat() |> add(MessageUser(user_msg)))

    # Send user message to UI
    session$sendCustomMessage(
      "chat-append",
      list(
        role = "user",
        html = format_message_html("user", user_msg)
      )
    )

    # Clear input and start streaming
    updateTextInput(session, "message", value = "")
    session$sendCustomMessage("stream-start", list())
    stream_task$invoke(chat())
  })

  observe({
    stream_result <- stream_task$result()

    session$sendCustomMessage("stream-end", list())

    # If there was text, add it to chat history
    if (nzchar(stream_result$text)) {
      session$sendCustomMessage(
        "chat-append",
        list(
          role = "assistant",
          html = format_message_html("assistant", stream_result$text)
        )
      )
      session$sendCustomMessage("chat-clear-stream", list())
    }

    result <- stream_result$result

    if (is_anthropic_response_tool_call(result)) {
      # Store pending tool call - wait for user approval
      pending_tool(result)
    } else if (is_anthropic_response_done(result)) {
      cat("\n--- DONE ---\n")
    }
  })

  # Tool approval UI
  output$tool_approval_ui <- renderUI({
    tool <- pending_tool()
    req(tool)

    card(
      card_header(
        class = "bg-warning",
        "Tool Request"
      ),
      card_body(
        tags$p(tags$strong("Tool: "), tool@name),
        tags$pre(
          style = "background: #f8f9fa; padding: 8px; border-radius: 4px;",
          jsonlite::toJSON(tool@input, auto_unbox = TRUE, pretty = TRUE)
        ),
        layout_columns(
          actionButton("approve_tool", "Approve", class = "btn-success"),
          actionButton("reject_tool", "Reject", class = "btn-danger"),
          col_widths = c(6, 6)
        )
      )
    )
  })

  # Approve tool call
  observeEvent(input$approve_tool, {
    tool <- pending_tool()
    req(tool)

    # Execute the tool
    res <- tool_call(chat(), tool)

    session$sendCustomMessage(
      "chat-append",
      list(
        role = "tool",
        html = format_tool_html(tool@name, tool@input, res@result)
      )
    )
    pending_tool(NULL)

    # Continue streaming
    session$sendCustomMessage("stream-start", list())
    stream_task$invoke(chat())
  })

  # Reject tool call
  observeEvent(input$reject_tool, {
    # Just clear the pending tool - stop here
    pending_tool(NULL)
    cat("\n--- TOOL REJECTED ---\n")
  })
}

shinyApp(ui, server)
```

