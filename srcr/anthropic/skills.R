#' Anthropic Skill Create
#'
#' A skill to upload to the Anthropic API, passed to [skill_create].
#'
#' @param title The display title of the skill.
#' @param files A list of files that make up the skill.
#'
#' @name AnthropicSkillCreate
#'
#' @export
AnthropicSkillCreate <- S7::new_class(
  "AnthropicSkillCreate",
  parent = SkillCreate,
  package = "bond",
  properties = list(
    title = S7::class_character
  )
)

#' Anthropic Skill
#'
#' A skill as returned by the Anthropic API.
#'
#' @param id The ID of the skill.
#' @param created_at When the skill was created.
#' @param display_title The display title of the skill.
#' @param latest_version The latest version of the skill.
#' @param source The source of the skill.
#' @param type The type of the skill.
#' @param updated_at When the skill was last updated.
#'
#' @name AnthropicSkill
#'
#' @export
AnthropicSkill <- S7::new_class(
  "AnthropicSkill",
  parent = Skill,
  package = "bond",
  properties = list(
    id = S7::class_character,
    created_at = S7::class_character,
    display_title = S7::class_character,
    latest_version = S7::class_character,
    source = S7::class_character,
    type = S7::class_character,
    updated_at = S7::class_character
  )
)

S7::method(skill_create, list(Anthropic, AnthropicSkillCreate)) <- function(
  x,
  object,
  ...
) {
  payload <- serialise(x, object)

  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "skills"
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    ) |>
    httr2::req_body_json(payload)

  beta <- get_beta(x)
  if (length(beta)) {
    req <- httr2::req_headers(req, "anthropic-beta" = beta)
  }

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json()

  AnthropicSkill(
    id = parsed$id %||% NA_character_,
    created_at = parsed$created_at %||% NA_character_,
    display_title = parsed$display_title %||% NA_character_,
    latest_version = parsed$latest_version %||% NA_character_,
    source = parsed$source %||% NA_character_,
    type = parsed$type %||% NA_character_,
    updated_at = parsed$updated_at %||% NA_character_
  )
}

S7::method(skill_list, Anthropic) <- function(x, ...) {
  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "skills"
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("GET") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    )

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json() |>
    lapply(\(s) {
      AnthropicSkill(
        id = s$id %||% NA_character_,
        created_at = s$created_at %||% NA_character_,
        display_title = s$display_title %||% NA_character_,
        latest_version = s$latest_version %||% NA_character_,
        source = s$source %||% NA_character_,
        type = s$type %||% NA_character_,
        updated_at = s$updated_at %||% NA_character_
      )
    })
}

S7::method(skill_get, Anthropic) <- function(x, id, ...) {
  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "skills",
      id
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("GET") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    )

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json()

  AnthropicSkill(
    id = parsed$id %||% NA_character_,
    created_at = parsed$created_at %||% NA_character_,
    display_title = parsed$display_title %||% NA_character_,
    latest_version = parsed$latest_version %||% NA_character_,
    source = parsed$source %||% NA_character_,
    type = parsed$type %||% NA_character_,
    updated_at = parsed$updated_at %||% NA_character_
  )
}

S7::method(skill_delete, Anthropic) <- function(x, id, ...) {
  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "skills",
      id
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("DELETE") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    )

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  resp |>
    httr2::resp_body_json()
}
