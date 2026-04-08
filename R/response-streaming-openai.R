# ---- Response lifecycle events ----

#' OpenAI Streaming Response Events
#'
#' S7 classes representing all streaming events from the OpenAI Responses API.
#' Each class inherits from [StreamResponse].
#'
#' @param response The response object (as a list).
#' @param output_index The index of the output item.
#' @param content_index The index of the content part.
#' @param summary_index The index of the reasoning summary.
#' @param annotation_index The index of the annotation.
#' @param item The output item (as a list).
#' @param part The content part (as a list).
#' @param delta The delta text or data.
#' @param text The completed text.
#' @param transcript The completed transcript.
#' @param refusal The completed refusal text.
#' @param annotation The annotation object (as a list).
#' @param call_id The function call ID.
#' @param name The function name.
#' @param arguments The completed function call arguments (JSON string).
#' @param code The completed code string.
#' @param code_interpreter_call_id The code interpreter call ID.
#' @param code_interpreter_call The code interpreter call object (as a list).
#' @param file_search_call The file search call object (as a list).
#' @param file_search_call_id The file search call ID.
#' @param web_search_call The web search call object (as a list).
#' @param web_search_call_id The web search call ID.
#' @param mcp_call The MCP call object (as a list).
#' @param mcp_list_tools The MCP list tools object (as a list).
#' @param message The error message.
#' @param param The error parameter.
#' @param sequence_number The sequence number of the event.
#'
#' @name openai-streaming-events

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCreatedEvent <- S7::new_class(
  "OpenAIResponseCreatedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseQueuedEvent <- S7::new_class(
  "OpenAIResponseQueuedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseInProgressEvent <- S7::new_class(
  "OpenAIResponseInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCompletedEvent <- S7::new_class(
  "OpenAIResponseCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFailedEvent <- S7::new_class(
  "OpenAIResponseFailedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseIncompleteEvent <- S7::new_class(
  "OpenAIResponseIncompleteEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    response = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseOutputItemAddedEvent <- S7::new_class(
  "OpenAIResponseOutputItemAddedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    item = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseOutputItemDoneEvent <- S7::new_class(
  "OpenAIResponseOutputItemDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    item = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseContentPartAddedEvent <- S7::new_class(
  "OpenAIResponseContentPartAddedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    part = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseContentPartDoneEvent <- S7::new_class(
  "OpenAIResponseContentPartDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    part = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseOutputTextDeltaEvent <- S7::new_class(
  "OpenAIResponseOutputTextDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseOutputTextDoneEvent <- S7::new_class(
  "OpenAIResponseOutputTextDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    text = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseOutputTextAnnotationAddedEvent <- S7::new_class(
  "OpenAIResponseOutputTextAnnotationAddedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    annotation_index = S7::class_integer,
    annotation = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseRefusalDeltaEvent <- S7::new_class(
  "OpenAIResponseRefusalDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseRefusalDoneEvent <- S7::new_class(
  "OpenAIResponseRefusalDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    content_index = S7::class_integer,
    refusal = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFunctionCallArgumentsDeltaEvent <- S7::new_class(
  "OpenAIResponseFunctionCallArgumentsDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    call_id = S7::class_character,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFunctionCallArgumentsDoneEvent <- S7::new_class(
  "OpenAIResponseFunctionCallArgumentsDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    call_id = S7::class_character,
    name = S7::class_character,
    arguments = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFileSearchCallInProgressEvent <- S7::new_class(
  "OpenAIResponseFileSearchCallInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    file_search_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFileSearchCallSearchingEvent <- S7::new_class(
  "OpenAIResponseFileSearchCallSearchingEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    file_search_call_id = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseFileSearchCallCompletedEvent <- S7::new_class(
  "OpenAIResponseFileSearchCallCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    file_search_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseWebSearchCallInProgressEvent <- S7::new_class(
  "OpenAIResponseWebSearchCallInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    web_search_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseWebSearchCallSearchingEvent <- S7::new_class(
  "OpenAIResponseWebSearchCallSearchingEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    web_search_call_id = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseWebSearchCallCompletedEvent <- S7::new_class(
  "OpenAIResponseWebSearchCallCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    web_search_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCodeInterpreterCallInProgressEvent <- S7::new_class(
  "OpenAIResponseCodeInterpreterCallInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    code_interpreter_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCodeInterpreterCallInterpretingEvent <- S7::new_class(
  "OpenAIResponseCodeInterpreterCallInterpretingEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    code_interpreter_call_id = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCodeInterpreterCallCodeDeltaEvent <- S7::new_class(
  "OpenAIResponseCodeInterpreterCallCodeDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    code_interpreter_call_id = S7::class_character,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCodeInterpreterCallCodeDoneEvent <- S7::new_class(
  "OpenAIResponseCodeInterpreterCallCodeDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    code_interpreter_call_id = S7::class_character,
    code = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseCodeInterpreterCallCompletedEvent <- S7::new_class(
  "OpenAIResponseCodeInterpreterCallCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    code_interpreter_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpCallInProgressEvent <- S7::new_class(
  "OpenAIResponseMcpCallInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    mcp_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpCallArgumentsDeltaEvent <- S7::new_class(
  "OpenAIResponseMcpCallArgumentsDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpCallArgumentsDoneEvent <- S7::new_class(
  "OpenAIResponseMcpCallArgumentsDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    arguments = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpCallCompletedEvent <- S7::new_class(
  "OpenAIResponseMcpCallCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    mcp_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpCallFailedEvent <- S7::new_class(
  "OpenAIResponseMcpCallFailedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    mcp_call = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpListToolsInProgressEvent <- S7::new_class(
  "OpenAIResponseMcpListToolsInProgressEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    mcp_list_tools = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpListToolsCompletedEvent <- S7::new_class(
  "OpenAIResponseMcpListToolsCompletedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    mcp_list_tools = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseMcpListToolsFailedEvent <- S7::new_class(
  "OpenAIResponseMcpListToolsFailedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    mcp_list_tools = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseReasoningSummaryPartAddedEvent <- S7::new_class(
  "OpenAIResponseReasoningSummaryPartAddedEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    summary_index = S7::class_integer,
    part = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseReasoningSummaryPartDoneEvent <- S7::new_class(
  "OpenAIResponseReasoningSummaryPartDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    summary_index = S7::class_integer,
    part = S7::class_any,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseReasoningSummaryTextDeltaEvent <- S7::new_class(
  "OpenAIResponseReasoningSummaryTextDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    summary_index = S7::class_integer,
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseReasoningSummaryTextDoneEvent <- S7::new_class(
  "OpenAIResponseReasoningSummaryTextDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    output_index = S7::class_integer,
    summary_index = S7::class_integer,
    text = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseAudioDeltaEvent <- S7::new_class(
  "OpenAIResponseAudioDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseAudioDoneEvent <- S7::new_class(
  "OpenAIResponseAudioDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseAudioTranscriptDeltaEvent <- S7::new_class(
  "OpenAIResponseAudioTranscriptDeltaEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    delta = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseAudioTranscriptDoneEvent <- S7::new_class(
  "OpenAIResponseAudioTranscriptDoneEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    transcript = S7::class_character,
    sequence_number = S7::class_integer
  )
)

#' @rdname openai-streaming-events
#' @export
OpenAIResponseErrorEvent <- S7::new_class(
  "OpenAIResponseErrorEvent",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    code = S7::new_union(S7::class_character, NULL),
    message = S7::class_character,
    param = S7::new_union(S7::class_character, NULL),
    sequence_number = S7::class_integer
  )
)
